# OBC (BEE-DAL) Power Supply Review

| Item | Value |
|---|---|
| Review date | 2026-09-07 |
| Schematic | `02_Sche_PDF/DAL_OBC_V104.pdf`, revision 1.0.4 |
| BOM | `03_BOM/DAL_OBC_V10_final.xlsx` |
| Scope | Power tree, sequencing, voltage/current capability, enables, reset, and fault observability |

## 1. Review conclusion

The schematic implements autonomous input protection and SAMA7 power-up, followed by firmware-controlled FPGA and AI-board branches. The topology is coherent, but release approval is not justified until the issues in Section 4 are closed.

Two earlier review interpretations are corrected here:

- On sheet 27, LTC3569 MODE (pin 5) is hard-wired to `+5V_FPGA`; R325 (470 kOhm) connects that same node to PGOOD (pin 4), so R325 is a real PGOOD pull-up. PGOOD is not an unconnected pin. Its downstream consumer still needs to be identified in the native CAD/netlist.
- C191 and C192 (47 uF each) are U30 input bulk capacitors on `+5V_MASTER`, not capacitors on `POW_ONOFF_FPGA`/EN. The previously proposed 10 kOhm x 47 uF (0.47 s) GPIO RC delay does not apply.

## 2. Verified power architecture

```mermaid
flowchart TD
    IN12["+12V_CONN_IN"] --> U25["U25 12 V eFuse"] --> PC10412["+12V_PC104 pass-through"]
    IN5["+5V_PC104"] --> U33["U33 master eFuse"] --> MASTER["+5V_MASTER"]
    MASTER --> U24["U24 SAMA7 eFuse"] --> SAMA5["+5V_SAMA7"]
    SAMA5 --> VR1["VR1 +3.3V_SAMA7"]
    SAMA5 --> VR2["VR2 +3.3V_SENSE -> +3.3V"]
    SAMA5 --> PMIC["U1 MCP16502 variant AB"]
    PMIC --> V33["VDD_3V3"]
    PMIC --> V135["VDD_1V35"]
    PMIC --> V115["VDD_1V15_OUT3/OUT4"]
    PMIC --> RST["nRSTO -> nRST -> SAMA7"]
    SAMA7["SAMA7 firmware"] -->|"PE1"| U30["U30 FPGA eFuse"]
    U30 --> FPGA5["+5V_FPGA"] --> LTC["IC1 LTC3569"]
    LTC --> FPGArails["+1V, +1.8V, +3.3V FPGA rails"]
    SAMA7 -->|"PA15"| U34["U34 AI eFuse"] --> AI5["+5V_AI -> H2 pins 19/20"]
```

### 2.1 Autonomous SAMA7 domain

- U25, U33, and U24 use resistor-biased EN/UVLO networks; no SAMA7 GPIO is needed to start the SAMA7 supply path.
- U1 is `MCP16502TAB-E/S8B`, variant AB for SAMA7G5 with ordinary DDR memories.
- Nominal MCP16502 sequence is VOUT1 3.3 V, VOUT2 1.35 V, VOUT3/VOUT4 1.15 V, then `nRSTO` release. The default delay sum is about 28.6 ms, but this is a nominal OTP timing sum, not a guaranteed worst-case startup bound.
- R34 is listed DNP between `3.3_VBAT` and `VDDBU`. The SAMA7G54 backup/startup behavior therefore requires assembly and native-netlist confirmation; do not describe startup as unconditionally autonomous until VBAT and `PWRHLD` are proven.
- R13=R14=10 kOhm on `SELVL1` selects approximately 2.5 V for `VLDO1` according to the MCP16502 selection table. The schematic note and earlier review statement of 1.8 V are incorrect unless the strap is changed.

### 2.2 Firmware-gated branches

| Branch | eFuse | GPIO | Fitted default-off resistor | Optional pull-up |
|---|---|---|---|---|
| FPGA 5 V | U30 | PE1, `POW_ONOFF_FPGA` | R310, 10 kOhm to GND | R305, DNP |
| AI-board 5 V | U34 | PA15, `POW_ONOFF_AI` | R443, 10 kOhm to GND | R439, DNP |

