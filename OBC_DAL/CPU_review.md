# OBC (BEE-DAL) — SAMA7G54 (MCU/MPU) Review

| Item | Value |
|---|---|
| Review date | 2026-09-07 |
| Reviewed schematic | `02_Sche_PDF/DAL_OBC_V104.pdf`, rev 1.0.4 — sheets 9 (`SAMA7G54_PMIC`), 10 (`SAMA7G54_MPU`), 11 (`SAMA7G54_PIO`), 12 (`SAMA7G54_DDR3L`) |
| Reviewed BOM | `03_BOM/DAL_OBC_V10_final.xlsx` |
| Reference documents | Downloaded to `OBC_DAL/reference/` — see Section 6 |
| Scope | MCU power-supply pins & decoupling, MPU configuration/strap pins, DDR3L interface, PIO/peripheral signal routing — checked against Microchip's own SAMA7G54 design checklist (AN4598), not just internal consistency |
| Revision note (2026-09-07) | This document was corrected after `CPU_review_check.md` disputed the original CPU-01/02/03 findings. Every disputed net was re-traced at 24-40x zoom, junction by junction. **CPU-01, CPU-02, and CPU-03 as originally written were wrong and are withdrawn below** (see Section 3). The counter-review's own CPU-CHECK-01 (disputing the VDDANA/VDDDPHY-to-VDDANAOUT tie) was in turn checked and found **not correct** — that tie is real. |

## 1. Summary

This review checks the SAMA7G54 (U3) itself — its power pins, decoupling network, configuration/strap pins, and peripheral connections — against Microchip's **AN4598 "SAMA7G54 Hardware Design Considerations"** schematic checklist (downloaded locally; see Section 6), rather than general assumptions.

After a second, higher-resolution pass prompted by `CPU_review_check.md`, the power-pin decoupling network on sheet 10 turns out to be **fully compliant** with AN4598's requirements — the compact vertical decoupling array on that sheet is easy to misread (multiple capacitors stacked in one visual column, with net identity carried by small red power-flag labels rather than by which row a cap is drawn next to), and the original pass mis-attributed three capacitors as a result. Corrected findings:

- `TST` is hard-grounded (matches AN4598 §2.4: *"The TST pin is grounded"*).
- `JTAGSEL` is left floating via a DNP pull-down (AN4598 explicitly allows *"tie JTAGSEL to GND or leave it floating"* when boundary scan isn't needed).
- `VDDANA` and `VDDDPHY` are both wired back to the chip's own internal 2.5 V analog LDO output (`VDDANAOUT`), exactly as AN4598 §2.3 requires — **re-verified at 24x zoom**: no net-label break exists between the `VDDANA` capacitors (C59/C60) and `VDDANAOUT` (C61), and `VDDDPHY` (C67/C68) sits under a re-stated `VDDANA` flag.
- `SHDN` / `LPM` / `WKUP0` are routed to the MCP16502 companion PMIC, matching Microchip's documented SAMA7G5 + MCP16502 reference power-management pattern.
- Every individual power pin has its required 100 nF decoupling cap.
- **VDDCORE has two 4.7µF bulk capacitors** (C34 and C50 — C50 sits at the tail end of the same VDDCORE array, one row before the VDDUTMI section starts; missed in the first pass). Matches AN4598 exactly.
- **VDDIN33 has both its required capacitors**: C63 (100nF) and C64 (4.7µF) share the same junction at ball H3 — confirmed by an unbroken wire between their two dots, no intervening net-label. Matches AN4598 exactly.
- **VDDBU (VBAT, ball P11) is not floating.** The same H3/VDDIN33/C64 node has a further wire that bends down and lands directly on the P11 row, at the `VDDBU` net-flag — i.e. **VDDIN33 is directly hard-wired to VDDBU** on this sheet, independent of the separate `3.3_VBAT --[R34, DNP]-- VDDBU` jumper found elsewhere on the page. VDDBU is supplied whenever the board's main 3.3V rail is up.

## 2. Power-supply pin / decoupling audit

Method: every `VDDxxx`/`GNDxxx` pin group on sheet 10 ("MPU decoupling") was read at high resolution, cap values and ball counts recorded, and cross-checked against AN4598 §2.3's explicit per-rail requirements.

| Rail | Balls (count) | Fitted decoupling | AN4598 requirement | Status |
|---|---:|---|---|---|
| `VDDCPU` | B20,E16,E17,E19,F16 (5) | 1× 4.7µF (C19) + 5× 100nF (C20-C24) | 100nF/pin min + **one** 4.7µF | **OK** |
| `VDDIOP0` | T13,W14 (2) | 2× 100nF (C25,C26) | 100nF/pin min | OK |
| `VDDIOP1` | C14,C17 (2) | 2× 100nF (C27,C28) | 100nF/pin min | OK |
| `VDDQSPI1` | H19 (1) | 1× 100nF (C29) | 100nF/pin min | OK |
| `VDDSDMMC0` | J16 (1) | 1× 100nF (C30) | 100nF/pin min | OK |
| `VDDSDMMC1` | C11 (1) | 1× 100nF (C31) | 100nF/pin min | OK |
| `VDDSDMMC2` | F13 (1) | 1× 100nF (C32) | 100nF/pin min | OK |
| `VDDQSPI0` | N16 (1) | 1× 100nF (C33) | 100nF/pin min | OK |
| **`VDDCORE`** | L19,P19,U19,N13,F15,J9,J13,U16,U17,F6,F9,W17,Y20,L3 + P14,G15,H8,H14,T17,R17,E7,D9,AA17,AA21,L1,G11,K11,L15 (~20) | **2× 4.7µF (C34, C50)** + ~14× 100nF | "two 4.7µF ceramic capacitors" | **OK — confirmed after re-check** |
| `VDDUTMI` | A1,A5,A8,E1,G7 / B2,C5,C8,E3,F7 (10) | 1× 4.7µF (C51) + ~9× 100nF | 100nF/pin min + one 4.7µF | OK |
| `VDDANA` | E5,E6 (2) | 2× 100nF (C59,C60); **net continues into `VDDANAOUT` (no net-label break) → tied to the chip's own 2.5V LDO output** | "VDDANA... should be connected to VDDOUT25" | **OK — re-verified at 24x zoom** |
| `VDDANAOUT` (chip's internal 2.5V reg. output, = datasheet `VDDOUT25`) | J6 (1) | 1× 4.7µF (C61) | "2.2µF... close to VDDOUT25" | OK (over-specified, not a defect) |
| **`VDDIN33`** | H3 (1) | **2× cap: 100nF (C63) + 4.7µF (C64)**, both on the same junction dot | 100nF min + 4.7µF bulk required | **OK — confirmed after re-check** |
| `VDDBU` (= `VBAT`, backup domain) | P11 (1) | 2× 100nF (C64-shared-node, C66); **the VDDIN33/C64 node continues by a further wire directly onto the P11/VDDBU junction** | Must be supplied; AN4598 power-up table requires VBAT established within 0.2ms of VDDIN33 | **OK — supplied from VDDIN33, confirmed after re-check** |
| `VDDDPHY` | T15,T16 (2) | 2× 100nF (C67,C68); net continues from the same `VDDANA`-labeled segment → tied to `VDDANAOUT` | "VDDANA and VDDDPHY... connected to VDDOUT25" | **OK — re-verified at 24x zoom** |

## 3. Findings (original CPU-01/02/03 withdrawn after re-verification)

### ~~CPU-01 — VDDCORE has one 4.7µF bulk capacitor instead of the required two~~ — WITHDRAWN

The original pass read the VDDCORE decoupling array (sheet 10) as ending at C49, with only C34 as the 4.7µF bulk cap. A wider crop shows the array actually continues one more row to **C50 (4.7µF/6.3V)**, still inside the same teal-highlighted VDDCORE net group, immediately before the `VDDUTMI` net-label starts the next section. **VDDCORE has its required two 4.7µF capacitors (C34, C50). No action needed.**

### ~~CPU-02 — VDDIN33 is missing its required 4.7µF bulk capacitor~~ — WITHDRAWN

Re-traced at 40x zoom: C63 (100nF) and C64 (4.7µF) both terminate on the *same* junction dot at ball H3 (`VDDIN33`) — a continuous, unbroken wire connects them, with no net-label between them. **VDDIN33 has its required 4.7µF bulk capacitor (C64). No action needed.**

### ~~CPU-03 — VDDBU (VBAT) has no populated supply path~~ — WITHDRAWN (reversed)

The original finding was based on the separate `3.3_VBAT --[R34, DNP]-- VDDBU` jumper elsewhere on sheet 10 and correctly noted that path is unpopulated. What the first pass missed: **the VDDIN33 node itself (same node as C63/C64/H3) has a second wire that runs down and lands on the P11 (VBAT) row, at the `VDDBU` net-flag** — confirmed at 24x zoom with a continuous, unbroken trace and no intervening component. `VDDIN33` is directly hard-wired to `VDDBU`, independent of R34.

**Practical implication (not a defect, but worth recording):** `VDDBU` is supplied whenever the board's main 3.3V input rail is up, so the SAMA7's backup/shutdown-controller domain and the `PIOBU0-3` pins work normally during operation. What this design does **not** provide is backup-domain retention *through a full power-down* (e.g. RTC/backup-register state surviving 12V/main power removal) — that would require R34 to be populated and a real always-on battery source on `3.3_VBAT`, which is DNP in this BOM revision. If backup-domain retention across power loss is a requirement for this application, that's the item to raise with the hardware owner; if it isn't, the current implementation is correct as-is.

### CPU-04 — DDR3L, crystal, and general PIO routing — reviewed at overview level, no defects found

- **DDR3L interface (sheet 12):** ZQ calibration and ODT constants are explicitly documented on the schematic (`PCB Z0 = 40Ω`, `RZQ/6`, `SDRAM Z = 50Ω`, `write/read ODT = 60Ω`, `RZQ/4`, `120Ω` termination pairs), consistent with a standard SAMA7G5 + DDR3L reference implementation. A full signal-by-signal length-matching/topology review was **not** performed — that requires PCB layout data, which is outside this schematic-only review.
- **Crystals:** `Y1` (32.768kHz, NX2012SA) and `Y3` (24MHz, ABM8G) both use 18pF load capacitors — a typical value for these parts' rated load capacitance, but the exact `CL` spec of the fitted crystal part numbers was not independently cross-checked against the load-cap formula (`CL = 2×(C_ext) + C_stray`) in this pass.
- **PIO/peripheral routing:** all ~140 SAMA7G54 PIO pins were already individually traced ball-by-ball against schematic net labels in `GPIO_Mapping.xlsx` (with corrections applied per `GPIO_Mapping_Review.md`); no additional wrong-connection was found there beyond what's already tracked (the `IQR`/`IRQ` spelling item and the two tentative-but-resolved nets).
- **`SHDN`/`LPM`/`WKUP0` and `nSTRT`/`PWRHLD`:** confirmed cross-wired between the SAMA7G54's dedicated shutdown-controller pins and the MCP16502, matching Microchip's documented reference pattern (AN4598 §2.1.3: *"Use pull-up resistors on the reset (nRSTO) and interrupt (nINTO) signals"* — confirmed present as R307/R308-style 47k pull-ups per `power_supply_review.md`).

## 4. Items not independently re-derived in this pass

- LTC3569/MCP16502 rail current adequacy for the SAMA7G54's actual worst-case current draw (DDR3L + eMMC + camera/USB activity) — no load budget was built; see `power_supply_review.md` §5.
- PCB-level checks from AN4598's Layout Checklist (GND plane continuity, stack-up, decoupling-cap placement distance, high-speed length matching) — none of these are visible from the schematic PDF alone.
- Full DDR3L byte-lane/strobe-to-clock length-matching and fly-by topology — requires the PCB layout/Gerbers, not available here.

## 5. Verification checklist

- [ ] Decide whether backup-domain retention through a full power-down is required; if so, populate R34 and an always-on `3.3_VBAT` source (see CPU-03 discussion above) — otherwise no action needed on VDDBU.
- [ ] Confirm crystal load-cap values (18pF) against the exact fitted part numbers' rated `CL`.
- [ ] Run the AN4598 Layout Checklist once PCB data is available.
- [ ] Cross-check DDR3L signal length matching against the SAMA7G54 DDR3L routing guidelines in AN4598/SAMA7G5 datasheet.
- [ ] Independently re-verify BOM population (dielectric/voltage/package) for C34, C50, C64 — schematic values were confirmed by wire-tracing, but fitted-component BOM detail for these specific caps was not cross-checked in this pass.

## 6. Reference documents downloaded

Saved to `OBC_DAL/reference/` for offline use in this and future reviews:

| File | Source |
|---|---|
| `AN4598_SAMA7G54_Hardware_Design_Considerations.pdf` | [Microchip AN4598](https://ww1.microchip.com/downloads/aemDocuments/documents/MPU32/ApplicationNotes/ApplicationNotes/SAMA7G54-Hardware-Design-Considerations-DS00004598.pdf) — the schematic/layout design checklist this review is based on |
| `SAMA7G5-Series-Data-Sheet-DS60001765.pdf` | [Microchip SAMA7G5 Series Data Sheet](https://ww1.microchip.com/downloads/aemDocuments/documents/MPU32/ProductDocuments/DataSheets/SAMA7G5-Series-Data-Sheet-DS60001765.pdf) — electrical characteristics, recommended power sequencing, pin descriptions |
| `MCP16502-Data-Sheet-DS20006275.pdf` | [Microchip MCP16502 Data Sheet](https://ww1.microchip.com/downloads/aemDocuments/documents/APID/ProductDocuments/DataSheets/MCP16502-Data-Sheet-DS20006275.pdf) — companion PMIC, already used extensively in `power_supply_review.md` |

Not downloaded (chip mismatch — flagged so it isn't mistakenly reused): a search for "SAMA7G54 schematic checklist" also surfaces Microchip's older **AT06785 "SAM G54 Schematic Checklist"** — that document is for the unrelated **SAM G54** (Cortex-M4, "SAM G" family), not the **SAMA7G54** (Cortex-A7, "SAMA7" family) used on this board. It was intentionally not used as a source here.

## Sources

- [AN4598 — SAMA7G54 Hardware Design Considerations](https://ww1.microchip.com/downloads/aemDocuments/documents/MPU32/ApplicationNotes/ApplicationNotes/SAMA7G54-Hardware-Design-Considerations-DS00004598.pdf)
- [SAMA7G5 Series Data Sheet DS60001765](https://ww1.microchip.com/downloads/aemDocuments/documents/MPU32/ProductDocuments/DataSheets/SAMA7G5-Series-Data-Sheet-DS60001765.pdf)
- [MCP16502 Data Sheet DS20006275](https://ww1.microchip.com/downloads/aemDocuments/documents/APID/ProductDocuments/DataSheets/MCP16502-Data-Sheet-DS20006275.pdf)
