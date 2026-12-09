# Page 14 - I2C_Sensor_OnBoard

Purpose: review the on-board BME688, LSM6DSOX, and TC1047A sensors.

## Requirement result

U14 LSM6DSOXTR satisfies requirement 5.4.1, U13 BME688 satisfies requirement 5.4.2, and U31 TC1047A satisfies requirement 5.1.5 at schematic level.

## Issues

- PAGE-014-01: U13 BME688 is configured for I2C by pulling CSB high. SDO is strapped low through R144 = 0 ohm, selecting address 0x76; record this in firmware and do not populate the conflicting DNP strap.
- PAGE-014-02: U14 LSM6DSOX address and interrupt polarity must match its SA0 strap and MCU configuration. Correct the ambiguous binary-address notes on the sheet to seven-bit notation.
- PAGE-014-03: confirm total MCU I2C1 pull-up resistance after including all enabled branches, bus capacitance, and PCA9508 behavior.
- PAGE-014-04: BME688 needs an environmental vent/keepout and contamination controls; schematic compliance alone does not prove useful pressure/gas measurements.
- PAGE-014-05: record LSM6DSOX package orientation and board coordinate axes. Confirm INT2, not INT1, is the intended interrupt output.
- PAGE-014-06: verify U31 location is thermally representative of the PCB and not dominated by the MCU, regulators, pumps, or heaters.

## Recommendations

Record every address, strap, axis, interrupt, reset state, and firmware driver in the controlled pin/interface table.