The enable nodes contain the GPIO and their 10 kOhm pull-downs; C191/C192 are not on the FPGA enable node. Firmware must explicitly enable each branch and must define behavior for normal reset, watchdog reset, and fault recovery.

### 2.3 FPGA regulator

LTC3569 `SVIN`, `PVIN1-3`, and `EN1-3` are commoned to `+5V_FPGA`; the three outputs therefore start together. This differs from the Xilinx recommended VCCINT/VCCBRAM, then VCCAUX, then VCCO order. It is a design deviation requiring waveform and device-specific sign-off, not an automatic proof of failure.

Sheet 27 also verifies that MODE is tied to `+5V_FPGA` and R325 (470 kOhm) pulls up PGOOD. Confirm whether PGOOD is routed to a SAMA7 input or other monitor; if unused, document that intentional choice.

## 3. Rail capability summary

| Rail/function | Nominal | Source/capability | Review note |
|---|---:|---|---|
| `+12V_CONN_IN` / `+12V_PC104` | 12 V | U25 eFuse, nominal current limit about 2.08 A | Pass-through; verify connector and backplane limits |
| `+5V_PC104` -> `+5V_MASTER` | 5 V | U33 eFuse, nominal current limit about 2.08 A | Backplane supplied; no onboard 12 V to 5 V converter |
| `+5V_SAMA7` | 5 V | U24 eFuse, nominal current limit about 2.08 A | Feeds VR1, VR2, and U1 |
| `+3.3V_SAMA7`, `+3.3V` | 3.3 V | LM1117-3.3 VR1/VR2, 800 mA headline rating each | Actual continuous current is thermally limited |
| U1 VOUT1 | 3.3 V | MCP16502 Buck1, 1 A | SAMA7 I/O supply |
| U1 VOUT2 | 1.35 V | MCP16502 Buck2, 1 A | DDR3L |
| U1 VOUT3 | 1.15 V | MCP16502 Buck3, 1 A | SAMA7 core |
| U1 VOUT4 | 1.15/1.25 V | MCP16502 Buck4, 1 A | CPU DVFS via HPM/PB15 |
| `VLDO1` | approximately 2.5 V as fitted | MCP16502 LDO1, 300 mA | Correct the 1.8 V documentation or change the strap |
| `+5V_FPGA`, `+5V_AI` | 5 V | U30/U34 eFuses, nominal current limit about 2.08 A | Firmware gated |
| LTC3569 Buck1 | 3.3 V FPGA I/O | 1.2 A channel | Check final VCCO load and thermal margin |
| LTC3569 Buck2 | 1.8 V FPGA auxiliary | 600 mA channel | Check VCCAUX/VCCBATT/VCCADC load |
| LTC3569 Buck3 | 1.0 V FPGA core/BRAM | 600 mA channel | Check worst-case VCCINT/VCCBRAM load |
| U44 TLV75518 | 1.8 V | 500 mA maximum | Actual current is thermally limited |

The eFuse values above are nominal calculations only. Resistor, IC, temperature, inrush, and thermal tolerances must be included in the final limits.

## 4. Issues requiring fix or formal closure

