# Page 05 - MCU

Purpose: ATmega128A controller, clocks, power filtering, reset, ADC reference, SPI, I2C, serial GPIO, interrupts, and JTAG.

## Verified functions

- PB0-PB3 correctly support SPI SS/SCK/MOSI/MISO for MCP2515.
- PD0/PD1 correctly support TWI SCL/SDA.
- PE0/PE1 correctly support USART0 RXD0/TXD0.
- PF1 is ADC1 for `TEMP`; PF4-PF7 are JTAG pins.
- AVCC is ferrite-filtered and AREF is bypassed to PGND in the schematic.

## Issues

- `MCU-001`: PE3/PE4 are not USART TX/RX but are labeled console TX/RX.
- `BOM-002`: X1 is 16 MHz in the schematic but the BOM MPN identifies a 12.0 MHz part and calls it XC1.
- `MCU-002`: reset/JTAG values conflict with BOM.
- `BOM-001`: C59 and R33-R36 have hazardous BOM mismatches.
- RS-485 uses PD4/PD5 as RX/TX GPIO rather than native USART1 PD2/PD3; implementation and baud capability are not defined.

## Recommendations

Use PD2/PD3 for a second hardware UART, repair console assignments, then issue a complete firmware pin map. Recalculate both crystal loads and verify reset timing plus brownout fuse configuration.
