# Page 22 - HALF_BRIDGE_DRIVER

Purpose: review DRV8910-Q1 SPI-controlled outputs for two five-wire motors.

Requirement 5.3.1/5.3.1.1 is conditionally covered: one ten-half-bridge DRV8910-Q1 feeds two five-output connectors. Final compliance depends on the exact motor winding, phase order, voltage/current selection, firmware commutation, and thermal proof.

## Issues

- PAGE-022-01: U20 is also assigned to SN74LV4052 on sheet 23; J13/J14 and C78/C79 are also reused.
- PAGE-022-02: R180 appears to pull SLEEP high, waking the DRV8910 before MCU initialization; prove the safe reset state.
- PAGE-022-03: JP5 is a three-node 12 V/5 V selector but the BOM describes a DNP 0603 jumper. Verify footprint and assembly control.
- PAGE-022-04: validate continuous current and thermal rise for the PK513PA motor; peak current is not a continuous rating.

## Recommendations

Correct annotation first. Verify VM/VDD bypass, SPI timing, SLEEP/FAULT behavior, output current, motor common pins, connector phase order, layout, and EMI.
