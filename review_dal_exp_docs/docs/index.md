# DAL_EXP hardware design review

## Priority issues

| ID | Finding | Status / required closure |
|---|---|---|
| PWR-001 | DAL_EXP's 12 V eFuses do not cover the required 11.2-13.5 V range: U1 has a 13.2 V nominal OVLO (about 12.78 V worst-case low), and U27 incorrectly uses the 5 V divider. | **Release blocker:** redesign U1 and U27 using the PDU threshold/enable cell, with DAL_EXP-specific current and timing calculations. |
| MCU-001 | SAMV71 supply-pin grouping matches the Xplained Ultra, but DAL_EXP omits the evaluation design's dedicated VDDOUT capacitor pair and its ferrite-isolated VDDPLL/VDDUTMIC branches. VDDPLLUSB is direct on both designs and remains a datasheet-level concern. | **Partially verified:** retain the basic rail assignments; correct local decoupling/filtering and verify layout and sequencing. |
| GPIO-001 | The 144-pin [reviewed pin-mux workbook](assets/DAL_EXP_SAMV71_pin_mux_review.xlsx) confirms two blocking conflicts: PB6/SWDIO cannot provide TWIHS1 SCL (PB5 is the legal TWCK1 pin), and PA0 heater 2 plus PA11 IR LED 1 both select PWMC0_PWMH0; PA1 heater 3 is that channel's complementary PWML0. | **Release blocker:** re-route I²C1 clock and allocate independent heater/IR PWM resources. Then prove native netlist, firmware mux, and simultaneous operation. |
| IF-001 | Serial, CAN, console, sensor, camera, and motor-control paths require end-to-end direction, termination, protection, and mating verification. | Open: close every interface against a pin-to-pin ICD. |
| BOM-001 | The BOM does not demonstrate effective capacitance, rail assignment, DNP status, or agreement with the rev 1.1 schematic. | Open: regenerate and automatically compare manufacturing outputs. |
| CON-001 | Connector mating, orientation, signal assignment, grounds, and current capacity are not fully approved. | Open: approve a connector and harness mating table. |
| MOT-001 | Motor sheets reuse U20, J13/J14, C78/C79, and other references; TMC2209/mux/isolator parts are absent from the BOM. | **Release blocker:** re-annotate and regenerate BOM/PnP. |
| MOT-003 | Six TMC2209 BRA/BRB resistors are shown as 220 ohm instead of calculated sub-ohm current-sense values. | **Release blocker:** select the sense resistance from actual motor current. |
| MOT-004 | TMC2209 CPO-CPI capacitors are 100 nF instead of 22 nF/50 V; 5VOUT uses 10 µF instead of the specified 2.2-4.7 µF. | **Release blocker:** correct all three driver channels. |
| MOT-008 | All three active-low TMC2209 ENN pins are pulled low, enabling the drivers before configuration. | **Release blocker:** implement a hardware-default-disabled state. |
| REQ-001 | IR driver R173/R176 = 0.05 ohm selects 2 A, above the SFH4715AS 1.5 A continuous maximum; loads are annotated XHP70D. | **Requirement failure:** correct the current and load definition. |
| REQ-002 | Bubble J21 and limit J16/J20 use 504050-0891 instead of required 53261-0871 connectors. | **Requirement failure:** change schematic, footprints, BOM, and harnesses. |
| REQ-003 | U27's 5.44 V OVLO network is used on `STX_12V`, disabling the motor domain. | **Release blocker:** apply the corrected 12 V eFuse solution. |
| REQ-004 | Sheets 28-29 reuse references and are not represented as unique rev 1.1 BOM items. | **Release blocker:** re-annotate the whole project and regenerate outputs. |
| REQ-005 | Pump SCL/SDA paths are correctly routed; U11 `/RESET` and U15 A0/A1 are tied to GND. DAL I2C0 firmware paths are implemented; board tests remain open. | **Conditional:** verify isolated addresses, buffer selection, five output channels, and electrical limits on hardware. |
| MCU-PWR-001 | DAL_EXP has shared core-rail capacitance but no explicit local VDDOUT pair. Xplained uses dedicated 2.2 µF plus 100 nF; the current datasheet requires 1 µF ±20% plus 100 nF. | Open: implement the current datasheet network at VDDOUT and verify placement. |
| MCU-PWR-002 | DAL_EXP omits the Xplained ferrite/100 nF branches on VDDPLL and VDDUTMIC. VDDPLLUSB is direct on both boards but still requires current-datasheet qualification. | Open: add/qualify PLL and UTMI filtering and measure ripple/jitter. |
| MCU-CLK-001 | The 12 MHz crystal specifies 20 pF load but uses two 12 pF capacitors without a complete load calculation. | Open: calculate and measure oscillator margin. |
| PC104-001 | OBC H2 pins 23/24 output `+12V_PC104`, while DAL_EXP treats the contacts as `BUS_5V` input. | **Release blocker:** do not mate the boards until the power pins agree. |
| PC104-003 | DAL_EXP uses PA31/`SPI0_NPCS1`, but SAMV71 client mode requires `SPI0_NPCS0/NSS`; PB2 is already routed to H1 pin 21. | Use PB2/H1 pin 21 and update pinmux/net names. |
| PC104-004 | DAL_EXP and OBC assign incompatible RS-422 directions/polarities to pins 7/9/11/13/15. | Open: issue one common pinout and remap the hardware. |

