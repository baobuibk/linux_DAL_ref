# Sheet 02 — Index — Review

| Item | Value |
|---|---|
| Sheet number | 2 of 34 |
| Sheet title / SchDoc | `Index.SchDoc` |
| Document No. | 2 |
| Revision | 1.0.4 |
| Source | `02_Sche_PDF/DAL_OBC_V104.pdf`, page 2 |

## 1. Sheet content

Two-column PAGE / COMPONENT-FUNCTION index table with rows numbered 01–36, plus two notes:
- `NOTE: /DNP: Do Not Place`
- Revision history stub: `- V1.0.0` and `- V1.1.0: Add FPGA - Change to SAMA7G54`

No schematic symbols, no nets.

## 2. Components on this sheet

None.

## 3. IC pin-function check vs datasheet

Not applicable.

## 4. SAMA7G54 (MCU) pins involved

None.

## 5. Connectors on this sheet

None.

## 6. Findings / observations

### IDX-01 — The index does not match the actual sheet set (stale)

This confirms and adds detail to `hardware_architecture_review.md` finding **DOC-01**. Comparing the index text against each sheet's own title block:

| Index row | Index text | Actual sheet at that number | Match |
|---:|---|---|---|
| 01–05 | CoverPage / Index / PowerTree / BlockDiagram / Power | same | OK |
| 06 | POWER_MEASUREMENT | `POWER_MANAGER.SchDoc` | Name differs |
| 07 | CONNECTOR EXP | `CONNECTOR_IN.SchDoc` | Name differs |
| 08 | CONNECTOR INTERFACE | `CONNECTOR_BUS.SchDoc` | Name differs |
| 09–12 | [SAMA7G54 1/4…4/4] PMIC / High Speed MPU / IO MPU / Mem Unit MPU | `SAMA7G54_PMIC` / `_MPU` / `_PIO` / `_DDR3L` | Equivalent |
| 13 | SD Card & Flash | `SDCARD_MRAM.SchDoc` | Equivalent |
| 14 | eMMC | `eMMC.SchDoc` | OK |
| 15 | COMM | `USB_CAMERA_2.SchDoc` | Wrong |
| 16 | USB Switch | `USB_CAMERA.SchDoc` | Partially |
| 17–20 | Debug Console / Temperature Sensor / RTC / WatchDog | `DEBUG_CONSOLE` / `TEMP` / `RTC` / `WATCHDOG` | OK |
| 21 | LVDS Phys | `CAN_PHY.SchDoc` | **No such sheet exists** |
| 22 | CAN Bus Phys | `RS485.SchDoc` | Off by one (CAN is actually sheet 21) |
| 23 | IMU | `RS422.SchDoc` | **No such sheet exists** |
| 24 | [Exclude] RS485 Phys | `RS232.SchDoc` | RS485 is actually present as sheet 22, not excluded |
| 25 | RS422 Phys | `BUTTON_LED.SchDoc` | Off by two |
| 26 | Leds Debug | `MOUNTING_HOLE.SchDoc` | Off by one |
| 27 | Mounting Hole | `FPGA_POWER.SchDoc` | Off by one |
| 28–31 | [FPGA 1/4…4/4] | `FPGA_POWER_2` / `FPGA_BANK` / `FPGA_FLASH_EEPROM` / `FPGA_CONN_OUT` | Off by one |
| 32 | ChangeNote | `ChangeNote.SchDoc` | OK |
| 33, 34 | *(blank)* | `MIPI_CSI.SchDoc`, `NTC.SchDoc` | **Missing from index** |
| 35, 36 | *(blank rows)* | no such sheets | Rows should be removed |

Summary of the defects:
1. Index contains entries for sheets that **do not exist** in this release (`LVDS Phys`, `IMU`).
2. `RS485 Phys` is tagged `[Exclude]` although RS485 **is** present as actual sheet 22.
3. There is **no index entry at all** for RS232 (actual sheet 24), MIPI_CSI (33), or NTC (34).
4. From index row 22 onward the numbering drifts relative to the real sheets, ending one to two sheets out.

**Risk:** reviewers and test/nonconformance records citing "sheet N" from the index will point at the wrong circuit.

**Required action:** regenerate the index from the current hierarchy; delete the empty rows 35/36; add MIPI_CSI and NTC.

### IDX-02 — Revision history is thinner than the actual revision

The note block lists only `V1.0.0` and `V1.1.0: Add FPGA - Change to SAMA7G54`, but every title block on the released PDF says **Revision 1.0.4**. The change history for 1.0.2 → 1.0.4 is not recorded here, and sheet 32 (`ChangeNote.SchDoc`) is effectively blank. Recommend keeping one authoritative change log.
