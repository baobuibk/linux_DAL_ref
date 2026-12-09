# IGRVT-50 DAL-EXP requirements compliance

## Review basis

This trace compares **IGRVT-50 Payload EE Requirements rev 0.4, dated 17-Sep-2026** with **BEE-DAL_EXP schematic rev 1.1.0, dated 18-Sep-2026**. The schematic PDF has 29 sheets. Component capability was checked against the named manufacturers' data, but PCB layout, harness drawings, firmware, load specifications, and test results were not supplied; those items remain verification evidence, not inferred compliance.

Status meanings:

- **Satisfied**: the required quantity and a compatible circuit are explicit in the schematic.
- **Conditional**: the architecture is present, but a pinout, load limit, configuration, or implementation detail still needs closure.
- **Not satisfied**: the schematic conflicts with an explicit requirement.
- **Not demonstrated**: the schematic does not contain enough information to prove the requirement.

## Result

The DAL-EXP design is **not requirements-compliant for release**. Of the 14 DAL-EXP requirements, 6 are satisfied at schematic level, 4 are conditional, 3 are not satisfied, and 1 is not demonstrated. In addition, the `12V_MOTOR` eFuse overvoltage setting can disable the motor/peripheral rail, so requirements that depend on `12V_MOTOR`, `5V_MOTOR`, or `3.3V_MOTOR` cannot be considered operationally closed.

## Requirement trace

