# Sheet 01 — CoverPage — Review

| Item | Value |
|---|---|
| Sheet number | 1 of 34 |
| Sheet title / SchDoc | `CoverPage.SchDoc` |
| Document No. | 1 |
| Revision | 1.0.4 (dated 07/07/2026) |
| Source | `02_Sche_PDF/DAL_OBC_V104.pdf`, page 1 |
| Title block | Project: BEE-DAL · Sub-system: OBC · Design: Cam Doan · Checked: Bao Bui · Approved: Vu Pham · Size A3 |

## 1. Sheet content

Title page only. Carries the board name **"IFB - Interface Board"** and **"Schematic Version: 1.0.4"**. No schematic symbols, no nets.

## 2. Components on this sheet

None. No entries in the BOM originate from this sheet.

## 3. IC pin-function check vs datasheet

Not applicable — no ICs on this sheet.

## 4. SAMA7G54 (MCU) pins involved

None.

## 5. Connectors on this sheet

None.

## 6. Findings / observations

- **Naming inconsistency (documentation only, low severity).** The cover page names the board **"IFB - Interface Board"**, while every title block on all 34 sheets records the sub-system as **"OBC"**. Downstream documents in this folder (`hardware_architecture.md` etc.) use "OBC / IFB Interface Board" to cover both. Recommend settling on one name across the schematic, BOM, PCB silkscreen, and ICDs.
- Revision on this page (1.0.4) is consistent with the title blocks on all other sheets.