| ID | Issue | Required fix/closure evidence |
|---|---|---|
| PWR-01 | LTC3569 FPGA rails start simultaneously instead of following the recommended order. | Capture ramp waveforms and VCCO-VCCAUX differential, verify monotonicity and required timing, and obtain design sign-off or sequence the rails. |
| PWR-02 | PGOOD topology is correct, but its downstream use is not identified. | Trace PGOOD in native CAD/netlist and document the monitoring/configuration dependency, or explicitly mark it unused. |
| PWR-03 | No documented timeout and fault policy exists for PE1/PA15 after firmware assertion. | Define firmware timeout/retry behavior and verify TPL5010 U16 watchdog reset drives both GPIOs to a safe state. |
| HW-04 | eFuse UVLO, OVLO, and current-limit values are not reconciled with fitted resistors and tolerances. | Publish min/typ/max thresholds and current limits for U24, U25, U30, U33, and U34. |
| PWR-04 | No complete per-rail load, inrush, or thermal budget. | Add worst-case SAMA7, DDR, FPGA configuration/fabric, AI-board, connector, efficiency, ambient, and thermal calculations. Remove any blanket no-over-current claim. |
| PWR-05 | `VLDO1` documentation says 1.8 V while the fitted R13/R14 strap selects approximately 2.5 V. | Trace all `VLDO1` consumers; change the strap or correct schematic, BOM, and architecture documentation. |
| PWR-06 | LTC3569 Buck3 600 mA capability may be insufficient for the final FPGA VCCINT/VCCBRAM load. | Run Xilinx Power Estimator and include startup, transient, and temperature margin. |
| PWR-07 | `nRST`/watchdog behavior and PE1/PA15 reset-state timing are not measured. | Verify U16 service/reset operation and measure both eFuse EN nodes during cold boot, software reset, watchdog reset, and power-down. |
| PWR-08 | MCP16502 HPM/DVFS firmware sequence is not documented. | Document I2C HPM unmask, valid voltage states, rail settling, and CPU clock-transition order. |
| PWR-09 | FPGA Bank 35 I/O standards may conflict with fixed 3.3 V VCCO. | Review final XDC and provide 2.5 V supply or change the interface if LVDS_25/termination requirements apply. |
| PWR-10 | DNP assembly options can bypass eFuse protection or change default power state. | Add an assembly-variant table and prohibit unreviewed population changes. |
| PWR-11 | eFuse fault, thermal shutdown, auto-retry, and status reporting are not fully documented. | Document fault energy, retry behavior, recovery, and firmware visibility for each switched rail. |
| PWR-12 | FPGA ferrite bead part/impedance information is inconsistent between schematic and BOM. | Select one bead with verified impedance, current rating, and DC resistance; update both records and check VCCADC filtering. |
| PWR-13 | Power tree/source coverage omits some connector, USB, MIPI, backup, and external-board loads. | Expand the power tree and reviewed-sheet list to cover every supply and control/status dependency used in the analysis. |

### Withdrawn findings

- The earlier claim that R325 biases MODE while PGOOD is unconnected is withdrawn; sheet 27 shows the verified PGOOD pull-up described above.
- The earlier claim that C191/C192 create a 0.47 s GPIO RC delay is withdrawn; those capacitors are on U30 input/+5V_MASTER, not on `POW_ONOFF_FPGA`.

## 5. Minimum closure checklist

- [ ] Confirm R34 population and a valid SAMA7 `VBAT`/`VDDBU` source.
- [ ] Correct `VLDO1` voltage documentation or resistor strap.
- [ ] Complete rail load, inrush, current-limit, and thermal budgets.
- [ ] Complete eFuse tolerance calculations.
- [ ] Resolve LTC3569 sequencing and PGOOD usage.
- [ ] Verify watchdog/GPIO reset shutdown behavior.
- [ ] Complete FPGA XDC, power-estimator, and Bank 35 checks.
- [ ] Document DNP variants, fault retry behavior, HPM/DVFS, ferrite selection, and all downstream loads.

## Sources

- [Microchip MCP16502 DS20006275D](https://ww1.microchip.com/downloads/aemDocuments/documents/APID/ProductDocuments/DataSheets/MCP16502-Data-Sheet-DS20006275.pdf)
- [Microchip SAMA7G5 Series DS60001765](https://ww1.microchip.com/downloads/aemDocuments/documents/MPU32/ProductDocuments/DataSheets/SAMA7G5-Series-Data-Sheet-DS60001765.pdf)
- [Microchip SAMA7G54 Hardware Design Considerations DS00004598](https://ww1.microchip.com/downloads/aemDocuments/documents/MPU32/ApplicationNotes/ApplicationNotes/SAMA7G54-Hardware-Design-Considerations-DS00004598.pdf)
- [AMD/Xilinx Answer Record 44225, 7-Series power sequencing](https://xilinx.com/support/answers/44225.html)
- [AMD Artix-7 FPGA data sheet](https://docs.amd.com/api/khub/documents/iAkxxTOk96ANLJqYf2hgrQ/content)
- [TI TPS25947 data sheet](https://www.ti.com/lit/ds/symlink/tps25947.pdf)