## Suggested solutions

| ID | Recommended action | Closure evidence |
|---|---|---|
| PWR-001 | Use the PDU-derived 499k/16.9k/47.5k input-referenced UVLO/OVLO chain and MOSFET shutdown topology on U1 and U27. Recalculate ILIM, dV/dt, ITIMER, output capacitance, inrush, and thermal behavior separately for each branch. | Updated schematic/BOM plus measured UVLO, OVLO, startup, shutdown, overload, and recovery results. See the detailed implementation below. |
| MCU-001 | Retain the verified rail grouping. Add the current-datasheet 1 µF ±20% plus 100 nF directly at VDDOUT, and add Xplained-style BLM18PG471-class ferrite plus 100 nF branches for VDDPLL and VDDUTMIC. Close VDDPLLUSB independently against its current ripple/filter requirement. | Native-netlist check, placement screenshots, and startup/shutdown and ripple measurements on VDDOUT/VDDCORE, VDDPLL, VDDUTMIC, and VDDPLLUSB. |
| GPIO-001 | Use the [pin-mux workbook](assets/DAL_EXP_SAMV71_pin_mux_review.xlsx) as the controlled 144-pin baseline. Move I²C1 SCL from the PB6/SWDIO branch to PB5/TWCK1 (or another legal TWIHS bus), with SWO/debug population mutually exclusive. Move heater 2, heater 3, or IR LED 1 to independent PWM resources; confirm PA26/PA27 TC2 waveforms can independently serve heaters 4/1. Retain PB2/`SPI0_NPCS0` for PC104 client select. | Corrected schematic/netlist and workbook, compile-time firmware mux table, simultaneous PWM/I²C/SPI tests, and reset-state measurements. |
| IF-001 | Produce end-to-end tables from MCU pin through transceiver/protection/connector to the mating device. Add configurable termination and protection where required. | Approved interface-control document plus loopback or connected-device tests. |
| BOM-001 | Re-annotate first, then regenerate BOM, netlist, and PnP from the released native project. Automatically compare designator, value, MPN, footprint, and fitted/DNP state. | Zero unexplained schematic-to-BOM differences and approved capacitor derating report. |
| CON-001 | Define connector and mate MPN, keying, orientation, pin 1, signal, return, voltage, maximum current, wire gauge, and harness drawing for every interface. | Signed mating table and continuity/current-capacity inspection of the first harness. |
| MOT-001 | Re-annotate the complete project so every motor component is unique, then regenerate all production outputs. | ERC-clean schematic and one-to-one BOM/PnP/netlist comparison. |
| MOT-003 | Replace each 220-ohm BRA/BRB value with a calculated low-ohmic shunt based on motor rated/RMS current, TMC2209 current scale, tolerance, pulse power, and Kelvin routing. | Current-setting calculation and measured winding current at minimum/nominal/maximum commands. |
| MOT-004 | Fit 22 nF/50 V at every CPO-CPI pair and a datasheet-compliant 2.2-4.7 µF capacitor at every 5VOUT pin. | BOM/netlist confirmation and driver startup/charge-pump measurement. |
| MOT-008 | Pull every ENN high so drivers remain disabled during reset; firmware must configure current and motion registers before asserting enable. | Reset/power-cycle scope capture showing inactive motor outputs until commanded. |
| REQ-001 | Change R173/R176 to at least the AL8843 table value of 0.067 ohm for 1.5 A, or define a lower qualified current. Correct `XHP70D` to SFH4715AS and recalculate inductor, diode, shunt power, PWM envelope, and thermal rise. | Measured peak/average LED current and temperature within SFH4715AS limits. |
| REQ-002 | Replace J21, J16, and J20 with the required 53261-0871 connector system and update footprints, BOM, mates, pinout, and harness drawings together. | Mechanical fit, pin-continuity, and sensor functional tests using production harnesses. |
| REQ-003 | Apply the PWR-001 12 V threshold network to U27; do not retain the 470k/133k 5 V divider. | U27 remains on from 11.2 through 13.5 V and trips only outside approved limits. |
| REQ-004 | Run whole-project annotation after integrating sheets 28-29; remove every duplicated designator and regenerate the rev 1.1 BOM/netlist/PnP. | Automated duplicate-reference check and zero unexplained manufacturing-output differences. |
| REQ-005 | Keep the corresponding SCL/SDA routing, U11 reset-to-GND, and U15 A0/A1 ground straps; confirm fitted driver/address. | I²C scan and read/write tests for each isolated pump path across reset and enable cycles. |
| MCU-PWR-001 | Add the current-datasheet 1 µF ±20% plus 100 nF directly from VDDOUT to its closest ground. The Xplained Ultra uses a dedicated 2.2 µF plus 100 nF pair, confirming the local-output-capacitor architecture but not superseding the current 1 µF requirement. | Placement review and regulator startup/ripple measurement across voltage and temperature. |
| MCU-PWR-002 | Add Xplained-style ferrite-plus-100 nF branches for VDDPLL and VDDUTMIC. Because Xplained also connects VDDPLLUSB directly to 3.3 V, close the current datasheet's USB-PLL ripple/filter requirement separately rather than treating the evaluation board as a waiver. | Layout evidence plus PLL clock, USB, ripple, jitter, and EMC qualification results. |
| MCU-CLK-001 | Calculate `CL = (C1 × C2)/(C1 + C2) + Cstray` using measured/estimated stray capacitance, select capacitors for the crystal's 20 pF load, and verify drive level. | Frequency error, startup-time, and negative-resistance margin across temperature and voltage. |
| PC104-001 | Create one OBC-to-DAL_EXP power pinout. Move DAL_EXP `BUS_5V` to approved 5 V contacts or revise both boards so pins 23/24 carry the same voltage and direction. | Continuity and powered mating test with current-limited supplies before unrestricted connection. |
| PC104-003 | Use PB2/`SPI0_NPCS0` on H1 pin 21 as the client-select input. Rename misleading chip-select nets and update firmware pinmux. | Logic-analyzer capture of select, clock, MOSI, and MISO during a complete transaction. |
| PC104-004 | Define one RS-422 TX/RX polarity and pin assignment for both boards, then remap DAL_EXP/OBC nets and explicitly set R229-R232 population. | Pin-to-pin continuity check and bidirectional RS-422 test with termination installed only at endpoints. |

