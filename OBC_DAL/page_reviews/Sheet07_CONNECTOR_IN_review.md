# Sheet 07 — CONNECTOR_IN.SchDoc — Review

| Item | Value |
|---|---|
| Sheet | 7 of 34 |
| SchDoc | `CONNECTOR_IN.SchDoc` |
| Document No. | 7 |
| Revision | 1.0.4 (07/07/2026) |
| Source | `02_Sche_PDF/DAL_OBC_V104.pdf`, page 7 |
| Blocks | `CONN IN` (J7 + input-select level shifter), `EFUSE 12V` (U25) |

## 1. Components on this sheet

| Ref | Part / value | BOM status | Function |
|---|---|---|---|
| J7 | Molex `5090500991`, 9 contacts + M1/M2 | Fitted | Board input connector: 12 V, RS422 pair, input-select |
| U25 | TI `TPS259470ARPWR` | Fitted | 12 V eFuse / electronic circuit breaker |
| Q6 | `MMBT2222A` (NPN) | Fitted | Inverting level shifter, `CONN_IN_SEL` → `RS422_CONSOLE_SEL` |
| R337 | 10 k | Fitted | Q6 base series |
| R338 | 47 k | Fitted | Q6 base-emitter pulldown |
| R316 | 10 k | Fitted | Pull-up on Q6 collector to `+3.3V_SAMA7` |
| R339 / R342 / R343 | 470 k / 10 k / 47 k | Fitted | U25 EN-UVLO / OVLO divider string |
| R340, R341 | 47 k | Fitted | Pull-ups on `PG/AUXOFF` and `PGTH/FLT` |
| R344 | 1.6 k | Fitted | U25 current-limit set (ILIM) |
| C247, C248 | 2.2 nF/10 V | Fitted | U25 dV/dt (slew-rate) programming |
| C245 | 47 µF/25 V | Fitted | Input bulk on `+12V_CONN_IN` |
| C246 | 1 µF/20 V | Fitted | Input decoupling |
| C243, C244 | 47 µF/25 V | Fitted | Output bulk on `+12V_PC104` |
| D1 | `SS54` Schottky | Fitted | Output clamp/reverse path on `+12V_PC104` |
| JP9 | 0 Ω | **DNP** | Optional bypass of U25 (defeats 12 V eFuse protection) |

## 2. IC pin-function check vs datasheet — U25 TPS259470ARPWR

| Pin | Datasheet name | Wired to | Matches intent? |
|---|---|---|---|
| 5 | IN | `+12V_CONN_IN` (from J7 pins 1/2) | Yes |
| 6 | OUT | `+12V_PC104` | Yes |
| 1 | EN/UVLO | R339 470 k (from IN) / R342 10 k divider node | Yes — resistor-biased self-enable, no GPIO gating |
| 2 | OVLO/OVCSEL | R343 47 k node of the same divider string | Yes |
| 3 | PG/AUXOFF | R340 47 k pull-up | Yes (power-good indication) — **not routed to the MCU** |
| 4 | PGTH/FLT | R341 47 k pull-up | Yes (fault flag) — **not routed to the MCU** |
| 9 | ILIM | R344 1.6 k to GND | Yes |
| 7, 10 | dV/dt | C248 2.2 nF, C247 2.2 nF | Yes |
| 8 | GND | GND | Yes |

On-sheet design annotation (transcribed verbatim): *Undervoltage Protector: NONE / Overvoltage Protector: 1.2\*(47+470)/47 = 13.2 V / Slew Rate: 2000/2200 = 0.91 V/ms / I-LIM: 3334/1600 = 2.08 A.* These are the designer's nominal figures; tolerance-bounded recalculation remains open as HW-04 / PWR-06 in `power_supply_review.md`.

## 3. SAMA7G54 (MCU) pins on this sheet

**None.** No MCU ball connects on sheet 7. The two signals that leave this sheet toward MCU-side logic are:

| Net | Leaves to | MCU-side endpoint | Direction (w.r.t. MCU) |
|---|---|---|---|
| `RS422_CONSOLE_SEL` | Sheet 17 (`DEBUG_CONSOLE`) | U19 SN74LV4052A mux select — not an MCU pin | n/a (selects the console mux) |
| `RS_422_TX±`, `RS_422_RX±` | Sheets 8, 23 | RS422 PHY U23 (sheet 23), then MCU FLEXCOM10 `PC30/PC31` | TX out of board, RX into board |

## 4. Connector — J7 (CONN IN)

Molex `5090500991`, 9 signal contacts + M1/M2 mechanical/shield pads.
Pin assignment below is the on-sheet description table, cross-checked against the drawn wiring.

| Pin | Net | Description (on-sheet) | Direction |
|---:|---|---|---|
| 1 | `+12V_CONN_IN` | VIN_12V | **Power in** |
| 2 | `+12V_CONN_IN` | VIN_12V | **Power in** |
| 3 | GND | GND | Ground |
| 4 | GND | GND | Ground |
| 5 | `CONN_IN_SEL` | USB_EN | **In** (external select input) |
| 6 | `RS_422_TX+` | RS-422 TX+ / USB_D+ | **Out of board** (dual-use, see below) |
| 7 | `RS_422_TX-` | RS-422 TX- / USB_D- | **Out of board** (dual-use, see below) |
| 8 | `RS_422_RX+` | RS-422 RX+ | **Into board** |
| 9 | `RS_422_RX-` | RS-422 RX- | **Into board** |
| M1, M2 | GND | Shield / mechanical | Ground |

**Mating connector:** the BOM is board-side only and lists **no mating part**. A search for Molex P/N `5090500991` did not return an authoritative datasheet, so the mating housing/crimp family is **not verified** here. This is compounded by an existing BOM defect: the BOM footprint field reads `MOLEX_5040500991` while the MPN is `5090500991` (recorded as BOM-05 in `hardware_architecture_review.md`). Resolve the true part number before specifying a harness.

## 5. Signal-direction notes

- `CONN_IN_SEL` (pin 5) drives Q6 through R337. Q6 is an **inverting** stage: `CONN_IN_SEL` high → Q6 conducts → `RS422_CONSOLE_SEL` pulled **low** (R316 10 k pulls it to `+3.3V_SAMA7` when Q6 is off). Confirm the intended polarity against the U19 mux truth table on sheet 17.
- 12 V flows **in** at J7 and **out** at H2 pins 23/24 — this board does not consume 12 V locally and has no 12 V→5 V converter (see `power_supply_review.md` §2).

## 6. Findings / observations

| ID | Observation |
|---|---|
| S07-01 | Pins 6/7 are documented as dual-use RS-422 TX± **and** USB D+/D-. Only the RS422 nets are actually drawn on this sheet; no USB switching element is visible here. The mode-select mechanism, allowed cable type and power-up default are undefined in the source package. Carried as HW-03 in `hardware_architecture_review.md`. |
| S07-02 | J7 MPN vs footprint mismatch (`5090500991` vs `MOLEX_5040500991`) — BOM-05. Blocks mating-connector definition. |
| S07-03 | `PG/AUXOFF` and `PGTH/FLT` are locally pulled up but not routed to the MCU, so 12 V eFuse faults are not observable in firmware. Same pattern as the other four eFuses (PSC-14 in `power_supply_review_check.md`). |
| S07-04 | JP9 (DNP 0 Ω) can bypass U25 entirely. Population control needed — PWR-10. |
