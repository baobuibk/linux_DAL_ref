# Motor and actuator driver review

## Review basis

| Source | Use in this review |
|---|---|
| DAL_EXP schematic sheets 15, 16, and 22-25 | Design under review |
| DAL_EXP BOM `BEE-DAL_EXP_V1.0.xlsx` | Population and MPN check |
| Supplied TMC2209 datasheet Rev. 1.09 | Stepper-driver requirements |
| TI DRV8910-Q1 datasheet | Multi-half-bridge limits and safe-state behavior |
| Working NANORACK `BEE-PC2_EXP_V1.2.0.pdf`, sheets 19-20 | Shared high-driver and MAX22200 comparison |

The NANORACK reference does not contain the DAL_EXP TMC2209, DRV8910, UART mux, or step-limit isolator circuits. It cannot validate those additions. It does provide a baseline for the copied high-driver and MAX22200 sections.

## Architecture

```mermaid
flowchart LR
  MCU["SAMV71"] -->|"SPI1 + SLEEP/FAULT"| DRV["U20 DRV8910-Q1"]
  DRV --> J5A["J13: 5-wire motor 1"]
  DRV --> J5B["J14: 5-wire motor 2"]
  MCU -->|"UART1 through mux"| MUX["U20 SN74LV4052"]
  MUX --> T1["U21 TMC2209"]
  MUX --> T2["U22 TMC2209"]
  MUX --> T3["U23 TMC2209"]
  T1 --> J8A["J13: stepper 1"]
  T2 --> J8B["J14: stepper 2/3"]
  LIMIT["J16 limit loops"] --> ISO["U24 TLP291-4"] --> MCU
```

The diagram exposes the current annotation collisions: U20, J13, and J14 identify two different components.

## Release-blocking issues

| ID | Finding | Evidence | Impact | Required correction |
|---|---|---|---|---|
| MOT-001 | Duplicate component designators exist across motor sheets. | Sheet 22 uses U20=DRV8910, J13/J14=5-pin connectors, C78/C79=47 uF. Sheet 23 reuses U20=SN74LV4052, J13=8-pin connector, C78=100 nF, and C79=1 uF. | BOM, placement, assembly, and service documentation are ambiguous. | Re-annotate the entire project, regenerate BOM/PnP, and rerun duplicate-designator checks. |
| MOT-002 | The BOM does not contain the TMC2209 section. | U21/U22/U23, SN74LV4052, U24 TLP291-4, and many sheet 23-25 passives are absent. BOM U20 is only DRV8910; J13/J14 are only 5-pin connectors. | The board cannot be procured or assembled as drawn. | Regenerate BOM from the corrected project and compare reference sets against PCB and PnP. |
| MOT-003 | TMC2209 sense resistors are drawn as 220 ohm. | R187/R188, R200/R201, and R213/R214 connect BRA/BRB to ground and are `220R`. The datasheet requires low-ohmic current-sense resistors; 0.22 ohm corresponds to about 0.96 A RMS at full scale. | Motor current will be essentially unavailable. | Select RSENSE from rated current with pulse-power, tolerance, and Kelvin-layout checks. If internal sensing is intended, tie BRA/BRB directly to ground and program internal-Rsense before enabling. |
| MOT-004 | Charge-pump capacitor value is wrong. | C86/C96/C106 are 100 nF between CPO and CPI; datasheet requires 22 nF, 50 V. | Operation is outside the documented application circuit. | Change all three to 22 nF/50 V X7R close to the pins. |
| MOT-005 | 5VOUT capacitor is outside the specified range. | C87/C97/C107 are 10 uF; datasheet specifies 2.2-4.7 uF ceramic. | Regulator startup/stability is not demonstrated. | Change to a qualified 2.2 uF or 4.7 uF ceramic with a short ground loop. |
| MOT-006 | Default current reference is zero unless firmware reconfigures it. | Each VREF upper resistor is DNP and 100 kOhm pulls VREF to ground. TMC2209 resets with analog current scaling enabled. | Motors have negligible startup current; operation depends on undocumented UART writes. | Fit a safe VREF divider or verify firmware configuration before ENN becomes active. |
| MOT-007 | Step-limit LED inputs have no on-board current limiting. | J16 connects each IN/OUT pair directly across a TLP291-4 LED. | An externally applied voltage without series resistance can damage U24. | Add resistance/protection for the field voltage or specify an external current-limited loop; add reverse protection if polarity can reverse. |
| MOT-008 | TMC2209 ENN defaults to enabled. | `MCU_MOTOR1_EN`, `MCU_MOTOR2_EN`, and `MCU_MOTOR3_EN` each have a 10 kOhm pull-down, while ENN is active-low. The datasheet warns to start with ENN high. | Drivers can become active before current, mode, and UART registers are configured. | Change to a pull-up/default-disabled arrangement with firmware polarity corrected, or provide equivalent hardware gating. |

