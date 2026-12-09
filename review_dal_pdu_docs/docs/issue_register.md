# Issue register

Status values are `Open`, `Corrected`, `Verified`, or `Waived`. `PWR-001` is verified at schematic level; the remaining findings are open.

| ID | Severity | Finding | Location | Required closure |
|---|---|---|---|---|
| PWR-001 | Verified | Current PDF shows U1/U2 dividers sourced from input `+12`; nominal thresholds are about 10.50 V UVLO and 14.23 V OVLO | eFuse sheet, U1/U2 | No schematic change required; bench-verify thresholds, cold start, and MCU shutoff |
| MCU-001 | Blocker | Console nets use PE3/PE4, not an ATmega128A USART pair | Sheet 5, U6 pins 5/6 | Route to PE0/PE1 or PD2/PD3, or qualify a software UART |
| IF-001 | Blocker | RS-232 receiver/driver directions are reversed | Sheet 10, U12 | MCU TX -> DIN/T1IN -> DOUT/T1OUT; connector RX -> RIN -> ROUT -> MCU RX |
| BOM-001 | Blocker | BOM reference/value population is broadly inconsistent with schematic | Whole BOM | Regenerate and automated-diff BOM against released schematic/variant |
| BOM-002 | Blocker | Schematic requests 16 MHz X1; BOM MPN `FC5BQCCMC12.0-T1` is a 12 MHz part and uses `XC1` | Sheet 5/BOM | Select correct frequency/load/footprint and synchronize refdes |
| BOM-003 | Blocker | BOM can install near-shorts where schematic needs pull-ups/shunts | R33-R36, R50-R51, R61-R66, R70-R73 | Stop assembly; reconcile every resistor refdes/value |
| CON-001 | Major | H1/H2 symbols expose pins 1-50 while BOM MPN ESQ-126-14-G-D has 52 contacts | Sheet 14/BOM | Use matching 2x25 part or define pins 51/52 and verify footprint/orientation |
| CON-002 | Major | P2, P3, P5, P6, P8, P9 and JTAG headers have no clear BOM line/mate | Sheet 14/BOM | Add fitted/DNP status, MPN, mate, keying, pin-1 and cable drawing |
| IF-002 | Major | 10k/120/10k RS-485 bias produces only about 30 mV differential | Sheet 7, R47-R49 | Calculate bias to exceed receiver threshold/noise margin or use true failsafe device |
| IF-003 | Major | CAN and RS-485 120-ohm terminations are permanently fitted | Sheets 6/7 | Make endpoint population configurable and document topology |
| IF-004 | Major | External serial/CAN connector paths have no explicit ESD/surge protection | Sheets 6/7/10/14 | Define environment and add qualified protection if signals leave enclosure |
| PWR-002 | Major | Rail current, inrush, thermal, and short-circuit coordination are undocumented | Sheets 2-4/8/14 | Add worst-case budget and bench fault tests |
| PWR-003 | Major | SMBJ16A clamp coordination with 12 V source and downstream ratings is not demonstrated | Sheets 2/14 | Verify source impedance, pulse, clamp voltage, and eFuse/rail abs-max margins |
| MCU-002 | Major | Reset/JTAG/BOM values do not agree with schematic | Sheets 5/11/14 | Reconcile R32, C67, R61-R65, R77-R80 and verify reset timing |
| I2C-001 | Major | Schematic pull-ups are plausible, but BOM gives hazardous wrong values on several nets | Sheets 5/12/BOM | Populate correct 4.7k pull-ups and calculate bus rise time/capacitance |
| PWR-004 | Minor | LMR33630 PG outputs do not produce a used rail-good signal | Sheet 3 | Route PG to supervisor/MCU or intentionally mark unused |
| MON-001 | Minor | PAC1934 sense input filtering/Kelvin routing and shunt derating are unverified | Sheet 8/PCB | Inspect layout and validate accuracy/thermal error |
| DOC-001 | Major | Mixed `1.0.0` and `*` title-block revisions | Multiple sheets | Issue one controlled revision |
| DOC-002 | Minor | Orphan native sheets exist outside the active project | Design folder | Remove, archive, or label legacy files |
| PCB-001 | Major | No clean ERC/DRC/unrouted report supplied | Release package | Run and archive sign-off reports |

## Recommendations

Close blockers before ordering parts or assembling boards. For every corrected item, attach a native-netlist check, BOM diff, relevant datasheet section, and—where applicable—scope or power-cycling evidence.
