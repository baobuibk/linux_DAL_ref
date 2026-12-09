# Sheet 04 — BlockDiagram — Review

| Item | Value |
|---|---|
| Sheet number | 4 of 34 |
| Sheet title / SchDoc | `BlockDiagram.SchDoc` |
| Document No. | 4 |
| Revision | 1.0.4 |
| Source | `02_Sche_PDF/DAL_OBC_V104.pdf`, page 4 |

## 1. Sheet content

Informational system block diagram ("OBC BOARD"). Plain boxes and arrows — **no schematic symbols, no nets, no components**. Documentation only.

Blocks shown, grouped as drawn:
- **Inputs:** `12V`, `RS422` into a `CONN IN` box; `UART DEBUG`; `CONN USB (DEBUG)`.
- **Centre:** `SAMA7G54` with FLEXCOM peripheral labels — UART1 CONSOLE (FLEX3), UART RS422 (FLEX10), UART1 (FLEX0), I2C (FLEX9), I2C (FLEX1), CAN1/CAN2, SPI (FLEX6), SPI (FLEX5), SPI (FLEX11), USART (FLEX7), USB A/B/C, MIPI, DDR3, SDMMC0/1, QSPI, JTAG.
- **Memory/storage:** DDR3L, eMMC, SDCARD, MRAM, JTAG.
- **Supervisory/sensors:** Temp sensor, WATCHDOG, NTC + NTC CONNECTOR, BME688, RTC, PMIC ×2, "I2C for MIPI CAM".
- **Transceivers:** RS422, RS485, 2× SN65HVD230DR (CAN), MAX3232 (RS232).
- **FPGA side:** FPGA (QSPI/JTAG), Config EEPROM, Flash, two SPI-switch symbols, `SN74AXCH8T245PWR` → `CONN to TRANSDUCER ARRAY 8x74HC595 shift register`, `JTAG (FPGA)`.
- **Cameras:** `SW USB 1:4` → `4x CONN CAMERA USB (6 pin)`; `MIPI CAM BLOCK` → 2× `MIPI CAM CONN`.
- **Right edge:** `PC104` block collecting RS485, I2C, 2× I2C IRQ, CAN1, SPI, 2× SPI CS, 2× SPI IRQ, 2× UART, 2× RS232.
- Footnote hyperlink text referencing an external Altium source repository for "Vitex's PCBs and adapter board (3iV0-CB-A, 3iV0-CB-B, 3iV0-CB-C and 3iA80-CB)".

## 2. Components on this sheet

None. No BOM line items originate here.

## 3. IC pin-function check vs datasheet

Not applicable — no IC symbols, only labelled boxes.

## 4. SAMA7G54 (MCU) pins involved

None as symbols. The SAMA7G54 box carries peripheral-instance labels only (FLEXCOM numbers, USB/MIPI/DDR/SDMMC names); no ball numbers or net names appear. The verified ball-level mapping is in `GPIO_Mapping.xlsx`.

## 5. Connectors on this sheet

None as symbols. Connectors appear only as descriptive boxes: `CONN IN`, `CONN USB (DEBUG)`, `PC104`, `NTC CONNECTOR`, `4x CONN CAMERA USB (6 pin)`, `2x MIPI CAM CONN`, `CONN to TRANSDUCER ARRAY`, `JTAG (FPGA)`.

## 6. Findings / observations

### BD-01 — Block diagram is consistent with the implemented design

Spot-checked against the as-built sheets and `hardware_architecture.md`: the peripheral inventory, the FLEXCOM assignments, the two-CAN-transceiver arrangement, the 1:4 USB camera switch, the 2× MIPI camera path, the FPGA config-SPI switch arrangement, and the PC104 signal list all match what is actually drawn on sheets 7–34. No contradiction found.

### BD-02 — The single "CAN1" line to PC104 understates the U21/U22 topology

The diagram draws both `SN65HVD230DR` transceivers but shows only one `CAN1` line reaching the PC104 block. That is *literally* correct — there is only one physical CAN pair on H1 (pins 1/3) — but it hides the fact that **both** transceivers are wired to that same pair. See `hardware_architecture_review.md` **HW-02** and sheet 21's review. A reader of this block diagram alone would reasonably assume two independent CAN buses.

### BD-03 — External repository hyperlink in a released drawing

The footnote embeds a link to an engineering file-share path for other boards' Altium sources. Harmless technically, but it is an internal path in a document that may be issued externally; consider removing before external release.

### BD-04 — "MRAM" is shown without a DNP marker

The storage group shows `MRAM` alongside DDR3L/eMMC/SDCARD as if populated. `U29` (AS3004204) is in the BOM's DNP List. Recommend marking optional/DNP blocks on the diagram so the block diagram is not read as the fitted configuration.
