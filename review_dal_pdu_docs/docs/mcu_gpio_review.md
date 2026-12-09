# MCU and GPIO review

## ATmega128A pin-function check

| U6 pin | Port/function | Schematic net | Direction at MCU | Result |
|---:|---|---|---|---|
| 2 | PE0 / RXD0 | `RS232_MCU_RX` | In | Valid USART0 RX pin; external level path is wrong |
| 3 | PE1 / TXD0 | `MCU_RS232_TX` | Out | Valid USART0 TX pin; external level path is wrong |
| 5 | PE3 / OC3A/AIN1 | `MCU_CONSOLE_TX` | Out | **Not a USART TX pin** |
| 6 | PE4 / OC3B/INT4 | `CONSOLE_MCU_RX` | In | **Not a USART RX pin** |
| 7 | PE5 / OC3C/INT5 | `TPL5010_MCU_WAKE` | In | Valid GPIO/interrupt use |
| 8/9 | PE6/PE7 | PCA9508 SDA/SCL | Bidirectional | GPIO use only; not hardware TWI |
| 10 | PB0 / SS | `MCU_MCP2515_CS` | Out | Valid SPI chip select as GPIO/SS |
| 11/12/13 | PB1 SCK / PB2 MOSI / PB3 MISO | MCP2515 SPI | Out/Out/In | Valid hardware SPI pins |
| 14 | PB4 / OC0 | `MCP2515_MCU_INT` | In | Valid GPIO input; polling/interrupt capability must be defined |
| 16 | PB6 | `MCU_TPL5010_DONE` | Out | Valid GPIO |
| 25/26 | PD0 SCL / PD1 SDA | `MCU_I2C_SCL/SDA` | Bidirectional | Valid hardware TWI pair |
| 27/28 | PD2 RXD1 / PD3 TXD1 | Unused | In/Out | Available valid USART1 pair |
| 29/30/31 | PD4/PD5/PD6 | `RS485_RX/TX/DIR` | In/Out/Out | GPIO/software serial unless remapped; PD2/PD3 are native USART1 |
| 39 | PC4 | `PAC1934_MCU_INT` | In | Valid GPIO |
| 46 | PA5 | `MCU_I2C_IRQ2` | In | Valid GPIO |
| 59 | PF1 / ADC1 | `TEMP` | Analog in | Valid ADC input |
| 62 | AREF | C59 to PGND | Analog reference | Correct topology in schematic; BOM value mismatches |

The ATmega128A datasheet identifies USART0 on PE0/PE1 and USART1 on PD2/PD3. PE3/PE4 are timer/comparator/interrupt functions, so the console labeling cannot be realized by a hardware USART on those pins.

## Supply, reset, clock, and debug

- VCC pins 21/52 and AVCC pin 64 are powered from `+5`; AVCC is fed through ferrite L4 with C64/C65 local filtering.
- GND pins 22/53/63 connect to PGND. AREF has C59 to PGND.
- RESET pin 20 has pull-up R32, C66/C67, pushbutton SW1, and TPL5010 reset input path.
- X1 is drawn as 16 MHz with 22 pF loads; X2 is 32.768 kHz with 12 pF loads. Crystal load must be calculated using MPN CL and stray capacitance.
- JTAG pins PF4-PF7 are routed through R77-R80 to two separate 4-pin headers.

## Issues

- `MCU-001`: console is not on a hardware USART.
- `MCU-002`: reset and JTAG component values in the BOM do not match the schematic.
- `BOM-002`: X1 frequency/refdes differs between schematic and BOM.
- `BOM-001`: C59 is 100 nF in the schematic but 12 pF in the BOM; R33-R36 are 4.7k pull-ups in the schematic but 22 ohms in the BOM.

## Recommendations

Move the console to unused PD2/PD3 USART1 or redesign the assignments so one valid USART pair serves each required serial port. Then produce a firmware-facing pin table with reset state, pull configuration, direction, voltage, peripheral, connector pin, and safe power-up behavior.
