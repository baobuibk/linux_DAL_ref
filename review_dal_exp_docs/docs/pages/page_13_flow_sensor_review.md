# Page 13 — FLOW_Sensor

Purpose: review flow-sensor supply, conditioning, and MCU input.

## Requirement result

J4 and J5 are both Molex 53261-0671 and reproduce the SLF3S-0600F vendor pin order: IRQn, SDA, VDD, GND, SCL, NC. Both ports use 3.3 V, I2C pull-ups, PCA9508 buffers, independent enables, and separate IRQ lines. Requirement 5.2.1 is satisfied at schematic level.

## Issues

- PAGE-013-01: verify 3.3 V remains within the sensor's 3.2-3.8 V range at the cable end.
- PAGE-013-02: define I2C address handling because both sensors default to address 8; use the separate enables/IRQ address-change procedure or isolate the buses in firmware.
- PAGE-013-03: verify cable capacitance, bus rate, connector-side ESD, and fault/open-wire behavior.

## Recommendations

Confirm sensor fault/open-wire detection.
