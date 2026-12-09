# Page 06 - CAN

Purpose: U7 MCP2515 SPI CAN controller and U8 SN65HVD251 5 V transceiver.

## Verified paths

`U6 SPI -> U7 SI/SO/SCK/CS`, U7 TXCAN/RXCAN -> U8 TXD/RXD, and U8 CANH/CANL -> H1. U7 uses an 8 MHz crystal; reset, CS, and interrupt have pull/series networks.

## Issues

- `IF-003`: R37 120 ohms is permanently fitted; this is correct only at a CAN endpoint.
- `IF-004`: no explicit CAN-line TVS/common-mode choke is shown; acceptability depends on whether H1 remains an internal stack connection.
- BOM R43-R46 values do not match the schematic pull-ups/slope resistor.
- Oscillator load, CAN bitrate/sample point, and transceiver slope-control rate are not documented.

## Recommendations

Make termination selectable, reconcile BOM, and verify CAN physical topology, protection environment, oscillator tolerance, baud timing, dominant/recessive levels, and error recovery.
