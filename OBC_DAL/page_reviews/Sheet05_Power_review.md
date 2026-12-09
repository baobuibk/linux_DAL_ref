# Sheet 05 — Power — Review

| Item | Value |
|---|---|
| Sheet number | 5 of 34 |
| Sheet title / SchDoc | `Power.SchDoc` |
| Document No. | 5 |
| Revision | 1.0.4 |
| Source | `02_Sche_PDF/DAL_OBC_V104.pdf`, page 5 |
| Scope of this file | Per-sheet, pin-level check. The power-tree/sequencing narrative is in `power_supply_review.md` and is not repeated. |

## 1. Sheet content — six functional blocks

| Block (as titled on sheet) | Device | In → Out |
|---|---|---|
| EFUSE for 5V MASTER | U33 TPS259470ARPWR | `+5V_PC104` → `+5V_MASTER` |
| EFUSE for SAMA7 | U24 TPS259470ARPWR | `+5V_MASTER` → `+5V_SAMA7_eFUSE` |
| EFUSE for 5V AI | U34 TPS259470ARPWR | `+5V_MASTER` → `+5V_AI_eFUSE` |
| LDO for SAMA7 | VR1 LM1117MP-3.3/NOPB | `+5V_SAMA7` → `+3.3V_SAMA7` |
| LDO 3.3V | VR2 LM1117MP-3.3/NOPB | `+5V_SAMA7` → `+3.3V_SENSE` |
| LDO for MIPI SWITCH | U44 TLV75518PDBVR | `+3.3V` → `+1.8V` |

Note the 12 V eFuse (U25) is **not** on this sheet — it is on sheet 7 (`CONNECTOR_IN`). The FPGA eFuse (U30) is on sheet 27.

## 2. Components on this sheet

| Ref | MPN | Function | BOM status |
|---|---|---|---|
| U24, U33, U34 | TI TPS259470ARPWR | eFuse / electronic circuit breaker | Fitted |
| VR1, VR2 | TI LM1117MP-3.3/NOPB | 3.3 V fixed LDO, SOT-223 | Fitted |
| U44 | TI TLV75518PDBVR | 1.8 V LDO, SOT-23-5 | Fitted |
| D9, D15, D18 | SS54 | Schottky, output clamp | Fitted |
| DS1, DS2, DS3, D17 | 150060YS75000 (`_LED_RED`) | Rail-present indicators | Fitted |
| R302, R309, R314, R445 | 3.24 k | LED series resistors | Fitted |
| R433/R436/R437 (U33), R298/R301/R303 (U24), R440/R443/R444 (U34) | 470 k / 36 k / 137 k, and 470 k / 10 k / 133 k on U34 | EN-UVLO and OVLO dividers | Fitted |
| R434, R435, R299, R300, R441, R442 | 47 k | AUXOFF / FLT open-drain pull-ups | Fitted |
| R438, R304, R446 | 1.6 k | ILM current-limit set | Fitted |
| R518 | 1 k | U44 EN pull-up | Fitted |
| C271/C272, C229/C230, C277/C278 | 2.2 nF | ITIMER and DVDT timing caps | Fitted |
| C267–C270, C225–C228, C273–C276 | 47 µF / 1 µF | eFuse input/output bulk | Fitted |
| C231–C236 | 10 µF / 47 µF | LDO input/output bulk | Fitted |
| C299, C300 | 10 µF/20 V | U44 input/output | Fitted |
| **JP8, JP12** | DNP/0R | **eFuse bypass jumpers** (U24, U33) | **DNP** |
| **SB4** | JUMPER | **eFuse bypass solder bridge** (U34) | **DNP section** |
| R439 | DNP/10 k | Optional pull-up on U34 EN node | **DNP** |

## 3. IC pin-function check vs datasheet

### 3.1 TPS259470ARPWR (U33 / U24 / U34) — checked against TI TPS25947 datasheet (SLVSFC9C), Table 5-1

