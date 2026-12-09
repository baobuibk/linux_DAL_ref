# DAL_PDU hardware review

## Outcome

**Not ready for fabrication or assembly.** The review found three remaining release-blocking design or production-data problems. A recheck of the current PDU PDF also closes the former `PWR-001` schematic finding:

1. `MCU-001`: `MCU_CONSOLE_TX/RX` use ATmega128A pins PE3/PE4, which are `OC3A/AIN1` and `OC3B/INT4`, not a hardware USART pair.
2. `IF-001`: the SN65C3232 RS-232 channels are used backwards: MCU TX enters receiver `R1IN`, while MCU RX is connected to driver `T1IN`.
3. `BOM-001`: the XLSX BOM is not synchronized with the PDF. Examples include 22-ohm parts against 4.7-kohm I2C pull-ups, 10-milliohm shunts against kilohm schematic parts, and a 12 MHz crystal MPN against the 16 MHz schematic.

`PWR-001` correction: in `DAL_PDU.pdf` revision 1.1.0 dated 15-Sep-2026, R1 and R2 are both sourced from input `+12`. The 499k/16.9k/47.5k chains calculate to about 10.50 V UVLO and 14.23 V OVLO nominal. The earlier self-referenced-output finding was a review error, not a current schematic defect.

The review also found a 50-pin connector symbol versus a 52-contact BOM part, weak RS-485 failsafe bias, fixed bus termination with no endpoint option, missing connector BOM entries, and no included ERC/DRC/current-budget evidence.

## Review status

| Area | Result | Release disposition |
|---|---|---|
| Power startup | Conditional pass | Input-referenced enable/divider is valid; verify worst-case thresholds, current/inrush sizing, and MCU shutdown on hardware |
| MCU pin functions | Fail | Move console to a valid USART or explicitly implement/test software UART |
| RS-232 path | Fail | Rewire driver and receiver directions |
| BOM fidelity | Fail | Regenerate BOM from the released native project and compare by designator |
| CAN / RS-485 | Conditional | Resolve termination, bias, protection, and baud-rate assumptions |
| Connectors | Fail | Reconcile 50-pin symbols with the 52-contact MPN and specify mates |
| Layout | Open | Supply clean ERC/DRC, current/thermal, and placement evidence |

## Evidence boundary

The schematic PDF contains 15 design sheets. The native Altium project lists the same 15 active sheets. `MAX232.SchDoc` and `TEST POITN.SchDoc` exist in the design folder but are not project members and are not represented in the PDF; they are treated as orphan/legacy files. This review did not modify the design.

Use the [issue register](issue_register.md) for closure and the [page index](page_index.md) for sheet-by-sheet evidence.
