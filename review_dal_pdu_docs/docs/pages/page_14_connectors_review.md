# Page 14 - Connectors

Purpose: H1/H2 board-stack interfaces, UART/JTAG headers, +12 input/test points, dual load connectors, and rail bulk capacitance.

## Verified named pins

H1 explicitly carries CAN_L pin 1, CAN_H pin 3, TXD_RS232 pin 19, RXD_RS232 pin 20, RS485_B pin 37, RS485_A pin 38, PC104_I2C_SDA pin 44, MCU_I2C_IRQ2 pin 45, and PC104_I2C_SCL pin 46. Power and PGND are distributed across H1/H2 but require a native-netlist export for a controlled complete table.

## Issues

- `CON-001`: H1/H2 symbols stop at pin 50; BOM part ESQ-126-14-G-D has 52 contacts.
- `CON-002`: multiple connectors/JTAG headers are absent or inconsistently identified in the BOM; no exact mating connector or cable is specified.
- `IF-001`: RS-232 connector pins inherit the reversed U12 electrical path.
- Board-stack power direction, per-contact current, return allocation, keying, pin-1 orientation, shield bonding, and hot-plug order are unspecified.
- Connector-page capacitor and TVS designators disagree with the BOM.

## Recommendations

Export an authoritative connector pin table from the native netlist, reconcile contact count/footprint, select exact mates, and perform an end-to-end continuity/direction review against the mating board before release.