The fitted device is the **TPS259470x** variant, so pin 3 = **AUXOFF** and pin 4 = **FLT** (the schematic symbol prints the combined `PG/AUXOFF` and `PGTH/FLT` names covering all variants — that is symbol convention, not an error).

| Pin | Datasheet name / type (259470x) | Datasheet function | Wired on this board (U33 shown; U24/U34 identical topology) | Verdict |
|---:|---|---|---|---|
| 1 | EN/UVLO — analog in | Active-high enable; divider from IN to GND sets UVLO. **Do not leave floating** | R433 470 k from IN, R436 36 k to GND | **Correct** |
| 2 | OVLO — analog in | Divider from supply to GND sets OVLO. **Do not leave floating** | R437 137 k (U33) / R303 137 k (U24) / R444 **133 k** (U34) | **Correct use, but see PWR5-02** |
| 3 | AUXOFF — open-drain digital out | Asserted high when input valid and inrush complete | R434 47 k pull-up | **Correct** (open-drain needs pull-up) |
| 4 | FLT — open-drain digital out | Active-low fault indicator | R435 47 k pull-up | **Correct** (see PWR5-03) |
| 5 | IN — power | Power input | `+5V_PC104` (U33) / `+5V_MASTER` (U24, U34) | **Correct** |
| 6 | OUT — power | Power output | `+5V_MASTER` / `+5V_SAMA7_eFUSE` / `+5V_AI_eFUSE` | **Correct** |
| 7 | DVDT — analog out | Cap to GND sets output slew rate | C272 2.2 nF to GND | **Correct** — matches sheet note `2000/2200 = 0.91 V/ms` |
| 8 | GND — ground | System ground | GND | **Correct** |
| 9 | ILM — analog out | Resistor to GND sets current limit. **Do not leave floating** | R438 1.6 k to GND | **Correct** — matches sheet note `3334/1600 = 2.08 A` |
| 10 | ITIMER — analog out | Cap to GND sets overcurrent blanking interval | C271 2.2 nF to GND | **Correct** |

Verified visually at 18–22× zoom on U33; U24 and U34 use the same component pattern with their own designators.

### 3.2 LM1117MP-3.3/NOPB (VR1, VR2) — SOT-223

| Pin | Datasheet name | Wired to | Verdict |
|---:|---|---|---|
| 3 | VIN | `+5V_SAMA7` (both VR1 and VR2) — verified at 18× zoom | **Correct** |
| 2 | VOUT | `+3.3V_SAMA7` (VR1) / `+3.3V_SENSE` (VR2) | **Correct** |
| 4 | VOUT (tab) | tied to pin 2 output net | **Correct** — tab is VOUT on this package, and it is *not* tied to GND |
| 1 | GND | GND | **Correct** (fixed-output version; pin 1 is GND, not ADJ) |

### 3.3 TLV75518PDBVR (U44) — SOT-23-5 (DBV)

| Pin | Name | Wired to | Verdict |
|---:|---|---|---|
| 1 | VIN | `+3.3V` (post-R103-shunt peripheral rail), C299 10 µF | **Correct** |
| 2 | GND | GND | **Correct** |
| 3 | EN | R518 1 k pull-up to `+3.3V` → permanently enabled | **Correct** (EN must not float) |
| 4 | NC | marked with a red ✗ (no connect) | **Correct** — NC pin properly left open |
| 5 | VOUT | `+1.8V`, C300 10 µF | **Correct** |

