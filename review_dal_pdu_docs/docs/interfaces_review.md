# Interfaces and data paths

## Data-path diagram

```mermaid
flowchart LR
  MCU["ATmega128A"]
  MCP["MCP2515"]
  CANPHY["SN65HVD251"]
  RS485["MAX485"]
  RS232["SN65C3232"]
  PCA["PCA9508"]
  EEPROM["24LC04B"]
  PM["PAC1934"]
  PC104["H1/H2"]
  DBG["P1 debug"]
  CON["P2 console"]

  MCU <-->|SPI| MCP <--> CANPHY <-->|CANH/CANL| PC104
  MCU <-->|PD4/PD5 + DIR| RS485 <-->|A/B| PC104
  MCU -. "incorrect direction" .-> RS232 <-->|RS-232| PC104
  MCU <-->|TWI PD0/PD1| EEPROM
  MCU <-->|TWI| PM
  MCU <-->|GPIO I2C pair| PCA <-->|buffered I2C| PC104
  MCU <-->|USART0 logic| DBG
  MCU -. "PE3/PE4 are not USART" .-> CON
```

## Path checks

| Interface | PDU controller path | Connector path | Result |
|---|---|---|---|
| CAN | U6 SPI -> U7 MCP2515 -> U8 SN65HVD251 | H1 pins 1 `CAN_L`, 3 `CAN_H` | Functionally coherent; termination/protection conditional |
| RS-485 | U6 PD4/PD5/PD6 -> U9 MAX485 | H1 pins 37 `B`, 38 `A` | Direction control coherent; bias too weak and BOM wrong |
| RS-232 | U6 USART0 PE0/PE1 -> U12 | H1 pins 19/20 | **Driver/receiver direction is reversed** |
| Local I2C | U6 PD0/PD1 | U10 PAC1934, U14 EEPROM, U5 converter | Pin functions valid; pull-up BOM is not |
| Buffered I2C | U6 PE6/PE7 GPIO -> U15 | H1 pins 44 SDA, 46 SCL | Electrical buffer is bidirectional; software I2C and rise time need proof |
| Debug UART | U6 USART0 logic | P1 | Conflicts functionally with broken RS-232 path; 5 V logic level must be documented |
| Console | U6 PE3/PE4 | P2 | Not a hardware USART |

## Issues

- `IF-001`: RS-232 direction reversal.
- `IF-002`: RS-485 idle bias is about `5 V × 120/(10k + 120 + 10k) = 29.8 mV`, below the MAX485's conventional 200 mV decision margin.
- `IF-003`: R37 and R48 are fixed 120-ohm terminations; only bus endpoints should populate them.
- `IF-004`: no explicit cable-side ESD/surge parts are shown.
- `I2C-001`: assembled pull-ups cannot be trusted until BOM synchronization.
- `MCU-001`: console pin functions do not match its name.

## Recommendations

Correct RS-232 channel direction, calculate RS-485 bias including all nodes and termination, and provide DNP/configurable termination. Define whether interfaces stay within the PC104 stack or leave the enclosure; qualify protection accordingly. Measure I2C rise/fall times and serial eye margins at maximum cable length and baud rate.
