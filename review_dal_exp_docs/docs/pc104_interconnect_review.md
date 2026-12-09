# OBC-to-EXP PC/104 interconnect review

## Conclusion

**The OBC and DAL_EXP must not be connected in their present revisions.** The two H1/H2 pin maps are not compatible. The most serious conflict is on H2 pins 23/24: OBC drives protected 12 V (`+12V_PC104`) onto contacts that DAL_EXP uses as its 5 V bus input (`BUS_5V`). The DAL_EXP 5 V eFuse should reject this voltage, but the connection is still an incorrect interface and the EXP board will not receive its required 12 V or 5 V on the intended pins.

H1 also has an incompatible RS-422 pinout. The main SPI data path is compatible when the DAL_EXP SAMV71 is configured as an SPI client, but the proposed client-select assignment is not: PA31 is `SPI0_NPCS1`, whereas the SAMV71 accepts only `SPI0_NPCS0/NSS` as the hardware client-select input. The schematic already routes the valid `SPI0_NPCS0` alternative, PB2, to H1 pin 21.

## Evidence and review basis

| Board | Schematic evidence | Connector |
|---|---|---|
| OBC revision 1.0.4 | `DAL_OBC_V104.pdf`, sheet 8 `CONNECTOR_BUS` | H1/H2, `ESQ-126-14-G-D` |
| DAL_EXP revision 1.1.0 | `BEE-DAL_EXP_V1.1.pdf`, sheet 26 `CONNECTOR_INTERFACE` | H1/H2, `ESQ-126-14-G-D` |
| SAMV71 reference | Local `SAM-E70-S70-V70-V71-Family-Data-Sheet-DS60001527.pdf`, package pinout and sections 40.5/40.7.1 | PA31 = `SPI0_NPCS1`; PB2 = `SPI0_NPCS0` |

Directions below are relative to each board. `OUT` means the board drives the contact, `IN` means the board receives it, and `BIDIR` means a bidirectional physical layer or open-drain bus. The comparison assumes like-numbered contacts are connected. Mechanical stacking orientation must still be proven from PCB connector views.

## Interconnect overview

```mermaid
flowchart LR
  subgraph OBC["OBC H1/H2"]
    O_CAN["CAN 1/3<br/>BIDIR"]
    O_422["RS-422 9/11 RX<br/>13/15 TX"]
    O_SPI["SPI master<br/>21-27"]
    O_485["RS-485 37/38<br/>BIDIR"]
    O_232["RS-232 ch.2<br/>39 RX / 41 TX"]
    O_I2C["I2C + GPIO<br/>43-49"]
    O_PWR["H2: 12 V OUT 23/24<br/>5 V IN 25/26"]
  end

  subgraph EXP["DAL_EXP H1/H2"]
    E_CAN["CAN 1/3<br/>BIDIR"]
    E_422["RS-422 7/9 TX<br/>11/13 RX; links DNP"]
    E_SPI["SPI client<br/>NPCS0 = PB2 / pin 21<br/>PA31 / pin 22 is NPCS1"]
    E_485["RS-485 37/38<br/>BIDIR"]
    E_232["RS-232<br/>39 TX / 41 RX"]
    E_I2C["I2C + GPIO<br/>43-49"]
    E_PWR["H2: 12 V IN 21/22<br/>5 V IN 23/24"]
  end

  O_CAN <-->|"aligned"| E_CAN
  O_422 -->|"INCOMPATIBLE: shifted / wrong polarity"| E_422
  O_SPI -->|"data path aligned; use pin 21 NPCS0"| E_SPI
  O_485 <-->|"aligned; verify A/B convention"| E_485
  O_232 <-->|"complementary directions"| E_232
  O_I2C <-->|"data pair aligned; controls differ"| E_I2C
  O_PWR -->|"INCOMPATIBLE: 12 V to EXP 5 V input"| E_PWR

  classDef bad fill:#ffd8d8,stroke:#b00020,color:#5a0010,stroke-width:2px
  class O_422,E_422,O_PWR,E_PWR bad
```

