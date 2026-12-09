# OBC (BEE-DAL) Power-Supply Review Check

**Review status:** Major corrections required before release  
**Review date:** 2026-09-07  
**Board:** BEE-DAL OBC  
**Schematic revision:** 1.0.4

## 1. Review scope

This document checks the conclusions and completeness of [`power_supply_review.md`](./power_supply_review.md) against:

- [`DAL_OBC_V104.pdf`](./02_Sche_PDF/DAL_OBC_V104.pdf), particularly sheets 5, 7, 9, 10, 19, 20, and 27-29
- [`DAL_OBC_V10_final.xlsx`](./03_BOM/DAL_OBC_V10_final.xlsx)
- [`hardware_architecture_review.md`](./hardware_architecture_review.md)
- Microchip [MCP16502 data sheet](https://ww1.microchip.com/downloads/aemDocuments/documents/APID/ProductDocuments/DataSheets/MCP16502-Data-Sheet-DS20006275.pdf)
- Microchip [SAMA7G5 power-up and power-down requirements](https://onlinedocs.microchip.com/oxy/GUID-999BFD8D-CFE5-4F54-AF70-76475125B7FB-en-US-2/GUID-610A4501-11E3-412E-93F0-A4AD42505E09.html)
- TI [TPS25947 data sheet](https://www.ti.com/lit/ds/symlink/tps25947.pdf)
- TI [TLV755P data sheet](https://www.ti.com/lit/ds/symlink/tlv755p.pdf)
- Analog Devices [LTC3569 data sheet](https://www.analog.com/media/en/technical-documentation/data-sheets/3569fe.pdf)
- AMD [Artix-7 DS181](https://docs.amd.com/v/u/en-US/ds181_Artix_7_Data_Sheet)
- AMD [7 Series SelectIO Resources Guide UG471](https://docs.amd.com/api/khub/documents/IbGcnPFe6eF19RHma_Y~IA/content)

The review covers topology, startup and shutdown sequencing, regulator and eFuse settings, rail capacity, protection behavior, assembly options, and conclusions stated in the original power-supply review.

## 2. Executive summary

The original document correctly identifies the main power-tree topology, the MCP16502 AB variant, the firmware-gated FPGA and AI branches, and the lack of ordered FPGA rail enables. It is not ready for approval, however, because it contains several factual errors and reaches conclusions that are not supported by the performed analysis.

The highest-priority items are:

1. SAMA7 `VBAT` is apparently isolated from the fitted backup battery because R34 is DNP. This can invalidate the claimed autonomous startup and must be resolved from the native CAD netlist and assembled-board population.
2. The statement that all current levels are comfortably within capability and that there is no over-current risk contradicts the document's own admission that no load or thermal budget was performed.
3. The R13/R14 strap selects the MCP16502 LDO1 floating state, corresponding to 2.5 V, not the documented 1.8 V.
4. The LTC3569 rail capacities are known: 1.2 A for Buck1 and 600 mA each for Buck2 and Buck3. The 600 mA FPGA-core channel needs an actual Xilinx Power Estimator load check.

## 3. Review disposition

| Priority | Required action |
|---|---|
| Release blocker | Resolve the SAMA7 `VBAT`/`VDDBU` supply and R34 population. |
| Release blocker | Remove the unsupported no-over-current conclusion and complete worst-case load, startup, and thermal budgets. |
| Required | Correct the MCP16502 VLDO1 voltage selection and trace every `VLDO1` consumer. |
| Required | Correct the LTC3569 current ratings and document the verified PGOOD pull-up and its intended consumer. |
| Required | Recalculate all eFuse UVLO/OVLO thresholds with tolerance limits. |
| Required | Verify SAMA7 GPIO reset-state behavior and switched-branch shutdown timing during cold start, warm reset, watchdog reset, and shutdown. |
| Required | Verify FPGA Bank 35 I/O standards against its fixed 3.3 V VCCO supply. |
| Recommended | Document DNP bypasses, eFuse auto-retry behavior, downstream switched loads, and power-good/fault observability. |

## 4. Detailed findings

### PSC-01 - SAMA7 VBAT/VDDBU appears to have no fitted supply

**Severity:** Critical  
**Status:** Open

**Evidence:**

- Schematic sheet 10 connects the SAMA7G54 `VBAT` pin P11 to net `VDDBU`.
- R34 is the apparent connection between `3.3_VBAT` and `VDDBU`.
- BOM row 104 places R34 in the DNP list.
- Sheet 19 shows fitted BT1 supplying `3.3_VBAT`, primarily for RTC U15.
- Sheet 9 uses `VDDBU` to pull up the PMIC/SAMA wake-up interface but does not supply that net.

Microchip states that VBAT must be continuously supplied from the backup source, or connected to VDDIN33 when no backup storage element is used. The MCP16502 also requires the MPU to assert `PWRHLD` before startup completes; otherwise the PMIC automatically begins its turn-off sequence.

**Observation:** The original review states that the SAMA7 domain is fully self-starting and comes out of reset entirely on its own. That conclusion is not valid until the `VBAT` source and `PWRHLD` behavior are proven.

**Risk:** If R34 is truly unpopulated and no other `VDDBU` source exists, the SAMA7 backup domain and its `SHDN`/`PWRHLD` behavior may not operate correctly. This can prevent reliable cold startup or backup-mode recovery.

**Required action:**

1. Confirm all `VDDBU` connections from the native Altium netlist.
2. Confirm R34 population on the actual assembly.
3. If no source exists, connect VBAT to an approved always-on source following the SAMA7 requirements.
4. Scope `VBAT`, `nSTRT`, `PWRHLD`, PMIC outputs, and `nRSTO` during cold start and input-power cycling.

### PSC-02 - The no-over-current conclusion is unsupported

**Severity:** High  
**Status:** Open

The summary says voltage/current levels are well within rated capability and that no over-current risk was found. Section 5 then states that downstream load currents, FPGA utilization, and thermal derating were not evaluated. These statements contradict each other.

Additional constraints omitted from the conclusion include:

- U33 limits the aggregate `+5V_MASTER` load for the SAMA7, FPGA, and AI branches to approximately 2.08 A. The downstream branch limits are not independent additional capacity.
- USB and MIPI power switches and other `+5V_SAMA7` loads share the U24/U33 budget.
- The AI-board current and startup/inrush demand were not supplied.
- LM1117 and TLV755 usable current can be substantially below the headline current rating when thermal dissipation is considered.

**Risk:** Normal-load or startup-current margin may be inadequate even when every individual regulator rating appears acceptable.

**Required action:** Create a minimum/typical/maximum current budget for every rail, including conversion efficiency, startup current, FPGA configuration current, connector loads, AI-board load, temperature, and regulator thermal limits. Remove the no-over-current statement until that work is complete.

### PSC-03 - VLDO1 is selected as 2.5 V, not 1.8 V

**Severity:** High until the load is traced  
**Status:** Open

**Evidence:** Sheet 9 connects MCP16502 `SELVL1` to the midpoint of R13 and R14, both 10 kOhm. This produces approximately half of SVIN. The MCP16502 three-state selection table defines:

| SELVL1 state | Default VLDO1 voltage |
|---|---:|
| Low | 1.8 V |
| Floating-state range | 2.5 V |
| High | 3.3 V |

At a 5 V SVIN, the divider produces approximately 2.5 V, comfortably inside the valid floating-state voltage range. It does not produce the low state required for 1.8 V.

**Observation:** The schematic annotation, original review, and hardware architecture document all call this a 1.8 V rail. The fitted network selects 2.5 V instead.

**Risk:** Any consumer designed for 1.8 V could be overstressed. If the net is test-point-only, the functional risk is lower, but the documentation remains incorrect.

**Required action:** Trace every `VLDO1` consumer. If 1.8 V is required, strap SELVL1 to the documented low state. Otherwise change all documentation and schematic notes to 2.5 V.

### PSC-04 - LTC3569 channel ratings were omitted even though they are explicit

**Severity:** High  
**Status:** Open

The LTC3569 data sheet specifies the following continuous load capabilities:

| LTC3569 channel | Board rail | Device rating |
|---|---|---:|
| Buck1 / SW1 | `+3.3V_FPGA_IO` | 1.2 A |
| Buck2 / SW2 | `+1.8V_FPGA` | 600 mA |
| Buck3 / SW3 | `+1V_FPGA` | 600 mA |

The original review says these values require derivation from the inductor-selection table. That is incorrect. Inductor, ripple, transient, and thermal checks are still required, but the regulator's channel ratings are directly specified.

**Risk:** Buck3 supplies both FPGA VCCINT and VCCBRAM. A 600 mA limit may or may not be adequate depending on the configured FPGA design, clock rates, toggle rates, BRAM use, and temperature.

**Required action:** Run AMD Xilinx Power Estimator for the final FPGA design and compare worst-case VCCINT/VCCBRAM, VCCAUX, and VCCO loads against the respective channel ratings with startup, transient, and thermal margin.

### PSC-05 - LTC3569 PGOOD pull-up tracing is confirmed

**Severity:** None (original finding withdrawn)  
**Status:** Closed — corrected by sheet-27 recheck

**Evidence:** Pixel-level inspection of sheet 27 shows the LTC3569 `MODE` pin 5 hard-wired to the `+5V_FPGA` node. R325 (470 kOhm) connects from that same node to LTC3569 `PGOOD` pin 4, providing the PGOOD pull-up.

**Observation:** The original PWR-02 statement that R325 pulls up PGOOD is correct. The earlier PSC-05 interpretation that R325 only biases MODE and that PGOOD is unconnected was incorrect.

**Residual verification:** The schematic excerpt does not identify a downstream PGOOD consumer. Confirm in the native CAD/netlist whether PGOOD is routed to monitoring logic or intentionally used only as a local open-drain status node. This is an observability/documentation check, not a connectivity error.

**Required action:** Retain the verified R325/PGOOD topology in PWR-02 and document the intended PGOOD consumer or explicitly record that the status is unused.

### PSC-06 - eFuse threshold values can be calculated and do not match all schematic notes

**Severity:** Medium  
**Status:** Open

The TPS25947 data sheet gives the nominal equations:

```text
VIN(UV) = VUVLO × (R1 + R2 + R3) / (R2 + R3)
VIN(OV) = VOVLO × (R1 + R2 + R3) / R3
```

Using the fitted resistor values and the typical 1.2 V threshold gives:

| eFuse | Fitted network | UVLO typical | OVLO typical |
|---|---|---:|---:|
| U24, U33 | 470 kOhm / 36 kOhm / 137 kOhm | 4.46 V | 5.63 V |
| U25 | 470 kOhm / 10 kOhm / 47 kOhm | 11.10 V | 13.46 V |
| U30, U34 | GPIO enable; 470 kOhm / 133 kOhm OV divider | GPIO-controlled | 5.44 V |

The U24/U33 schematic annotation of 5.44 V is based on a stale 133 kOhm value; the fitted lower resistor is 137 kOhm. The original review also describes the U33 and U24 networks as two-resistor dividers, omitting the third resistor used by OVLO.

All five eFuses use a 1.6 kOhm ILM resistor, giving approximately 2.084 A nominal from the data-sheet formula. This is not a guaranteed minimum or maximum; IC and resistor tolerances must be included.

**Required action:** Replace HW-04's open nominal calculation with a full min/typ/max threshold and current-limit table. Reconcile the schematic annotations with the BOM and intended input ranges.

### PSC-07 - C191/C192 are not on the FPGA GPIO enable net

**Severity:** None (original finding withdrawn)  
**Status:** Closed — corrected by sheet-27 recheck

**Evidence from sheet 27:** C191 and C192 (47 uF each) are bulk input-decoupling capacitors connected to U30 `IN` and the `+5V_MASTER` rail. They are on a separate bus from the `EN/UVLO` node. The `POW_ONOFF_FPGA`/EN node contains the GPIO wire, R305 (DNP), and R310 (10 kOhm) only; no 47 uF capacitor is connected to it.

The previous evidence table and RC calculation were therefore invalid.

| Branch | GPIO | Pulldown | Capacitor directly on GPIO/EN node |
|---|---|---:|---:|
| FPGA U30 | PE1, `POW_ONOFF_FPGA` | R310, 10 kOhm | None identified on sheet 27 |
| AI U34 | PA15, `POW_ONOFF_AI` | R443, 10 kOhm | Not established by this finding |

The previously reported passive discharge time constant is withdrawn; C191/C192 are not connected to the GPIO enable node.

No GPIO charge/discharge or 0.47 s timing conclusion should be derived from these bulk input capacitors.

**Risk:** None for the withdrawn RC concern.

**Required action:** None for this finding. Separately verify GPIO reset state and branch shutdown timing as part of PSC-12.

### PSC-08 - TLV75518 current rating is incorrect and its thermal limit is missing

**Severity:** Medium  
**Status:** Open

The TLV75518P is a 500 mA LDO, not a 300 mA device as stated in the rail table. However, 500 mA must not be treated as guaranteed usable board current without a thermal calculation.

At 300 mA from 3.3 V to 1.8 V:

```text
PD = (3.3 V - 1.8 V) × 0.3 A = 0.45 W
```

The data sheet lists high junction-to-ambient thermal resistance for the DBV package on the standardized test board. Actual allowable current therefore depends heavily on copper area, ambient temperature, and the real MIPI-domain load.

**Required action:** Correct the device rating to 500 mA, calculate actual load and junction temperature, and report the thermally allowed continuous current rather than only the headline rating.

### PSC-09 - FPGA Bank 35 may be incompatible with the fixed 3.3 V VCCO rail

**Severity:** High if Bank 35 drives LVDS_25 or uses internal differential termination; otherwise informational  
**Status:** Open

**Evidence:**

- Sheet 28 connects all VCCO banks, including Bank 35, to `+3.3V_FPGA_IO`.
- Sheet 29 labels Bank 35 `LVDS_25`.
- AMD UG471 requires 2.5 V VCCO for LVDS_25 outputs and for inputs using `DIFF_TERM`.
- Input-only LVDS_25 without internal differential termination can be used with a different VCCO if all input-voltage requirements are met.

**Risk:** The schematic annotation may describe an unsupported I/O-standard and supply combination. The result depends on the final XDC constraints, signal direction, and termination configuration.

**Required action:** Review every Bank 35 port in the final XDC. If any signal is an LVDS_25 output, bidirectional signal, or input using internal termination, provide the required 2.5 V bank supply or change the interface implementation.

### PSC-10 - Startup timing is described as worst-case when it is only a nominal delay sum

**Severity:** Medium  
**Status:** Open

The original review calls 0.6 + 8 + 4 + 16 = 28.6 ms the total worst-case startup time. These are nominal programmed inter-stage delays. The sum excludes:

- U33 and U24 output ramp time
- MCP16502 buck soft-start and rail-establishment time
- component and programmed-delay tolerances
- input ramp behavior
- the C72/nSTRT automatic-start timing relationship
- the PWRHLD validation path

C72 is 2.2 uF. With the MCP16502's typical 40 kOhm internal nSTRT pull-up, its nominal RC time constant is approximately 88 ms. Its purpose is to keep nSTRT low long enough for automatic startup; the relationship must be compared with the slowest expected VIN ramp.

**Required action:** Rename 28.6 ms as the nominal inter-stage delay sum, derive a bounded startup interval, and confirm it on hardware under input-ramp, temperature, and load corners.

### PSC-11 - HPM/DVFS requires an omitted firmware enable step

**Severity:** Medium  
**Status:** Open

The original review correctly traces PB15 to MCP16502 HPM, but it implies that the pin directly provides CPU DVFS control. The MCP16502 masks the HPM input until firmware enables it through I2C using the documented HPM-enable bit.

**Risk:** PB15 changes alone will not provide the expected 1.15 V/1.25 V transition unless PMIC initialization unmasks HPM.

**Required action:** Add the I2C HPM-unmask operation, allowed state combinations, rail-settling checks, and CPU clock-transition order to the firmware power-management requirements.

### PSC-12 - PWR-03 does not account for the existing watchdog/reset path

**Severity:** Medium  
**Status:** Open

Sheet 20 shows TPL5010 U16 `RST` driving the common `nRST` net. Therefore, the statement that a firmware hang necessarily leaves the FPGA or AI branch powered indefinitely is not established. A watchdog reset should reset the SAMA7 GPIO configuration; the actual branch turn-off time depends on GPIO reset/high-impedance behavior and the 10 kOhm EN-node pull-downs.

The 47 uF GPIO-capacitor assumption in the earlier PSC-07 text is withdrawn. Actual behavior still depends on SAMA7 reset-state timing and watchdog configuration.

**Required action:** Replace the indefinite-power assertion with a measured reset-state analysis. Verify that U16 is enabled and serviced correctly, that `nRST` resets PE1/PA15 as expected, and that both branch enables fall below the eFuse threshold within the required time.

### PSC-13 - Assembly options that bypass protection are absent

**Severity:** Medium  
**Status:** Open

The schematic and BOM include the following DNP bypasses:

| Bypass | Effect if populated |
|---|---|
| JP12 | Bypasses U33 master 5 V eFuse |
| JP8 | Bypasses U24 SAMA7 eFuse |
| JP9 | Bypasses U25 12 V eFuse |
| SB4 | Bypasses U34 AI eFuse |
| SB6 | Bypasses U30 FPGA eFuse |

R305 and R439 are also DNP pull-ups that change the FPGA and AI branches from firmware-default-off to passive-default-on behavior.

**Risk:** Alternate assembly population can defeat the documented protection and sequencing architecture.

**Required action:** Add an assembly-variant table and prohibit population changes without a power/protection review.

### PSC-14 - eFuse fault behavior and observability are incomplete

**Severity:** Medium  
**Status:** Open

The fitted TPS259470A is an active-current-limit, automatic-retry variant. The data sheet specifies automatic restart attempts after faults. The eFuse `FLT` and `AUXOFF` signals appear locally biased but are not routed to the SAMA7 for diagnostic logging.

**Risk:** A persistent load fault can produce repeated retry cycles without firmware visibility. The current review describes current-limit and thermal protection but not retry timing, fault energy, recovery, or status observability.

**Required action:** Document current-limit, foldback, fast-trip, thermal shutdown, automatic retry, and fault-reporting behavior. Confirm that repeated retry is acceptable for the FPGA, AI board, backplane, and wiring.

### PSC-15 - FPGA analog-rail ferrite discrepancy was not carried into the power review

**Severity:** Medium  
**Status:** Open

[`hardware_architecture_review.md`](./hardware_architecture_review.md) finding BOM-03 records that:

- The schematic/BOM value field calls FB1 and FB2 600 Ohms at 100 MHz.
- The BOM MPN `BLM18PG121SN1D` and description correspond to a 120 Ohm part.

These beads form the FPGA VCCADC/GNDADC filter and therefore belong in the power-supply review.

**Required action:** Select the intended bead impedance, current rating, and DC resistance; update the schematic and BOM consistently; and verify the VCCADC filter against AMD guidance.

### PSC-16 - Power tree and source-sheet list are incomplete

**Severity:** Low  
**Status:** Open

The original document's source list names sheets 3, 5, 6, 9, 27, and 28, but its conclusions also depend on sheets 7, 10, 11, 19, 20, and 29. Its power tree also reduces `+5V_SAMA7` to VR1, VR2, and U1 even though that rail supplies USB/MIPI power switches and other 5 V loads.

**Required action:** Expand the reviewed-sheet list and power tree to include every switched output, connector-delivered supply, backup source, and status/control dependency used in the conclusions.

## 5. Assessment of existing findings

| Original finding | Assessment | Required change |
|---|---|---|
| PWR-01, FPGA recommended sequencing | Substantially valid as an advisory | Clarify that simultaneous startup is a recommendation deviation, not automatically a specification violation. Verify mandatory 0.2-50 ms ramp times, monotonicity, and the VCCO/VCCAUX differential-time condition. |
| PWR-02, LTC3569 PGOOD | Evidence is substantially correct | Retain the R325 PGOOD pull-up / MODE hard-wire topology and identify whether PGOOD has a downstream consumer. |
| PWR-03, firmware-gated branches | Incomplete and partly unsupported | Include U16 watchdog reset and GPIO reset behavior; remove the unsupported C191/C275 GPIO RC-delay assumption. |
| HW-04, eFuse calculations | Incomplete | Replace the open nominal calculation with the values in PSC-06 and add tolerance limits. |

## 6. Verification and closure checklist

- [ ] Resolve R34 population and prove a valid SAMA7 VBAT source.
- [ ] Capture VBAT, nSTRT, PWRHLD, all PMIC outputs, and nRSTO during cold startup.
- [ ] Correct VLDO1 to the voltage actually selected by SELVL1 and trace its consumers.
- [ ] Produce the full `+5V_MASTER` aggregate load and inrush budget.
- [ ] Run Xilinx Power Estimator for the final XC7A35T image.
- [ ] Confirm LTC3569 Buck3 has adequate VCCINT/VCCBRAM margin.
- [ ] Confirm the PGOOD consumer or document that the verified R325 pull-up/status node is intentionally unused.
- [ ] Complete min/typ/max eFuse UVLO, OVLO, current-limit, and slew calculations.
- [ ] Verify PE1/PA15 reset state and switched-branch enable/disable timing under every reset type.
- [ ] Confirm TPL5010 reset causes both switched branches to turn off within the required interval.
- [ ] Correct TLV75518 rating and complete its thermal analysis.
- [ ] Check FPGA Bank 35 XDC constraints against the 3.3 V VCCO supply.
- [ ] Document all DNP eFuse bypass and default-on options.
- [ ] Document TPS259470A auto-retry and fault-observability behavior.
- [ ] Resolve FB1/FB2 impedance and part-number inconsistency.
- [ ] Expand the power tree to include USB, MIPI, backup, connector, and external-board loads.
- [ ] Replace the unsupported no-over-current and textbook-correct statements.

## 7. Final disposition

`power_supply_review.md` requires major revision before it can be treated as a controlled power-design review or hardware sign-off record. PSC-01 through PSC-04 must be closed first because they affect basic startup validity, actual rail voltage, and available current capacity. The remaining findings should then be incorporated into the corrected power tree, rail table, sequencing description, and verification plan.