## Additional issues and optimization

| ID | Finding | Recommendation |
|---|---|---|
| MOT-009 | DRV8910 SLEEP appears pulled high, waking it before MCU initialization. | Prefer hardware-safe sleep or prove reset defaults cannot energize a winding; verify wake delay. |
| MOT-010 | JP5 is a three-node 12 V/5 V selector, but BOM describes a DNP 0603 jumper. | Use a clear 3-pad selector or mutually exclusive 0-ohm options and define variants. |
| MOT-011 | Four 470 pF output-to-ground capacitors are fitted per TMC2209. | Treat as EMI options; populate after EMC and driver-loss tests. |
| MOT-012 | DIAG/INDEX use 220-ohm series resistors but pull states are undocumented. | Verify output configuration, required pulls, and polarity. |
| MOT-013 | Three TMC2209s share one UART through an analog mux. | Prove default selection, break-before-make, signal integrity, and no back-powering. |
| MOT-014 | Each TMC channel repeats two 47 uF plus two 10 uF MLCCs on 12 V. | Specify effective capacitance at 12 V; consider qualified shared low-ESR bulk plus local ceramics after inrush/load-step tests. |

## Comparison with working NANORACK

| Function | NANORACK working board | DAL_EXP | Result |
|---|---|---|---|
| High-driver I2C level shifting | PCA9508, 3.3 V/5 V, 22-ohm series, pull-ups, 100 nF bypass | Same basic topology; downstream block expanded | No major topology mismatch observed; verify new symbol and connector map. |
| MAX22200 solenoid driver | 4.7 uF + 100 nF VM bypass, 1 uF VCP, 22 nF CFP-CFN, 2.2 uF V18, 20 kOhm IREF, 22-ohm digital series | Corresponding values present on U17/U35 | Closely matches working reference; retain functional values. |
| TMC2209 stepper | Not present | New U21-U23 | Validate from TMC2209 datasheet, not by analogy. |
| DRV8910 five-wire motor driver | Not present | New U20 | Validate from TI datasheet and target motor data. |
| Step-limit optocoupler | Not present | New U24 | Requires an independent interface specification. |

## Verification before release

- [ ] Correct project-wide annotation and regenerate BOM/PnP.
- [ ] Calculate RSENSE, VREF, IRUN/IHOLD, and dissipation for each motor.
- [ ] Correct CPO-CPI and 5VOUT capacitors on all three TMC2209s.
- [ ] Confirm ENN/STDBY/SPREAD/MS1/MS2 reset states and UART sequence.
- [ ] Review exposed-pad, Kelvin-sense, charge-pump, bulk-capacitor, and output layout.
- [ ] Test open/short motor, stall, hot plug, back-EMF, current limit, thermal shutdown, and watchdog reset.
- [ ] Verify J13/J14/J16 mating connectors and cable pin order after re-annotation.