## H1 signal comparison

| H1 pin | OBC signal / direction | DAL_EXP signal / direction | Result |
|---:|---|---|---|
| 1 | `PC104_CAN_L`, BIDIR | `CAN_L`, BIDIR | Match |
| 2 | `MPU_USBB_N`, BIDIR USB | NC | Unsupported on EXP; leave isolated |
| 3 | `PC104_CAN_H`, BIDIR | `CAN_H`, BIDIR | Match |
| 4 | `MPU_USBB_P`, BIDIR USB | NC | Unsupported on EXP; leave isolated |
| 7 | NC | `RS_422_2_PC104_TX_P`, OUT through R229 DNP | Mismatch |
| 9 | `RS_422_RX+`, IN | `RS_422_2_PC104_TX_N`, OUT through R230 DNP | Wrong polarity; DNP as drawn |
| 11 | `RS_422_RX-`, IN | `RS_422_2_PC104_RX_P`, IN through R231 DNP | Input-to-input and wrong polarity |
| 13 | `RS_422_TX+`, OUT | `RS_422_2_PC104_RX_N`, IN through R232 DNP | Wrong polarity |
| 15 | `RS_422_TX-`, OUT | NC | Missing return conductor |
| 19 | `PC104_RS232_1_RX`, IN | NC | OBC channel 1 unused |
| 20 | `PC104_RS232_1_TX`, OUT | NC | OBC channel 1 unused |
| 21 | `PC104_SPI_nCS0`, OUT | H1.21 → R233 0 Ω → `MCU_PC104_SPI0_CS1` → R326 22 Ω → U5 PB2, physical pin 26, `SPI0_NPCS0`; IN in client mode | **Valid client select**, despite off-by-one net naming |
| 22 | `PC104_SPI_nCS1`, OUT | H1.22 → R311 0 Ω → `MCU_PC104_SPI0_CS2` → R325 22 Ω → U5 PA31, physical pin 118, `SPI0_NPCS1`; unused by SPI in client mode | Not a valid hardware client select |
| 23 | `PC104_SPI_CLK`, OUT | PD22/`SPI0_SPCK`, IN in client mode | Match |
| 24 | `PC104_SPI_IRQ1`, IN | `MCU_PC104_SPI0_IRQ1`, MCU GPIO input | No driver |
| 25 | `PC104_SPI_MOSI`, OUT | PD21/`SPI0_MOSI`, IN in client mode | Match |
| 26 | `PC104_SPI_IRQ2`, IN | `MCU_PC104_SPI0_IRQ2`, MCU GPIO input | No driver |
| 27 | `PC104_SPI_MISO`, IN | PD20/`SPI0_MISO`, OUT in client mode | Match |
| 35 | NC | `RS422/RS485_B` | EXP-only optional/shared net; do not populate until defined |
| 36 | NC | `RS422/RS485_A` | EXP-only optional/shared net; do not populate until defined |
| 37 | `PC104_RS485_B`, BIDIR | `PC104_RS485_N`, BIDIR | Likely match if OBC B = EXP N; verify transceiver truth tables |
| 38 | `PC104_RS485_A`, BIDIR | `PC104_RS485_P`, BIDIR | Likely match if OBC A = EXP P; verify transceiver truth tables |
| 39 | `PC104_RS232_2_RX`, IN | `MCU_RS232_TX_OBC_RX`, OUT | Match |
| 41 | `PC104_RS232_2_TX`, OUT | `MCU_RS232_RX_OBC_TX`, IN | Match |
| 43 | `PC104_I2C_IRQ1`, OBC MCU input | `PC104_I2C_IRQ1`, EXP MCU input | Input-to-input; no interrupt source |
| 44 | `PC104_I2C_SDA`, open-drain BIDIR | `PC104_I2C_SDA`, PCA9508 B-side BIDIR | Electrical path aligned |
| 45 | `PC104_I2C_IRQ2`, OBC MCU input | NC | Missing EXP signal |
| 46 | `PC104_I2C_SCL`, open-drain bus; OBC intended master | `PC104_I2C_SCL`, PCA9508 B-side BIDIR | Physical path aligned; bus master/slave ownership undefined |
| 47 | `PC104_CAM_IRQ1`, OBC MCU input | `PC104_CAM1_EN`, camera-I2C-buffer enable/control | Electrically receivable but function/name mismatch |
| 49 | `PC104_CAM_IRQ2`, OBC MCU input | `PC104_CAM2_EN`, camera-I2C-buffer enable/control | Electrically receivable but function/name mismatch |

