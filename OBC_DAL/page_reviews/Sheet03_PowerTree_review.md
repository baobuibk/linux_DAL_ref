# Sheet 03 — PowerTree — Review

| Item | Value |
|---|---|
| Sheet number | 3 of 34 |
| Sheet title / SchDoc | `PowerTree.SchDoc` |
| Document No. | 3 |
| Revision | 1.0.4 |
| Source | `02_Sche_PDF/DAL_OBC_V104.pdf`, page 3 |

## 1. Sheet content

Informational block-flow drawing of the power distribution. Drawn with plain boxes and arrows — **no schematic symbols, no nets, no components**. Nothing on this sheet is electrically connected to anything; it is documentation only.

Flow as drawn (arrows point left, i.e. from source toward load):

```
+12V_CONN_IN → [efuse] → +12V_PC104 → [ PC104 ] → +5V_PC104 → [efuse] → +5V_MASTER
+5V_MASTER → [efuse] → +5V_SAMA7_eFuse → [SHUNT] → +5V_SAMA7 → [5V to 3.3V] → +3.3V_SAMA7 → SAMA7
+5V_MASTER → [efuse] → +5V_AI_eFuse    → [SHUNT] → +5V_AI    → AI BOARD
+5V_MASTER → [efuse] → +5V_FPGA_eFuse  → [SHUNT] → +5V_FPGA  → [LTC3569] → +1V_FPGA / +1.8V_FPGA / +3.3V_FPGA_IO
                       [SHUNT] → +3.3V → "Ngoại vi khác" (other peripherals)
```

## 2. Components on this sheet

None. No BOM line items originate here.

## 3. IC pin-function check vs datasheet

Not applicable — no IC symbols. The only IC named on the drawing is `LTC3569`, shown as a labelled box; its actual implementation is on sheet 27/28.

## 4. SAMA7G54 (MCU) pins involved

None. `SAMA7` appears only as a destination label.

## 5. Connectors on this sheet

None as symbols. `PC104` appears as a labelled box representing the H1/H2 backplane interface (implemented on sheet 8).

## 6. Findings / observations

### PT-01 — The drawing is accurate on the key point that the board has no 12 V→5 V converter

The arrow flow correctly shows `+12V_CONN_IN` being eFused to `+12V_PC104` and terminating at the PC104 box, with `+5V_PC104` arriving **from** the PC104 box as a separate input that feeds `+5V_MASTER`. This matches the implementation verified on sheets 5 and 7 and is the basis of `power_supply_review.md` §2. Nothing on this sheet contradicts the as-built schematic.

### PT-02 — The tree omits several real loads and branches

Compared with the as-built design, this drawing does not show:
- the second 3.3 V LDO branch by name (`+3.3V_SENSE` → shunt → `+3.3V`); it appears only as the generic "Ngoại vi khác" leg,
- `U44` / the `+1.8V` MIPI-switch rail derived from `+3.3V` (sheet 5),
- the USB and MIPI port power switches (`U10`, `U20`, `U40`) that load `+5V_SAMA7`,
- the MCP16502 PMIC and its five output rails, which sit under the single "5V to 3.3V" box.

This is a completeness gap in the documentation, not an electrical defect. It matters because the omitted legs are exactly the ones that share the `+5V_MASTER` / `+5V_SAMA7` current budget — see `power_supply_review.md` item **PWR-04** (no per-rail load budget).

### PT-03 — Mixed-language label

The peripheral branch is labelled "Ngoại vi khác" (Vietnamese for "other peripherals") while the rest of the drawing is in English. Cosmetic; worth normalising if the schematic is delivered to an external party.

*Deeper analysis of the power tree, sequencing and rail capability lives in `power_supply_review.md`; it is not repeated here.*