Device rating is **500 mA** (confirmed from TI's product data in an earlier review round), not 300 mA.

## 4. SAMA7G54 (MCU) pins involved on this sheet

Only one MCU signal reaches this sheet:

| Ball | PIO | Peripheral function used | Net | Direction (w.r.t. MCU) | Purpose |
|---|---|---|---|---|---|
| V15 | PA15 | GPIO (no peripheral labelled) | `POW_ONOFF_AI` | **MCU output** | Drives U34 EN/UVLO node — enables the AI-board 5 V branch |

Behaviour: R443 10 k to GND holds the node low (branch **OFF**) by default; R439 (10 k pull-up to `+5V_SAMA7`) is **DNP**, so nothing passively turns it on. Firmware must drive PA15 high to enable `+5V_AI`. Cross-ref `GPIO_Mapping.xlsx` and `power_supply_review.md` §2.2.

U33 and U24 are resistor-biased only — **no MCU pin** participates in the master or SAMA7 branch enable.

## 5. Connectors on this sheet

**None.** No connector symbols appear on sheet 5; all rails leave via off-sheet net labels.

## 6. Findings / observations

### PWR5-01 — Three DNP protection bypasses live on this sheet
`JP12` (across U33), `JP8` (across U24) and `SB4` (across U34) each short the eFuse IN to OUT if populated, defeating current-limit, slew-rate and OVLO protection for that branch. All three are DNP in the released BOM, which is the correct default. This is the sheet-5 instance of `power_supply_review.md` **PWR-10** — recommend an explicit assembly-variant note on the sheet itself so the bypasses cannot be populated without review.

### PWR5-02 — Two different OVLO dividers carry the same printed 5.44 V annotation
All three blocks print the same note `Overvoltage Protector: 1.2*(133+470)/133 = 5.44 V`, but the fitted lower-leg resistors differ:

| eFuse | OVLO lower-leg resistor | Matches the printed 133 k formula? |
|---|---|---|
| U33 | R437 = **137 k** | No |
| U24 | R303 = **137 k** | No |
| U34 | R444 = **133 k** | Yes |

So on this sheet alone the annotation is correct for U34 and stale for U33/U24. Confirms `power_supply_review_check.md` **PSC-06**; closure belongs to open item **HW-04** (publish min/typ/max UVLO, OVLO and ILIM per eFuse from the fitted values, with tolerances).

### PWR5-03 — FLT and AUXOFF are pulled up locally but not routed to the MCU
On all three eFuses, pin 3 (AUXOFF) and pin 4 (FLT) get a local 47 k pull-up and go no further — no net label carries them to a SAMA7 input. Consequences:
- The MCU cannot detect or log an eFuse fault (over-current, thermal, OVLO) on the master, SAMA7 or AI branch.
- The TPS259470A is the auto-retry variant, so a persistent fault produces silent retry cycling with no firmware visibility.

This is the sheet-5 evidence behind `power_supply_review_check.md` **PSC-14**. Not an electrical error — the pull-ups are correct for open-drain outputs — but it is a diagnosability gap worth an explicit design decision.

### PWR5-04 — Rail-present LEDs are always-on indicators
DS1 (`+5V_SAMA7_eFUSE`), DS2 (`+3.3V_SAMA7`), DS3 (`+3.3V_SENSE`) and D17 (`+5V_AI_eFUSE`) are each a red LED with a 3.24 k series resistor to GND. At 3.3 V and ~1.9 V Vf that is roughly **0.4 mA**; at 5 V roughly **0.95 mA**. Low, but they are permanently lit whenever the rail is up — a fixed quiescent draw on every monitored rail, and they sit *inside* the shunt-measured branch so they appear in the PAC1934 current readings. Note for anyone interpreting telemetry or building a low-power budget.

### PWR5-05 — Correct: both LDOs are fed post-shunt
VR1 and VR2 both take `+5V_SAMA7` (i.e. downstream of shunt R81), verified at 18× zoom. This means U6/SENSE1 correctly measures the total `+5V_SAMA7` branch current including both LDOs and the MCP16502. Recorded here because the alternative (feeding them from `+5V_SAMA7_eFUSE`, upstream of the shunt) would have silently excluded them from telemetry.

### PWR5-06 — `+1.8V` (U44) is derived from `+3.3V`, so it is measured indirectly
U44's input is the `+3.3V` rail downstream of shunt R103, so the MIPI-switch 1.8 V load appears inside SENSE3's reading rather than having its own channel. Correct and intentional as far as can be seen; noted so telemetry is interpreted properly.