### PWR-001 implementation detail

Apply this change to both 12 V eFuses: U1 (`STX_12V` to `12V_EXP`) and U27 (`STX_12V` to `12V_MOTOR`).

| Item | Recommended implementation |
|---|---|
| Threshold network | Reuse the PDU connection: `STX_12V -> 499k -> EN/UVLO node -> 16.9k -> OVLO node -> 47.5k -> GND`. Use 1% or better resistors. |
| Expected thresholds | Approximately 10.50 V UVLO and 14.23 V OVLO nominal. Including TPS25947 rising-threshold limits and 1% resistor tolerance, calculated UVLO is 10.17-10.89 V and OVLO is 13.78-14.77 V. This keeps the eFuse on throughout the required 11.2-13.5 V range. |
| MCU shutdown | Connect an N-channel MOSFET from EN/UVLO to ground, as in the PDU, so the MCU can force the eFuse off. |
| Safe reset state | DAL_EXP actuators must remain off during reset. Do **not** copy the PDU gate pull-down unchanged: bias the shutdown MOSFET on during MCU reset, then require deliberate firmware control to enable the rail. Confirm that this bias cannot back-power an unpowered MCU GPIO. |
| Current limit | Select separately for each DAL_EXP branch using `RILM = 3334 / ILIM`. Do not automatically copy the PDU's 2.21k value or DAL_EXP's existing 1.6k value. Include continuous load, startup peak, wire/connector rating, and TPS25947 tolerance. |
| Startup/fault timing | Recalculate dV/dt capacitor, ITIMER capacitor, output capacitance, inrush energy, short-circuit behavior, reverse energy, and thermal rise for each branch. Do not copy the PDU timing parts without this calculation. |

