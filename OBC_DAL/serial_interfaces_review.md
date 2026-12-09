# OBC (BEE-DAL) — RS422 / RS485 / RS232 Path Review

| Item | Value |
|---|---|
| Review date | 2026-09-08 |
| Reviewed schematic | `02_Sche_PDF/DAL_OBC_V104.pdf`, rev 1.0.4 — sheets 7 (`CONNECTOR_IN`), 8 (`CONNECTOR_BUS`), 17 (`DEBUG_CONSOLE`), 22 (`RS485`), 23 (`RS422`), 24 (`RS232`) |
| Reviewed BOM | `03_BOM/DAL_OBC_V10_final.xlsx` |
| Scope | Full signal path for all three serial interfaces from SAMA7G54 UART peripheral through to connector pin, including every switch/mux/jumper in between and its control logic |

## 1. Summary — what actually switches, and what doesn't

Of the three interfaces, **only RS422 has active switching logic**. RS485 and RS232 are simple, static, always-on paths with no mux or jumper in the signal chain.

| Interface | Transceiver | SAMA7 UART peripheral(s) | Switching in the path? | Exits via |
|---|---|---|---|---|
| RS422 | U23 LTC2865HMSE#TRPBF | **Two**, time-shared: FLEXCOM10 (dedicated) or FLEXCOM3 (debug console) | **Yes** — U19 analog mux (Section 3), plus two RX-path jumpers SB2/SB3 (Section 4) | **Both** J7 and H1/PC104 (same physical net, bussed — Section 4) |
| RS485 | U28 MAX3485CSA+T | One, fixed: FLEXCOM0 | None | H1/PC104 only |
| RS232 | U35 SN65C3232PWR (dual channel) | Two, fixed: FLEXCOM4 (ch.1) and FLEXCOM8 (ch.2) | None | H1/PC104 only |

**Important correction to earlier documentation:** `hardware_architecture.md` and every document derived from it (`GPIO_Mapping.xlsx` notes, `hardware_architecture_review.md` finding HW-03, the mkdocs digests) describe J7 pins 6/7 as a "dual-use RS422 TX+ / USB D+" contact pair, and flag the ambiguity as an open interface risk. **This is wrong.** Re-reading sheet 7 at high resolution shows J7 pins 6-9 are wired *only* to `RS_422_TX+`, `RS_422_TX-`, `RS_422_RX+`, `RS_422_RX-`, referenced solely to sheets 8 and 23 (RS422) — there is no USB reference anywhere in that net group. J7 pin 5 is a separate, unrelated signal, `CONN_IN_SEL` (see Section 3.2). SAMA7's USB port A goes to J3 (micro-USB, sheet 17) via its own dedicated `MPU_USBA_N/P` nets; SAMA7's USB port B goes to H1 (PC104) pins 2/4 via `MPU_USBB_N/P`. Neither USB port touches J7. This correction is applied in Section 6 below; **the open item "J7 pins 6/7 dual-use, define allowed mating harness/mode" in `hardware_architecture.md` should be closed as not applicable.**

## 2. RS485 path (no switching — reference case)

```mermaid
flowchart LR
    subgraph MCU["SAMA7G54"]
        TX["PE3 FLEXCOM0 TX\nSAM_STX_RS485_UART_TX"]
        RX["PE4 FLEXCOM0 RX\nSAM_STX_RS485_UART_RX"]
        DERE["PE5\nSAM_RS485_DE_RE"]
    end
    subgraph U28["U28 MAX3485CSA+T"]
        DI["DI (4)"]
        RO["RO (1)"]
        DE["DE (3)"]
        RE["/RE (2)"]
        AB["A(6)/B(7)"]
    end
    TX -->|OUT| DI
    RO -->|IN to MCU| RX
    DERE -->|OUT, drives both| DE
    DERE -->|OUT, drives both| RE
    AB -->|"R228 120R termination (fitted)"| PC104["H1 pin 38 = A\nH1 pin 37 = B"]
```