All other H1 contacts are NC on at least one board. Signal spelling also differs between OBC `IQR` labels in parts of its source material and the intended `IRQ`; this must be normalized in CAD, firmware, and the interface-control document.

### Direction assessment

- **SPI clock and data directions are compatible in client mode.** OBC drives SPCK and MOSI; DAL_EXP receives them and drives MISO. Set `SPI_MR.MSTR = 0` on the SAMV71.
- **`MCU_PC104_SPI0_CS1` can be used as the native client select.** Its complete EXP trace is H1 pin 21 → R233 0 Ω → `MCU_PC104_SPI0_CS1` → R326 22 Ω → U5 PB2, physical pin 26. The BOM lists both R233 and R326 as fitted. The package pinout assigns PB2 peripheral D as `SPI0_NPCS0`, and SPI client mode uses `NPCS0/NSS` as its select input. OBC H1 pin 21 supplies `PC104_SPI_nCS0`, so source and destination agree.
- **PA31 cannot be the native SPI client select.** H1 pin 22 reaches PA31, physical pin 118, through R311/R325 and the `MCU_PC104_SPI0_CS2` net. PA31 multiplexes as `SPI0_NPCS1`; the datasheet leaves `NPCS1-NPCS3` unused by SPI in client mode.
- H1 pin 22/PA31 may remain GPIO or be reserved, but configuring PA31 as `SPI0_NPCS1` will not select the client. Rename `CS1/CS2` nets to physical functions (`SPI0_NPCS0`/`SPI0_NPCS1`) to remove the present off-by-one ambiguity.
- **RS-422 is not usable.** The DAL_EXP pair is shifted by two contacts relative to OBC, has polarity/direction conflicts, and all four DAL_EXP series links R229-R232 are DNP.
- **RS-232 pins 39/41 are correctly crossed by function.** OBC TX reaches EXP RX and EXP TX reaches OBC RX.
- **I2C SDA/SCL can be electrically compatible**, but both firmware roles and the pull-up power domain must be controlled. The OBC B-side pull-ups use `+5V_PC104`; DAL_EXP powers its B-side from `5V_EXP`. Because H2 power is presently mismatched, this interface cannot be assumed powered or safe.
- **Interrupt/control contacts are not functionally compatible.** Pins 24, 26, and 43 connect receivers to receivers; pin 45 is absent on EXP; pins 47/49 are named as OBC interrupts but as EXP camera enables.

## H2 power and ground comparison

| H2 pins | OBC use / direction | DAL_EXP use / direction | Result |
|---:|---|---|---|
| 19, 20 | `+5V_AI`, switched OBC output | NC | No EXP load; isolate |
| 21, 22 | NC | `STX_12V`, 12 V input to EXP eFuse | EXP receives no 12 V |
| 23, 24 | `+12V_PC104`, OBC output from J7 through U25 | `BUS_5V`, 5 V input to EXP eFuse | **Release blocker: 12 V-to-5 V pin conflict** |
| 25, 26 | `+5V_PC104`, OBC operating-power input | NC | OBC receives no 5 V from EXP |
| 29-32 | GND on both | GND | Common return matches |
| 33, 34 | OBC NC | DAL_EXP GND | Harmless electrically, but not usable as guaranteed return contacts |
| 47-50 | GND on both | GND | Common return matches |
| 51, 52 | OBC NC | DAL_EXP GND | Harmless electrically, but not usable as guaranteed return contacts |

