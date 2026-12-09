# OBC (BEE-DAL) Hardware Architecture Review

| Item | Value |
|---|---|
| Review date | 2026-09-07 |
| Reviewed schematic | `02_Sche_PDF/DAL_OBC_V104.pdf`, revision 1.0.4, 34 sheets |
| Reviewed BOM | `03_BOM/DAL_OBC_V10_final.xlsx`, worksheet `DAL_OBC_V10` |
| Reviewed document | `hardware_architecture.md` |
| Review disposition | Open - architecture corrected; hardware/BOM actions remain |

## 1. Review outcome

The architecture document has been rewritten and is now consistent with the schematic and BOM for the requested power tree, block diagram, main components, connector inventory, and connector pinouts.

The source package should not be considered fully closed for interface or procurement release. Two system-level electrical items require owner confirmation: the board cannot derive its operating 5 V rail from the J7 12 V input, and the two fitted CAN transceivers are connected in parallel to one physical CAN pair. The BOM also has quantity, value-description, color, and assembly-status inconsistencies that should be corrected before ordering or assembly.

## 2. Scope and method

The review used the following precedence:

1. Schematic wires, ports, net labels, and pin numbers define electrical connectivity.
2. The BOM defines fitted part numbers and quantity intent.
3. Rows below the BOM's `DNP List` heading were interpreted as DNP, even when the row name itself does not begin with `DNP/`.
4. Component capacity or organization was checked against the manufacturer part number where the local files were ambiguous. In particular, ISSI identifies U4 as 512M x16, 8-Gbit DDR3/DDR3L: [IS43/46TR16512B(L) datasheet](https://www.issi.com/WW/pdf/43-46TR16512B-81024BL.pdf).

The review included visual inspection of all 34 schematic sheets, extraction of the BOM worksheet XML, a BOM quantity-to-reference count check, and connector-by-connector reconciliation.

Not reviewed because the files were not provided: native Altium sources, PCB layout, stack-up, placement, routing, SI/PI simulation, thermal analysis, mechanical drawings, harness drawings, software pin configuration, and an assembly drawing. Connector orientation is therefore reported by schematic pin number, not by a physical mating-view drawing.

## 3. Open findings

### HW-01 - Operating power requires a separate 5 V PC104 input

| Field | Detail |
|---|---|
| Severity | High |
| Status | Open |
| Evidence | Sheets 3, 5, 7, and 8 |
| Observation | J7 `+12V_CONN_IN` passes through U25 to `+12V_PC104` on H2 pins 23/24. The board has no 12 V-to-5 V regulator. `+5V_MASTER` is created only when H2 `+5V_PC104` pins 25/26 feed U33. |
| Risk | A harness or test setup that supplies only J7 12 V will not energize the SAMA7, FPGA, camera, or AI branches. The previous architecture incorrectly implied an on-board 12 V-to-5 V conversion stage. |
| Required action | Confirm that the backplane always supplies regulated 5 V on H2 pins 25/26. Update the electrical ICD, bring-up procedure, and test fixture. If stand-alone J7-only operation is required, the hardware needs a 12 V-to-5 V conversion path. |

### HW-02 - Two active CAN transceivers share one bus pair

| Field | Detail |
|---|---|
| Severity | High |
| Status | Open |
| Evidence | Sheet 21 (`CAN_PHY.SchDoc`) and H1 pins 1/3 on sheet 8 |
| Observation | U21 (CAN1) and U22 (CAN2), both SN65HVD230DR, have CANH and CANL connected to the same `PC104_CAN_H/L` nets. Each RS pin has a 10 kOhm pull-down, so the schematic does not provide independent transceiver-disable control. |
| Risk | Simultaneous or conflicting transmissions can create bus contention. The two receivers and drivers also add parallel bus loading. Software ownership alone does not electrically isolate an unpowered, reset, or faulty controller. |
| Required action | Confirm that the topology is intentional and document a safe operating mode. Preferred hardware closure is one transceiver per bus, separate physical pairs, or transceivers with independently controlled standby/enable. Validate termination and total bus loading. |

### HW-03 - J7 contacts 6/7 have an unresolved dual-use definition

| Field | Detail |
|---|---|
| Severity | Medium |
| Status | Open |
| Evidence | Sheet 7 connector table and sheets 17/23 |
| Observation | J7 pins 6/7 are described as `RS-422 TX+ / USB D+` and `RS-422 TX- / USB D-`, while the electrical nets are the RS422 transmit pair. J7 pin 5 is `USB_EN`/`CONN_IN_SEL`, but the external mode and harness behavior are not defined in the source package. |
| Risk | A USB host/device could be connected to an enabled RS422 driver, or an RS422 receiver could be connected under the wrong console-select state. |
| Required action | Add an interface truth table covering pin 5 state, U19 selection, U23 state, allowed cable type, power-up default, and hot-plug restrictions. Rename the connector description if USB data is not electrically supported on this revision. |

### HW-04 - eFuse calculations do not consistently match fitted resistor networks

| Field | Detail |
|---|---|
| Severity | Medium |
| Status | Open |
| Evidence | Sheets 5, 7, and 27; BOM resistor rows |
| Observation | The 5 V eFuse notes use `1.2*(133+470)/133 = 5.44 V`. U34/U30 use 133 kOhm parts R444/R312, but the U33/U24 networks include 137 kOhm R437/R303 and 36 kOhm R436/R301. The 12 V network uses a different 47 kOhm/10 kOhm/470 kOhm set and is annotated 13.2 V. The displayed formulas do not transparently account for every resistor in the three-resistor EN/UVLO/OVLO strings. |
| Risk | Actual UVLO/OVLO thresholds may differ from the design notes, and a future BOM substitution based on the note may be wrong. |
| Required action | Recalculate UVLO and OVLO from the TPS259470A equations for U24, U25, U30, U33, and U34 using the fitted values. Put the calculated thresholds in a controlled table and update stale sheet annotations. Bench-check trip points on representative hardware. |

### BOM-01 - BOM quantities do not match listed designators

| Field | Detail |
|---|---|
| Severity | Medium |
| Status | Open |
| Evidence | BOM rows 2 and 6 |
| Observation | Row 2 specifies quantity 16 but lists 14 LED designators. Row 6 specifies quantity 16 but lists 15 resistor designators. All other numeric quantity rows matched the count of comma-separated designators in this check. |
| Risk | Procurement quantities, placement exports, or costing can be wrong, and missing designators can conceal a schematic/BOM synchronization problem. |
| Required action | Regenerate the BOM from the released design database, identify the two missing references or correct the quantities, and rerun a reference uniqueness/count check. |

### BOM-02 - LED color/value data is internally inconsistent

| Field | Detail |
|---|---|
| Severity | Medium |
| Status | Open |
| Evidence | BOM row 2 and schematic LED labels on sheets 5, 25, 27, and 29 |
| Observation | BOM row 2 is named `_LED_RED` and assigns one MPN to a mixed list of schematic designators labeled red, green, and blue. It also has the 16-versus-14 quantity mismatch described above. |
| Risk | Boards may be assembled with the wrong indication color, or schematic color labels may no longer describe the fitted part. |
| Required action | Split LEDs by actual color/MPN or explicitly state that schematic colors are logical only. Confirm every LED reference and quantity. |

### BOM-03 - FB1/FB2 impedance is contradictory

| Field | Detail |
|---|---|
| Severity | Medium |
| Status | Open |
| Evidence | BOM row 47 and sheet 28 |
| Observation | The BOM name and schematic call FB1/FB2 `600 Ohms @ 100 MHz`, while the BOM description says `120 OHM 0603` for MPN `BLM18PG121SN1D`. |
| Risk | The FPGA analog rail filtering and impedance assumptions may be based on a different bead than the ordered part. |
| Required action | Select the intended impedance/current/DC-resistance part, update both schematic value and BOM description, and confirm the VCCADC filter design. |

### BOM-04 - Debug-header population status is ambiguous

| Field | Detail |
|---|---|
| Severity | Medium |
| Status | Open |
| Evidence | BOM rows 99 and 118-120 |
| Observation | J2, J13, J9, J11, and J20 appear below the `DNP List` heading, but their names are plain `Header 8x1`/`Header 4x1` rather than `DNP/...`. J13 is also described as a pad footprint rather than a conventional fitted header. |
| Risk | Assembly and test teams may disagree on whether programming/debug access is physically populated. |
| Required action | Add an explicit population-status column or `DNP/` prefix to every DNP row. State whether J13 is exposed pads, a connector, or a pogo-fixture interface. |

### BOM-05 - J7 footprint identifier does not match its part number

| Field | Detail |
|---|---|
| Severity | Medium |
| Status | Open |
| Evidence | BOM row 54 |
| Observation | J7 name and MPN are `5090500991`, but the BOM footprint field is `MOLEX_5040500991`. |
| Risk | This may be only a library naming error, but it can also indicate a wrong land pattern or connector family. |
| Required action | Compare the PCB footprint dimensions and pin numbering with the Molex 5090500991 drawing, then rename or replace the footprint as appropriate. |

### BOM-06 - BME688 manufacturer field is invalid

| Field | Detail |
|---|---|
| Severity | Low |
| Status | Open |
| Evidence | BOM row 55 |
| Observation | U9 has manufacturer value `0` even though the part is BME688. |
| Risk | Supplier normalization, approved-vendor-list checks, or procurement export may fail. |
| Required action | Set the manufacturer to Bosch Sensortec and apply consistent manufacturer naming across the BOM. |

### DOC-01 - Schematic index is stale

| Field | Detail |
|---|---|
| Severity | Low |
| Status | Open in source schematic |
| Evidence | Sheet 2 compared with sheets 21-26 and 32-34 |
| Observation | The index calls sheet 21 `LVDS Phys`, sheet 22 `CAN Bus Phys`, sheet 23 `IMU`, sheet 24 `[Exclude] RS485 Phys`, sheet 25 `RS422 Phys`, and sheet 26 `Leds Debug`. The actual exported sheets are 21 CAN, 22 RS485, 23 RS422, 24 RS232, 25 button/LED, and later sheets also differ or are blank in the index. Sheet 32 is a mostly blank change-note page. |
| Risk | Reviewers can miss circuits or cite the wrong sheet in test and nonconformance records. |
| Required action | Regenerate the index from the current hierarchy and remove unused blank/change-note sheets from the released PDF if they are not required. |

### DOC-02 - Power measurement title implies nonexistent 12 V monitoring

| Field | Detail |
|---|---|
| Severity | Low |
| Status | Open in source schematic |
| Evidence | Sheet 6 |
| Observation | The block title says `POWER MEASUREMENT 12V AND 5V FPGA`, but U6 channels measure `+5V_SAMA7`, `+5V_FPGA`, `+3.3V`, and `+5V_AI`. No 12 V shunt is shown. |
| Risk | Firmware or system documentation may claim a 12 V telemetry channel that the hardware does not provide. |
| Required action | Rename the block/sheet or add the intended 12 V measurement circuit and corresponding BOM items. |

## 4. Architecture-document corrections completed

The following errors or ambiguities in the previous `hardware_architecture.md` were corrected in the rewritten document.

| Area | Previous statement | Verified result | Evidence |
|---|---|---|---|
| Primary power | 12 V was shown feeding a 5 V buck/master rail | 12 V is only eFuse-protected to H2; `+5V_PC104` separately feeds U33 and `+5V_MASTER` | Sheets 3, 5, 7, 8 |
| Memory size | U4 was called 512 Mb | U4 is 512M x16 = 8 Gbit DDR3L | BOM U4; ISSI datasheet |
| Configuration memory | U18/U17 were described as SAMA7 boot/config devices and as duplicated for FPGA | The BOM has one U18 and one U17; both are FPGA configuration devices shared with SAMA7 programming access through U13/U14 | Sheet 30; BOM rows 57/82/89 |
| USB/MIPI partition | U36 was grouped with the USB switch | U32 is the USB 1:4 switch; U36 is the MIPI buffer and U37 the MIPI camera switch | Sheets 16 and 33 |
| Camera power | All three MIC2026 devices were attributed to USB cameras | U10/U20 power four USB ports; U40 powers the two MIPI ports | Sheets 16 and 33 |
| H2 ground | Only pins 29-32 and 47-50 were listed as ground | Every H2 pin 29-50 is ground | Sheet 8 |
| J4/J10 | Pin 4 was described as a 3.3 V pull-up or J10 as spare GPIO | Pin 4 is ground on both; J10 is FPGA UART | Sheets 17 and 29 |
| J8/J12 | Pins were summarized as D0-D7, clocks, and an uncertain pin 11 | Exact order is D7-D4, RCLK, SRCLK, D3-D0; pin 11 is ground | Sheet 31 |
| FPGA GPIO headers | J9/J11/J20 mapping was unresolved and J10 grouped with them | J11 = IO0-3, J20 = IO4-7, J9 = IO8-11; J10 is UART | Sheet 29 |
| CAN | CAN2 exit was described as unconfirmed | Both U21 and U22 are tied to H1's single CAN pair | Sheets 8 and 21 |
| FPGA rails | `+1.8V_FPGA` was described as powering BRAM | `+1V_FPGA` powers VCCINT/VCCBRAM; `+1.8V_FPGA` powers VCCAUX/VCCBATT/VCCADC | Sheets 27 and 28 |
| Shunts | Values were stated as 10-20 mOhm | All eight BOM shunts are 10 mOhm (`R010`) | BOM row 66; sheets 6 and 9 |
| Encoding | Existing Markdown displayed mojibake in several symbols | File rewritten using clean UTF-8-compatible ASCII text and standard units | Updated document |

## 5. Connector reconciliation result

All connector references present in the BOM were found in the schematic. The updated architecture records all numbered contacts for J1-J18 and H1/H2, including fitted and DNP-section headers.

Key interface corrections are:

- H2 ground is pins 29 through 50 inclusive.
- H2 `+5V_PC104` on pins 25/26 is the board power input.
- H2 `+5V_AI` on pins 19/20 is a switched output.
- J4 and J10 pin 4 are ground.
- J8/J12 pin 11 is ground.
- J9/J11/J20 have resolved GPIO ranges, and J10 is not a GPIO header.
- The H1 interrupt nets are spelled `IRQ` in the updated document, correcting the previous `IQR` transcription.

No physical connector-keying or mating-view verification is possible without the PCB and mechanical/harness drawings. The pin tables must therefore be consumed as schematic pin numbering.

## 6. Recommended closure checklist

- [ ] Confirm the backplane supplies `+5V_PC104` and update the system power ICD.
- [ ] Resolve or formally accept the parallel U21/U22 CAN topology.
- [ ] Define the J7 RS422/USB dual-use mode and power-up behavior.
- [ ] Recalculate every TPS259470A UVLO/OVLO threshold from fitted values.
- [ ] Correct BOM rows 2 and 6 quantity/reference mismatches.
- [ ] Resolve LED color/MPN data and FB1/FB2 impedance.
- [ ] Verify the J7 footprint against Molex 5090500991.
- [ ] Make DNP status explicit for J2, J9, J11, J13, and J20.
- [ ] Correct the schematic index and the sheet 6 measurement title.
- [ ] Run ERC on the native schematic and compare a fresh BOM export with this workbook.
- [ ] Verify connector orientation and pin-1 markings from the PCB/assembly and harness drawings.
- [ ] Bench-test rail sequencing, eFuse thresholds, current telemetry, and CAN behavior.

## 7. Review disposition

`hardware_architecture.md` is suitable as a reviewed description of the supplied PDF/BOM package, subject to the explicit open items it references. Hardware/BOM release closure remains open until HW-01, HW-02, BOM-01, BOM-02, BOM-03, BOM-04, and BOM-05 have documented owner dispositions and the affected source files are reissued.