| Requirement | Schematic evidence | Status | Required closure |
|---|---|---|---|
| 5.1.1: interfaces for 2x MLX90640/MLX90642 | Sheet 17 has two isolated 3.3 V I2C ports, J15/J17, with pin order SCL/SDA/3.3 V/GND and separate enables. This is electrically plausible for MLX90640/42, but the sheet calls them `CAM`; both sensors normally share address 0x33, so simultaneous access depends on correct buffer-enable sequencing. | **Conditional** | Identify the supported MLX device, publish the cable pinout, and prove firmware never enables both same-address branches simultaneously unless one address is changed. Validate bus capacitance and update rate. |
| 5.1.2: 2x SFH4715AS IR LED/laser drivers | Sheet 18 has two AL8843 PWM drivers and two 53261-0271 outputs. R173/R176 are 0.05 ohm, which programs 2 A nominal. The connectors are annotated `XHP70D`, not SFH4715AS, and the sheet itself says to recalculate the resistor/change the inductor. | **Not satisfied** | SFH4715AS continuous IF is 1.5 A maximum. Use at least the AL8843 table value 0.067 ohm for 1.5 A, or define a pulsed envelope that meets the LED pulse/current/thermal limits. Correct the load annotation and complete inductor, diode, resistor-power, thermal, and default-off calculations. |
| 5.1.3: 4x 12 V Kapton heaters with PWM | Sheet 19 has four independent 12 V low-side AO3400A channels, `HEATER_PWM_1..4`, and J18. | **Satisfied** | Before qualification, record heater resistance/current, MOSFET loss/SOA, connector current, default-off state, PWM frequency, and overtemperature response. |
| 5.1.4: 4x NTC inputs | Sheet 20 has four NTC connector inputs, two dual OPA2340 buffers, and four ADC outputs. | **Satisfied** | Specify the NTC MPN/Beta, divider range, ADC tolerance, and open/short diagnostics. |
| 5.1.5: at least 1 on-board PCB temperature sensor | Sheet 14 has U31 TC1047A feeding `ADC_TEMP_SENSOR`. | **Satisfied** | Verify placement represents PCB temperature and calibrate the ADC conversion. |
| 5.2.1: interfaces for 2x SLF3S-0600F | Sheet 13 has J4/J5, both 53261-0671, with IRQn/SDA/VDD/GND/SCL/NC, 3.3 V, I2C buffering and independent enables. This matches the Sensirion six-pin assignment and its 3.2-3.8 V supply range. | **Satisfied** | Confirm the 3.3 V tolerance at the cable end, cable assembly, I2C address strategy, ESD protection, and bus rate. |
| 5.2.2: at least 5 Bartels pump-driver interfaces | Sheet 15 has U15 `mp-HighDriver4` for four pump outputs and U11, a single-driver position selectable as mp-Lowdriver or mp-Highdriver. The pump SCL/SDA signals route correctly through separate PCA9508 buffers; U11 `/RESET` is tied to GND, and U15 A0/A1 are tied to GND. | **Conditional** | Verify the fitted U11 driver option and each isolated I2C path/address; verify the firmware's I2C0 access, separate buffer selection, and U15 four-channel commands on hardware; then verify output polarity, connector working voltage, and rail budget. |
| 5.2.3: at least 4 latching-solenoid drivers | Sheet 16 U17 MAX22200 provides eight half-bridges, enough for four full bridges/latching valves. A second MAX22200 (U35) and outputs 5-8 remain although the sheet says V1.1 removes four solenoids. | **Conditional** | Keep one four-valve implementation or document why eight valves remain; remove stale circuitry/population, resolve duplicated references, and prove valve voltage/current and full-bridge firmware setup. |
| 5.2.4: 2x BE-A301 inputs on 1x Molex 53261-0871 | Sheet 28 has two sensors on one eight-pin connector, 5 V supply, two 3.3 V pulled-up open-collector outputs per sensor, and ground. The electrical concept is compatible with BE-A301. J21 is `504050-0891`, not the required `53261-0871`. | **Not satisfied** | Replace J21 with 53261-0871 and its correct footprint/mate, then verify brown/black/white/blue wire order, 5 V tolerance, ESD, and fault handling. |
| 5.3.1/5.3.1.1: 2 axes, 2x five-phase PK513A using DRV8910 | Sheet 22 has one 10-half-bridge DRV8910-Q1 and two five-output connectors J13/J14. The topology and channel count match two five-phase motors. | **Conditional** | Freeze the exact motor suffix (`PK513A` versus the sheet's `PK513PA`), winding/pentagon connection and phase order; calculate current/PWM/thermal performance at the selected 5 V or 12 V VM; fix JP5 implementation and reference collisions. |
| 5.3.2: 4 limit inputs for 2x PM-U25 + 2x PM-L25 on 2x Molex 53261-0871 | Sheet 21 has four sensors, four 3.3 V pull-ups, 5 V sensor power, and two eight-pin connectors. The NPN open-collector electrical interface is compatible. J16/J20 are `504050-0891`, not `53261-0871`. | **Not satisfied** | Replace both headers/footprints with 53261-0871 and verify the four-wire order and cable mate. Add cable ESD and define safe open-wire behavior. |
| 5.3.3: 2x burn-wire controls, maximum 1.5 A, on 1x Molex 504050-0491 | Sheet 29 has two PWM low-side AO3400A channels and one correctly named 504050-0491 connector. No load resistance, channel current limit, simultaneous-load analysis, MOSFET thermal analysis, or test evidence proves 1.5 A capability. Two simultaneous 1.5 A loads also consume U33's full nominal 3 A output and 15 W before losses. | **Not demonstrated** | Define burn-wire resistance/tolerance and pulse duration; define whether simultaneous firing is prohibited; prove 1.5 A per channel; add independent fault/current protection as needed; correct the rail and run worst-case hot/cold firing tests. |
| 5.4.1 (document labels it 4.4.1): one LSM6DSOX IMU on board | Sheet 14 has U14 LSM6DSOXTR on 3.3 V I2C with interrupt output. | **Satisfied** | Confirm address strap, orientation, placement, and interrupt firmware. |
| 5.4.2 (document labels it 4.4.2): one BME688 on board | Sheet 14 has U13 BME688 on 3.3 V I2C. The device includes barometric pressure sensing. | **Satisfied** | Confirm address, vent exposure/keepout, contamination controls, and self-heating mode. |

## Cross-cutting release blockers

### EXP-REQ-001 - 12 V motor eFuse threshold is incompatible with its input

On sheet 7, U27 receives `STX_12V`, but its 470 kohm/133 kohm OVLO divider is annotated as a 5.44 V trip. A 12 V nominal input therefore exceeds the configured threshold. `12V_MOTOR` feeds the 5 V motor buck and the robotic/peripheral domain, so this can disable the DRV8910, limit sensors, bubble detectors, and burn-wire channels.

**Action:** redesign U27 UVLO/OVLO for the actual 11.2-13.5 V system range with tolerances and transients, then verify startup and load steps. Do not approve any motor-domain requirement before this is closed.

### EXP-REQ-002 - Rev 1.1 additions are not uniquely annotated

Sheets 28-29 reuse existing references. Examples include J10, C62, R89/R95/R100, R166-R169, and other symbols already present on earlier sheets. The rev 1.0 BOM does not contain Q5/Q6 or D22/D23 as unique burn-wire parts and still represents the conflicting older annotation.

**Action:** re-annotate the complete project, compile the native schematic, regenerate BOM/netlist/PnP from rev 1.1, and compare quantities against all 29 sheets.

### EXP-REQ-003 - Requirements and design identifiers are ambiguous

The requirement names `PK513A`, while the schematic says `PK513PA`. The requirement asks for SFH4715AS while the IR output annotation says XHP70D. The schematic note says V1.1 removes four solenoids, yet U35 and channels 5-8 remain. These are configuration-control defects even where circuit capacity is adequate.

### Pump sheet 15 review correction

The earlier review misread the extracted schematic text as showing crossed SCL/SDA nets, an undefined U11 reset, and high U15 address straps. These findings are withdrawn. The corrected schematic interpretation is: SCL and SDA pass through U16/U12 to their corresponding driver pins; U11 `/RESET` is tied to GND; U15 A0 and A1 are tied to GND. U11 may be selected as mp-Lowdriver or mp-Highdriver.

**Remaining action:** firmware now uses I2C0, selects the matching U11 (PA28) or U15 (PC17) buffer, and provides U15 four-channel commands. Verify each isolated bus/address and all five outputs on the assembled board. Electrical output, connector, and shared-rail qualification remain open.

## Manufacturer evidence used for compatibility

- Sensirion, [SLF3S-0600F datasheet](https://sensirion.com/resource/datasheet/slf3s-0600f): 3.2-3.8 V, I2C, 53261-0671 pinout IRQn/SDA/VDD/GND/SCL/NC.
- ams OSRAM, [SFH4715AS datasheet](https://look.ams-osram.com/m/3a147ddac0391319/original/FH-4715AS.pdf): 1.5 A maximum continuous forward current; 3 A only for limited pulse conditions.
- Diodes Incorporated, [AL8843 datasheet](https://www.diodes.com/datasheet/download/AL8843.pdf): `IOUT = 0.1/RSET`; 0.05 ohm selects 2 A and 0.067 ohm selects 1.5 A.
- Panasonic, [BE-A301 product data](https://industry.panasonic.com/global/en/products/fasys/sensor/particular/number/be-a301): 5-24 V supply, two NPN open-collector outputs.
- Panasonic, [PM-L25 product data](https://industry.panasonic.com/ap/en/products/fasys/sensor/micro/number/pm-l25): 5-24 V supply and NPN open-collector output; PM-U25 is the same PM-25 interface family.
- Bartels Mikrotechnik, [pump-driver data](https://bartels-mikrotechnik.de/product/pump-driver/): mp-Highdriver4 controls up to four BP7 pumps; the drivers use I2C.
- Bartels Mikrotechnik, [Electronic Driver Datasheet](https://bartels-mikrotechnik.de/wp-content/uploads/2025/03/electronic-driver-datasheet-v1.6.pdf): exact mp-Highdriver/mp-Highdriver4 pinouts, 2.7-5.5 V supply, address straps, and `/RESET` requirement for I2C mode.
- Molex, [Pico-Lock 1.5 product specification](https://www.molex.com/content/dam/molex/molex-dot-com/products/automated/en-us/productspecificationpdf/504/504051/5040511001-PS-000.pdf): 150 V AC RMS/DC working-voltage rating and current by circuit count/wire gauge.
- Analog Devices, [MAX22200 product data](https://www.analog.com/en/products/max22200.html): eight half bridges configurable as four full bridges for latching valves.
- Texas Instruments, [DRV8910-Q1 product data](https://www.ti.com/product/DRV8910-Q1): ten half bridges, SPI control, 4.5-32 V operation, and 1 A RMS per output.
- Bosch Sensortec, [BME688 product data](https://www.bosch-sensortec.com/en/products/environmental-sensors/gas-sensors/bme688): integrated barometric pressure sensing and I2C/SPI.

## Verification required for final acceptance

1. Correct the three explicit connector mismatches and the SFH4715AS current/load identity.
2. Correct U27 thresholds and demonstrate all motor-domain rails under 11.2-13.5 V input and worst-case load.
3. Re-annotate and regenerate the complete rev 1.1 manufacturing data.
4. Produce a controlled peripheral/harness pinout for J4/J5, J6/J8/J9, J10/J13/J14, J15/J17, J16/J20/J21, and J18/J19.
5. Verify both isolated pump I2C paths and driver addresses on the assembled board; complete I2C0 firmware, buffer-enable selection, and U15 four-channel support.
6. Run bring-up tests covering both flow sensors, both IR arrays, all five pumps, four latching valves, two motors/four limits, four heaters/four NTCs, both bubble detectors, and both 1.5 A burn-wire channels.