- **DE and RE are tied to the *same* GPIO** (PE5, `SAM_RS485_DE_RE`) — standard half-duplex wiring: driving PE5 high enables the line driver and simultaneously disables the receiver output (RE is active-low), and vice versa. Firmware must not attempt to receive while PE5 is high.
- **R228 (120Ω) termination is fitted** (not DNP) across A/B — this board is wired as if it is always the end of the RS485 bus segment. If it's used mid-bus in a multi-drop network, this fixed termination should be reviewed.
- No jumper, no mux — this is a fixed, single-purpose path. It never reaches J7.
- Connector: H1 (PC104, Samtec ESQ-126-14-G-D) pins 37 (B) / 38 (A) only. No mating connector specified in this board's BOM (board-side only).

## 3. RS422 path — the switched interface

### 3.1 Physical layer (U23 LTC2865, differential lines)

```mermaid
flowchart LR
    subgraph EXT["External connectors (bussed together)"]
        J7p["J7 pins 6-9\nTX+/TX-/RX+/RX-"]
        H1p["H1 pins 9,11,13,15\nRX+/RX-/TX+/TX-"]
    end
    subgraph U23box["U23 LTC2865HMSE (RS422/RS485 transceiver)"]
        A["A(11)/B(10)\nreceiver diff. in"]
        ZY["Z(9)/Y(8)\ndriver diff. out"]
        DIRO["DI(4) / RO(1)"]
        DERE2["DE(3) / /RE(2)"]
    end
    J7p -->|"RX+/RX- direct, TX+/TX- direct"| H1p
    H1p <-->|"TX+/TX- hard-wired, no jumper"| ZY
    H1p <-->|"RX+/RX- via SB2/SB3 jumpers -\npopulation ambiguous, see 4.2"| A
```

- J7's RS422 pins and H1's RS422 pins are **the same net**, not switched between connectors — an external device on J7 and the PC104 backplane both see the identical differential pair. Only one active RS422 endpoint should be connected at a time unless a genuine multi-drop topology is intended.
- Line termination: R236 (across the RX pair, A/B) and R237 (across the TX pair, Z/Y) are both **120Ω, DNP** — no on-board termination fitted by default, consistent with not assuming this board is always the line end.
- `RE` (pin 2, active-low) and `DE` (pin 3) are **separately** driven by two different SAMA7 GPIOs (`SOM_RS422_RE` = PE0, `SOM_RS422_DE` = PD31) — unlike RS485's single shared control line, RS422 here allows independent receiver-enable and driver-enable control (full-duplex capable).

### 3.2 UART-side switching — U19 SN74LV4052A, 4:1 analog mux (sheet 17)

This is the interesting part. U23's logic-side pins (`DI` driver input, `RO` receiver output) do not connect straight to one fixed SAMA7 UART. They connect to a **dual 4-channel analog mux** that time-shares the RS422 transceiver between **two different SAMA7 UART peripherals**:

```mermaid
flowchart LR
    subgraph MCU["SAMA7G54"]
        F10TX["PC30 FLEXCOM10 TX\nMPU_UART_RS422_TX"]
        F10RX["PC31 FLEXCOM10 RX\nMPU_UART_RS422_RX"]
        F3TX["PD16 FLEXCOM3 TX\nMPU_UART_CONSOLE_TX"]
        F3RX["PD17 FLEXCOM3 RX\nMPU_UART_CONSOLE_RX"]
    end
    subgraph U19box["U19 SN74LV4052A"]
        Y0["1Y0/2Y0"]
        Y1["1Y1/2Y1"]
        COM["1-COM = RS422_TX\n2-COM = RS422_RX"]
        SEL["A (pin 10)"]
    end
    F10TX --> Y0
    F10RX --> Y0
    F3TX --> Y1
    F3RX --> Y1
    Y0 -.->|"SEL=A=LOW"| COM
    Y1 -.->|"SEL=A=HIGH"| COM
    COM --> U23box2["U23 DI / RO"]
```

Truth table (from the SN74LV4052A datasheet, printed on the schematic as Table 7-1), with `B` (pin 9) and `INH` (pin 6) both hard-tied low via R279/R280 (4.7k to GND, always populated) so only `A` matters:

| A | ON channels | SAMA7 peripheral connected to the RS422 transceiver |
|---|---|---|
| L | 1Y0, 2Y0 | **FLEXCOM10** — the dedicated RS422 UART |
| H | 1Y1, 2Y1 | **FLEXCOM3** — the SAMA7 debug console UART |

So depending on the mux state, the physical RS422 wires (on both J7 and H1) carry **either** the board's normal RS422 data traffic **or** the SAMA7's serial debug console — never both. The schematic itself labels this mux "`[Default] RS422`".

### 3.3 What drives the mux select line — and a real design-margin finding

`A` (the select pin) is net `RS422_CONSOLE_SEL`, sourced from **sheet 7**, not from a SAMA7 GPIO:

```mermaid
flowchart LR
    J7p5["J7 pin 5\nCONN_IN_SEL\n(external harness signal)"] -->|"R337 10k series"| Q6base["Q6 base\n(R338 47k to GND\nkeeps base low if J7 pin 5 floats)"]
    Q6base --> Q6["Q6 MMBT2222A NPN\n(common-emitter inverter)"]
    Q6 -->|"collector"| SELnet["RS422_CONSOLE_SEL\n(R316 10k pull-up to 3.3V)"]
    SELnet --> MuxA["U19 pin A\n(sheet 17)"]
    MuxA -.->|"also loaded by R278 4.7k\nto GND on sheet 17\n(R277 pull-up here is DNP)"| GND2["GND"]
```

Topology, read pin-by-pin off the schematic (sheets 7 and 17):

