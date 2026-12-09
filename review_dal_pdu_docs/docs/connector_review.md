# Connector review

## PC104 / board-stack signals

Direction is relative to the PDU. Only explicitly labeled pins are listed; the native netlist must be exported before treating this as the manufacturing ICD.

| Connector pin | Signal | Direction | Electrical class | Destination/source |
|---:|---|---|---|---|
| H1-1 | `CAN_L` | Bidirectional | CAN differential | U8 pin 6 |
| H1-3 | `CAN_H` | Bidirectional | CAN differential | U8 pin 7 |
| H1-19 | `TXD_RS232` | Intended output | RS-232, but presently logic receiver output | U12 pin 12 |
| H1-20 | `RXD_RS232` | Intended input | Presently RS-232 driver output | U12 pin 14 |
| H1-37 | `RS485_B` | Bidirectional | RS-485 B/inverting | U9 pin 7 |
| H1-38 | `RS485_A` | Bidirectional | RS-485 A/non-inverting | U9 pin 6 |
| H1-44 | `PC104_I2C_SDA` | Bidirectional | 5 V open drain | U15 pin 6 |
| H1-45 | `MCU_I2C_IRQ2` | Input | 5 V GPIO | U6 PA5 |
| H1-46 | `PC104_I2C_SCL` | Bidirectional | 5 V open drain | U15 pin 7 |
| H1/H2 power pins shown on sheet 14 | `+12_EPS`, `+5`, PGND | In / out / return | Power | Exact pin list requires netlist reconciliation |

## Other connectors

| Ref | Drawing function | Pin use | BOM/mating status |
|---|---|---|---|
| P1 | UART debug | +5, `RS232_MCU_RX`, `MCU_RS232_TX`, PGND | BOM has one 4-pin Molex line but calls it `UART_CONSOLE`; mate absent |
| P2 | UART console | +5, `CONSOLE_MCU_RX`, `MCU_CONSOLE_TX`, PGND | Missing from BOM; MCU pins are not a USART |
| P3/P4 | +12 input/test | 2-pin power/return | P3 missing; P4 BOM is incorrectly associated with 6-pin MPN |
| P5/P8 | Load output | `VOUT`, `+5_TRANS`, PGND/shield | Missing from BOM under these designators |
| P6/P7 | VOUT and +5_TRANS test | 2-pin power/return | P6 missing; P7 BOM is incorrectly associated with 6-pin MPN |
| P9 | +5 test | 2-pin power/return | Missing from BOM |
| JTAG1/JTAG2 | Split JTAG | supply/ground and TDO/TCK/TDI/TMS/RESET | Missing MPN/mating/keying |
| H3-H6 | Mounting holes/shield | PGND | BOM lacks a mechanical fastener/stack definition |

The BOM part `ESQ-126-14-G-D` is officially a vertical, 2-row, 52-contact, 2.54 mm elevated socket. The sheet symbols visibly stop at pin 50. Samtec lists compatible series including HW, TSW, DW, and EW, but no exact mating assembly is selected for this product.

## Issues

- `CON-001`: 50-pin symbol versus 52-contact H1/H2 MPN; pins 51/52 are not documented.
- `CON-002`: missing or inconsistent BOM entries and no exact mating connectors/cables.
- `IF-001`: H1 RS-232 pins do not presently have the intended electrical direction/level.
- The connector drawing does not provide per-pin current allocation, first-mate ground behavior, keying, orientation, or stack-height tolerance.

## Recommendations

Create a controlled connector ICD generated from the native netlist. Select a matching contact count, add pins 51/52 if the 52-contact part is intentional, specify exact mates and cable assemblies, and verify current per contact plus return-pin allocation. See the [Samtec product page](https://www.samtec.com/products/esq-126-14-g-d) for the verified 52-contact configuration and compatible series.