The EXP power-tree sheets confirm that `BUS_5V` is an input to the 5 V eFuse and `STX_12V` is an input to the 12 V eFuse. Therefore this is not merely a net-name difference.

## Mechanical and mating check

Both BOM/schematics identify H1 and H2 as Samtec `ESQ-126-14-G-D`, an elevated socket strip. Two socket connectors do not directly mate with one another; the system needs the correct square-post header/backplane and a controlled stack height. The present evidence does not include the mating part number, assembled-board orientation, or a pin-1-to-pin-1 drawing. A mirrored or rotated assembly could introduce further conflicts beyond the electrical table above.

## Issues

| ID | Severity | Issue | Required fix |
|---|---|---|---|
| PC104-001 | Release blocker | OBC H2 pins 23/24 output 12 V into DAL_EXP `BUS_5V`. | Select one controlled system pinout and move the EXP 5 V and 12 V rails or revise the OBC assignment. Add an independent keyed power connector if legacy compatibility is required. |
| PC104-002 | Release blocker | DAL_EXP requires 12 V on H2 pins 21/22, which are NC on OBC; OBC requires 5 V on pins 25/26, which are NC on EXP. | Define power source/consumer ownership and provide the required rails on matching contacts. Re-run connector current and fault analysis. |
| PC104-003 | High | DAL_EXP client mode is valid for SCK/MOSI/MISO, but PA31 is `SPI0_NPCS1`, not the required client input `SPI0_NPCS0/NSS`. | Use PB2/`SPI0_NPCS0` through H1 pin 21 as client select. Do not use PA31/H1 pin 22 as the SPI peripheral NSS input. Update net names and firmware pinmux. |
| PC104-004 | High | RS-422 pins, directions, and polarities do not align; EXP links R229-R232 are DNP. | Remap EXP to OBC pins 9/11 RX and 13/15 TX with complementary directions and verified polarity, then define link population and termination. |
| PC104-005 | High | SPI IRQ1/IRQ2 and I2C IRQ1 connect MCU inputs on both boards; I2C IRQ2 is absent on EXP. | Assign each interrupt a single open-drain or push-pull source and one receiver; add pull-ups and polarity/reset-state requirements. |
| PC104-006 | High | OBC `CAM_IRQ1/2` contacts connect to EXP `CAM1_EN/2_EN`. | Decide whether these contacts are OBC-to-EXP controls or EXP-to-OBC status/interrupts and rename/redesign both ends consistently. |
| PC104-007 | Medium | I2C bus ownership and the 5 V pull-up supply are not defined across the two boards. | Specify master/slave addresses, power-off behavior, pull-up ownership, bus capacitance, and recovery sequencing. |
| PC104-008 | Medium | RS-485 A/B versus P/N convention and termination/bias across both boards are not proven here. | Verify transceiver pin truth tables and permit termination at only the intended bus ends. |
| PC104-009 | High | Exact mating connector, stack height, pin-1 orientation, and board-to-board mapping are absent. | Add mating P/N and a mechanical ICD drawing with connector views from both boards. Perform continuity inspection on the first article. |

## Recommendations and verification

1. Freeze a single PC/104 interface-control table before either schematic is updated. Include source board, destination board, voltage, direction, reset state, and permissible unpowered behavior for every contact.
2. Correct H2 first. Do not perform a powered stack test on the current revisions.
3. Configure DAL_EXP SPI0 as a client and select peripheral function `SPI0_NPCS0` on PB2. Keep PA31 out of the SPI peripheral function unless host mode is intentionally required.
4. Run ERC using explicit input/output/open-drain pin types at both hierarchical boundaries. Net names alone did not expose these conflicts.
5. With both boards unpowered, continuity-test every used H1/H2 pin and confirm no rail-to-rail connection. Then use current-limited bench supplies to validate 5 V and 12 V independently before fitting both boards.
6. Capture oscilloscope evidence for power sequencing, I2C pull-up levels, RS-485 idle bias, and all remaining cross-board push-pull signals.

Status: **Open — incompatible pinout; hardware correction required before connection.**