Implementation sequence:

1. Replace U1's 470k/47k network and U27's incorrect 470k/133k network with the PDU-derived 12 V threshold network.
2. Implement a defined hardware-default-off MCU control state for both switched rails.
3. Complete separate `12V_EXP` and `12V_MOTOR` load/current/inrush budgets and select ILIM and timing parts.
4. Update the native schematic, BOM, PCB/netlist, firmware polarity, and power-state documentation together.
5. Bench-test cold start, 11.2-13.5 V operation, UVLO/OVLO trip and recovery, MCU reset/shutdown, maximum capacitive startup, overload, and short circuit before closing PWR-001.

## Scope and conclusion

This review applies the reusable hardware-review playbook in `docs/review.md` to the DAL_EXP design.

| Source | Revision / evidence |
|---|---|
| Requirements | `DAL_EXP/.../07_REF/IGRVT-50 Payload EE Requirements.docx.pdf`, rev 0.4, dated 17-Sep-2026 |
| Schematic PDF | `DAL_EXP/.../02_schematic_pdf/BEE-DAL_EXP_V1.1.pdf`, 29 schematic sheets, revision 1.1.0, dated 18-Sep-2026 |
| PDU power reference | `SpaceLiinTech_BEE_DAL_PDU_HW_V1.0/02_Sche_PDF/DAL_PDU.pdf`, revision 1.1.0, dated 15-Sep-2026 |
| MCU evaluation reference | Supplied `Atmel-42408-SAMV71-Xplained-Ultra_User-Guide.pdf` plus Microchip's official rev. 12 design-documentation schematic |
| Native schematic | `DAL_EXP/.../01_DESIGN/*.SchDoc` |
| BOM | `DAL_EXP/.../03_BOM/BEE-DAL_EXP_V1.0.xlsx` |
| References | SAMV71 family datasheet, MAX3232, TMC2209, AL8843, connector catalogue and design notes |

The design is not compliant with IGRVT-50 rev 0.4 for release. The [requirements trace](requirements_compliance.md) records 6 satisfied, 4 conditional, 3 not-satisfied, and 1 not-demonstrated DAL-EXP requirements. Explicit failures include the SFH4715AS driver current/load definition and required connector families for bubble and limit sensors. Pump schematic routing is recorded as correct; firmware bus/buffer/channel support and bench verification remain open. The 12 V eFuse thresholds and rev 1.1 reference/BOM collisions are cross-cutting release blockers. The PDU's verified 12 V TPS25947 threshold/enable cell is a suitable redesign reference, subject to DAL_EXP-specific current, inrush, and fault sizing.

## Review method

Review page-by-page first, then close subsystem issues. Record evidence, impact, recommendation, verification method, owner, target revision, and status for every item. Use `Incorrect` only when the connection/value is proven wrong; use `Needs confirmation` when native netlist, layout, or measurement is still required.