- `J7` pin 5 (`CONN_IN_SEL`) → R337 (10k, series) → Q6 base. R338 (47k, to GND) biases the base low whenever J7 pin 5 is left open, so Q6 defaults **off**.
- Q6 is wired as a standard NPN common-emitter inverter: emitter to GND, collector to `RS422_CONSOLE_SEL`, pulled up by R316 (10k, to +3.3V).
- **Q6 ON** (J7 pin 5 driven high by the harness) → collector saturates to near-GND → `RS422_CONSOLE_SEL` solidly **LOW** (well within the SN74LV4052A's VIL max of 0.99V at 3.3V supply) → mux selects **FLEXCOM10 (RS422)**.
- **Q6 OFF** (J7 pin 5 open, the default/no-harness state) → `RS422_CONSOLE_SEL` is set only by the R316/R278 divider (R316 10k to 3.3V, opposed by R278 4.7k to GND on sheet 17 — R277, the pull-up that would be needed *at the mux* to reach a clean high, is **DNP**). That divider computes to **≈1.06 V**.

**Finding — SI-01 (see Section 7):** the SN74LV4052A's datasheet-guaranteed thresholds at VCC = 3.3V are VIL(max) = 0.99V and VIH(min) = 2.31V. The Q6-off default of ≈1.06V falls **inside the undefined region between those two thresholds** — it is not a datasheet-compliant logic level in either direction. It is much closer to VIL than VIH, so in practice the mux will very likely still resolve this as LOW (same state as Q6-on), meaning **the design, as currently populated, may never reliably reach the mux's HIGH state at all** — i.e. the "route RS422 pins to the debug console" alternate path may not be reachable via `CONN_IN_SEL` with R277 left DNP. Populating R277 (making it a real ~4.7k/4.7k-ish divider firmly above 2.31V when Q6 is off) would fix this and restore genuine two-state switching. This should be bench-verified (scope `RS422_CONSOLE_SEL` with J7 pin 5 both driven and floating) before relying on the console-select feature.

Separately, note that FLEXCOM3 (the debug console UART) is **also** reachable directly and unconditionally via J4's local 4-pin header (Section 5.2 of `hardware_architecture.md`, sheet 17 "UART CONSOLE" block) regardless of this mux's state — so local console access does not depend on the RS422 sharing scheme working correctly; only the *remote-over-RS422* console path does.

## 4. RS422 jumpers SB2/SB3 — connector-side switching

Sheet 23 carries a note: *"jumper for switching RS485 & RS422"*, attached to two jumpers, SB2 and SB3, sitting in series in the **receive** path only:

```
External "RS422/RS485_A" --[SB3]--> RS_422_RX_P --> U23 pin A (11)
External "RS422/RS485_B" --[SB2]--> RS_422_RX_N --> U23 pin B (10)
```

- The **transmit** pair (`RS422_Z`/`RS422_Y`, U23 pins 8/9) has **no jumper** — it is hard-wired straight through from J7/H1 regardless of SB2/SB3.
- **BOM population status of SB2/SB3 is ambiguous**, the same issue already flagged for J2/J9/J11/J13/J20 in `hardware_architecture_review.md` (BOM-04): SB1/SB2/SB3/SB4/SB6 are listed in the BOM's DNP-list section by row position, but their Name field reads plain `JUMPER` rather than `DNP/0R` like every other row in that section. **This needs assembly-drawing confirmation, not an assumption.** If SB2/SB3 are genuinely open (not bridged), U23's receiver inputs are completely disconnected from both J7 and H1's RX+/RX- pins — RS422 receive would not function at all, regardless of the U19 mux state, while RS422 transmit would be unaffected.
- What "switching RS485 & RS422" most plausibly describes: this jumper pair lets the assembler electrically isolate U23's on-board receiver from the external `A`/`B` wires, so that those same two physical conductors (on the external harness) can instead be wired for a genuine external RS485 device without U23's receiver loading or misinterpreting the RS485 signaling. It does **not** connect those wires to the board's own RS485 transceiver (U28) — U28 has its own, completely independent pins (H1 37/38, Section 2) with no relation to SB2/SB3. This interpretation is the most consistent reading of the schematic, but was not found stated explicitly anywhere in the design — treat it as inferred intent, not a confirmed fact, until checked against the harness/ICD documentation.

## 5. RS232 path (no switching — reference case)

```mermaid
flowchart LR
    subgraph MCU2["SAMA7G54"]
        F4TX["PD18 FLEXCOM4 TX\nRS232_1_UART_TX"]
        F4RX["PD19 FLEXCOM4 RX\nRS232_1_UART_RX"]
        F8TX["PC14 FLEXCOM8 TX\nRS232_2_UART_TX"]
        F8RX["PC13 FLEXCOM8 RX\nRS232_2_UART_RX"]
    end
    subgraph U35box["U35 SN65C3232PWR (dual RS232 transceiver)"]
        Ch1["T1IN/R1OUT\n(channel 1)"]
        Ch2["T2IN/R2OUT\n(channel 2)"]
    end
    F4TX --> Ch1
    Ch1 --> F4RX
    F8TX --> Ch2
    Ch2 --> F8RX
    Ch1 --> PC104a["H1 pin 20 (TX) / pin 19 (RX)"]
    Ch2 --> PC104b["H1 pin 41 (TX) / pin 39 (RX)"]
```

- Two fully independent channels, each permanently wired to one SAMA7 UART peripheral. No mux, no jumper, no shared resource between them.
- Both channels exit via H1/PC104 only — RS232 never reaches J7.
- C142-C145 (1µF each) are U35's internal charge-pump capacitors (standard application circuit for this part); C141 (1µF) is VCC decoupling.

## 6. Connector pin tables (direction relative to the SAMA7G54 side of each transceiver)

### 6.1 J7 — CONN IN (Molex 5090500991, 9-pin) — RS422 only, corrected

| Pin | Net | Direction (external device ↔ board) |
|---:|---|---|
| 1, 2 | `+12V_CONN_IN` | Power in |
| 3, 4 | GND | Ground |
| 5 | `CONN_IN_SEL` | External control input → drives Q6 → `RS422_CONSOLE_SEL` (Section 3.3) |
| 6 | `RS_422_TX+` | Board output (driver) |
| 7 | `RS_422_TX-` | Board output (driver) |
| 8 | `RS_422_RX+` | Board input (receiver), via SB3 |
| 9 | `RS_422_RX-` | Board input (receiver), via SB2 |
| M1, M2 | GND | Shield |

**No USB signals are present on this connector.** This corrects the "dual-use RS422/USB" claim in `hardware_architecture.md` Section 7.1 and the associated open item in Section 8 — both should be updated (see Section 8 of this document).

### 6.2 H1 (PC104) — relevant pins only (full 52-pin table already in `hardware_architecture.md` §7.2)

| Pin | Net | Direction |
|---:|---|---|
| 9 | `RS_422_RX+` | Board input — same net as J7 pin 8 |
| 11 | `RS_422_RX-` | Board input — same net as J7 pin 9 |
| 13 | `RS_422_TX+` | Board output — same net as J7 pin 6 |
| 15 | `RS_422_TX-` | Board output — same net as J7 pin 7 |
| 19 | `PC104_RS232_1_RX` | Board input (into U35 R1IN) |
| 20 | `PC104_RS232_1_TX` | Board output (from U35 T1OUT) |
| 37 | `PC104_RS485_B` | Bidirectional (half-duplex, U28) |
| 38 | `PC104_RS485_A` | Bidirectional (half-duplex, U28) |
| 39 | `PC104_RS232_2_RX` | Board input (into U35 R2IN) |
| 41 | `PC104_RS232_2_TX` | Board output (from U35 T2OUT) |

No mating connector is specified for H1 in this board's BOM (board-side Samtec ESQ-126-14-G-D socket only).

## 7. Findings

### SI-01 — RS422_CONSOLE_SEL default bias lands in the mux's undefined input region

**Severity:** Medium
**Evidence:** Section 3.3. With Q6 off (the default state when J7 pin 5 is not driven), R316 (10k to 3.3V) and R278 (4.7k to GND) form a divider landing at ≈1.06V, between the SN74LV4052A's VIL(max)=0.99V and VIH(min)=2.31V at VCC=3.3V. R277, the local pull-up that would be needed at the mux to reach a clean HIGH, is DNP.
**Risk:** The mux may never reliably reach its HIGH state (FLEXCOM3/console routed onto the RS422 pins), regardless of J7 pin 5. Both the driven and floating states of `CONN_IN_SEL` likely resolve to the same mux selection (RS422/FLEXCOM10).
**Required action:** Bench-measure `RS422_CONSOLE_SEL` with J7 pin 5 floating and driven high. If the console-select feature is required, populate R277.

### SI-02 — SB2/SB3 (RS422 receive-path jumpers) population status is ambiguous

**Severity:** Medium
**Evidence:** Section 4. BOM lists SB1/SB2/SB3/SB4/SB6 as plain `JUMPER` (not `DNP/0R`) despite sitting in the BOM's DNP-list section by row position — the same ambiguity already open as BOM-04 for J2/J9/J11/J13/J20.
**Risk:** If open, RS422 receive is completely disconnected on both J7 and H1, independent of the U19 mux state.
**Required action:** Confirm SB2/SB3 population from the assembly drawing or physical board.

### SI-03 — Corrected: J7 has no USB signals (documentation fix, not a hardware defect)

**Severity:** Documentation only
**Evidence:** Section 1, Section 6.1. `hardware_architecture.md` §7.1 and its Section 8 open item both describe a J7 pins 6/7 RS422/USB dual-use that does not exist on this schematic.
**Required action:** Update `hardware_architecture.md` (done — see Section 8 below) and any derived documents (mkdocs digests, `GPIO_Mapping.xlsx` notes referencing this) to remove the USB dual-use claim.

### SI-04 (informational) — RS422 physically bussed across J7 and H1

**Severity:** Low / informational
**Evidence:** Section 3.1 — J7 pins 6-9 and H1 pins 9/11/13/15 are the same net, not switched between connectors.
**Note:** Only one active RS422 endpoint should be connected at a time on the external cable and the PC104 backplane simultaneously, unless a genuine shared/multi-drop topology is intended. Worth a line in the system ICD.

## 8. Correction applied to `hardware_architecture.md`

Section 7.1 (J7 pinout) and Section 8 (integration constraints) previously described J7 pins 6/7 as dual-use RS422 TX / USB D+/D-. That claim is removed and replaced with the corrected, USB-free J7 pinout from Section 6.1 above; the corresponding open item is closed as not applicable, with a pointer to this document for the real (RS422-only, console-switchable) behavior on those pins.

