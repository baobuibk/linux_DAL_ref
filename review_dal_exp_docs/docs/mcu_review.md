# MCU / SAMV71 power and configuration review

## Review basis

DAL_EXP U5 (`ATSAMV71Q21B-AABT`) was compared pin-by-pin with the working NANORACK U2, the SAM V71 Xplained Ultra rev. 12 evaluation-board schematic, and the supplied SAM E70/S70/V70/V71 datasheet.

The supplied `Atmel-42408-SAMV71-Xplained-Ultra_User-Guide.pdf` contains the board-level power block diagram and VDDCORE measurement-header description, but not the detailed circuit schematic. The component-level comparison therefore uses Microchip's official `SAM V71 Xplained Ultra Design Documentation` package linked by that guide.

## Power-pin comparison

| SAMV71 pin/group | DAL_EXP connection | Working NANORACK | Result |
|---|---|---|---|
| VDDIN pin 5 | `3.3V_MCU` | Same | Match |
| VDDIO pins 30, 43, 72, 80, 96 | `3.3V_MCU` | Same | Match |
| VDDOUT pin 3 | `+VDDCORE` | Same | Match; internal regulator is used |
| VDDCORE pins 29, 33, 50, 81, 107 | `+VDDCORE` | Same | Match |
| VDDPLL pin 123 | `+VDDCORE` | Same | Functional match; filtering concern below |
| VDDUTMIC pin 139 | `+VDDCORE` | Same | Functional match; filtering concern below |
| VDDUTMII pin 134 | `3.3V_MCU` | Same | Match; must remain powered even if USB is unused |
| VDDPLLUSB pin 143 | `3.3V_MCU` | Same | Functional match; filtering concern below |
| ADVREFP pin 9 | `3.3V_MCU` | Same | Match; must track VDDIN/VDDIO during power transitions |
| ADVREFN pin 8 | GND | Same | Match |
| VBG pin 140 | 5.62 kOhm and 12 pF to GND | Same values/topology | Match; close to datasheet 5.62 kOhm/10 pF example |
| GND pins 44, 61, 95, 115, 135, 138 | GND | Same | Match; layout/plane connection still requires PCB review |

Both designs place one 10 uF bulk capacitor and multiple 100 nF capacitors on `3.3V_MCU` and `+VDDCORE`. DAL_EXP generally uses higher capacitor voltage ratings than NANORACK, but the selected 100 nF and 12 pF MPNs are effectively the same parts despite different value-field voltage text.

## Xplained Ultra power comparison

| Power function | Xplained Ultra rev. 12 | DAL_EXP | Result |
|---|---|---|---|
| VDDIN, VDDIO, VDDUTMII | `VCC_MCU_P3V3` | `3.3V_MCU` | Supply grouping matches. |
| VDDOUT regulator output | C208 = 100 nF plus C215 = 2.2 µF locally from VDDOUT/VDDCORE to ground | VDDOUT joins the shared `+VDDCORE` bank; no dedicated local pair is identified | **Open.** The evaluation board confirms that VDDOUT needs its own local output network. Use the current datasheet's 1 µF ±20% plus 100 nF requirement rather than copying 2.2 µF blindly. |
| VDDCORE pins | C209-C213, five 100 nF capacitors, plus the VDDOUT network | C38-C45, eight 100 nF capacitors, plus C28 = 10 µF | Capacitance quantity is not deficient, but PDF connectivity does not prove close placement or a compliant VDDOUT output capacitor. |
| VDDPLL | VDDCORE through L201 = BLM18PG471SN1, with C214 = 100 nF locally to ground | Directly tied to `+VDDCORE` | **Difference confirmed:** add or qualify the filtered branch. |
| VDDUTMIC | VDDCORE through L202 = BLM18PG471SN1, with C217 = 100 nF locally to ground | Directly tied to `+VDDCORE` | **Difference confirmed:** add or qualify the filtered branch. |
| VDDPLLUSB | Directly tied to `VCC_MCU_P3V3` and the shared decoupling bank | Directly tied to `3.3V_MCU` | Matches the evaluation board, but the evaluation implementation does not waive the current datasheet's USB-PLL ripple/filter recommendation. |
| ADVREFP/ADVREFN | 3.3 V / ground | `3.3V_MCU` / ground | Match. |
| VBG | 5.62 kOhm and 10 pF to ground | 5.62 kOhm and 12 pF to ground | Substantially matches the reference example. |

### MCU-001 disposition

MCU-001 is **partially verified and remains open**. The basic rail assignment is correct; the remaining closure work is the VDDOUT local capacitor network, VDDPLL/VDDUTMIC filtering, VDDPLLUSB ripple/filter qualification, physical capacitor placement, and power-sequencing measurements.

## Configuration-pin comparison

| Pin/function | DAL_EXP | Working NANORACK | Result |
|---|---|---|---|
| NRST pin 83 | 10 kOhm pull-up, 100 nF to GND, watchdog input through 22 ohm, 0-ohm series link to MCU | Same topology | Match |
| TST pin 85 | Test point, no external bias | Same | Match; internal approximately 15 kOhm pull-down makes open normal operation valid |
| JTAGSEL pin 104 | Test point, no external bias | Same | Match; internal approximately 15 kOhm pull-down selects SWD normally |
| PB12/ERASE pin 87 | External pull-down shown as 10 kOhm | External pull-down also present on working board, with a different fitted value | Safe intent; confirm firmware reassigns PB12 only after startup if used as GPIO |
| SWDIO/SWCLK/TRACESWO | Routed to J2 debug header | Same header topology | Match; verify connector pin numbering and target-voltage reference |
| HSDM/HSDP | No functional USB data connection on MCU sheet | Same | Match if high-speed USB is intentionally unused |
| Main crystal | 12 MHz crystal with two 12 pF load capacitors | Same | Topology match; load-capacitance concern below |

## Issues

| ID | Finding | Evidence / impact | Recommendation |
|---|---|---|---|
| MCU-PWR-001 | No dedicated 1 µF plus 100 nF pair is explicitly shown at VDDOUT. | The current datasheet requires 1 µF ±20% plus 100 nF at the internal-regulator output. Xplained rev. 12 uses a dedicated 2.2 µF plus 100 nF pair, while DAL_EXP only shows shared 10 µF/100 nF core-rail capacitance. | Add the current-datasheet 1 µF plus 100 nF directly from VDDOUT to the closest ground and verify placement. Keep the other core decoupling. |
| MCU-PWR-002 | Noise-sensitive supply filtering is incomplete. | Xplained rev. 12 isolates VDDPLL and VDDUTMIC with BLM18PG471SN1 ferrites and local 100 nF capacitors; DAL_EXP connects both directly. Xplained and DAL_EXP both connect VDDPLLUSB directly to 3.3 V, so that comparison cannot waive the current datasheet's USB-PLL filter/ripple guidance. | Add equivalent qualified filtering for VDDPLL/VDDUTMIC. Implement the current VDDPLLUSB recommendation or document ripple/jitter/USB evidence supporting any deviation. Confirm ferrite DC drop and sequencing. |
| MCU-PWR-003 | Power-up tracking is not yet demonstrated. | VDDIN/VDDIO/ADVREFP must rise together and before or consistently with internally generated VDDCORE; VDDUTMII and VDDPLLUSB must meet USB constraints. A matching working schematic is not waveform evidence. | Capture startup/shutdown waveforms at VDDIN, VDDIO, ADVREFP, VDDOUT/VDDCORE, VDDPLL, and VDDUTMIC. |
| MCU-CLK-001 | The 12 MHz crystal is specified for 20 pF load, while C25/C26 are 12 pF each. | Ignoring stray capacitance, two equal 12 pF capacitors produce about 6 pF series load; PCB/pin capacitance raises this but is unlikely to reach 20 pF. NANORACK uses the same network, so this is a shared frequency-margin issue rather than a DAL-only mismatch. | Calculate `CL = C1*C2/(C1+C2) + Cstray`, measure frequency, and either increase load capacitors or select a crystal with a compatible lower CL. Check oscillator drive level and startup margin. |
| MCU-CFG-001 | PB12 is the ERASE system pin at startup. | The external pull-down is safe, but any external circuit or firmware reuse must not assert it high during the erase qualification interval. | Keep a defined pull-down, document PB12/ERASE dual use, and include it in production-programming tests. |
| MCU-DBG-001 | Debug/header pinout and no-connect marks require physical confirmation. | Both boards use the same apparent J2 topology, but PDF graphics alone do not prove connector numbering or cable orientation. | Verify J2 against the mating probe/cable and PCB footprint pin 1. |

## BOM optimization

- DAL_EXP 100 nF parts are described as 25 V and use `CL05B104KA5NNNC`; NANORACK calls the same MPN 10 V. Keep the DAL_EXP description aligned with the manufacturer MPN rather than copying the older text.
- DAL_EXP 12 pF parts use the same `GJM1555C1H120FB01D` MPN as NANORACK. Their 50 V rating is inherent to the selected part and is not a useful cost-reduction target.
- DAL_EXP uses 10 uF/25 V on 3.3 V and 1.2 V rails. A lower-voltage part may reduce cost, but approve it only by effective capacitance under DC bias, temperature, and regulator stability—not nominal voltage alone.
- Reuse the existing qualified 1 µF/25 V BOM class for the VDDOUT capacitor if effective capacitance, ±20% tolerance, and placement meet the datasheet. Do not substitute the Xplained board's 2.2 µF value without a stability justification.
- Do not change the VBG 5.62 kOhm resistor or C0G capacitor solely for part consolidation.

## Release checklist

- [ ] Confirm native-netlist connection of every power and ground pin.
- [ ] Add the VDDOUT 1 µF ±20% plus 100 nF pair at the closest ground.
- [ ] Add or qualify Xplained-style VDDPLL and VDDUTMIC ferrite/100 nF branches.
- [ ] Close VDDPLLUSB filtering/ripple against the current datasheet; Xplained's direct connection is not a waiver.
- [ ] Verify PB12/ERASE, TST, and JTAGSEL startup levels.
- [ ] Calculate and measure the 12 MHz crystal load/frequency.
- [ ] Inspect decoupling and ground-via placement in PCB layout.
- [ ] Measure power-up and power-down sequencing.

## References

- Supplied user guide: `DAL_EXP/.../07_REF/Atmel-42408-SAMV71-Xplained-Ultra_User-Guide.pdf`, especially sections 2.2, 4.1, and 4.2.9.
- [Microchip SAM V71 Xplained Ultra product page](https://www.microchip.com/en-us/development-tool/atsamv71-xult).
- [Official SAM V71 Xplained Ultra design-documentation package](https://ww1.microchip.com/downloads/aemDocuments/documents/OTH/ProductDocuments/BoardDesignFiles/SAMV71-Xplained-Ultra_Design-Documentation.zip), revision 12 target-MCU schematic.
- Supplied `SAM-E70-S70-V70-V71-Family-Data-Sheet-DS60001527.pdf`.
