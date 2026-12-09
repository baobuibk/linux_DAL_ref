# Sheet 08 — CONNECTOR_BUS.SchDoc — Review

| Item | Value |
|---|---|
| Sheet | 8 of 34 |
| SchDoc | `CONNECTOR_BUS.SchDoc` |
| Document No. | 8 |
| Revision | 1.0.4 (07/07/2026) |
| Source | `02_Sche_PDF/DAL_OBC_V104.pdf`, page 8 |
| Blocks | `PC104` — H1 (signals), H2 (power/ground), U43 I²C bus buffer |

## 1. Components on this sheet

| Ref | Part / value | BOM status | Function |
|---|---|---|---|
| H1 | Samtec `ESQ-126-14-G-D`, 2×26 = 52 contacts | Fitted | PC/104-style backplane connector — signals |
| H2 | Samtec `ESQ-126-14-G-D`, 2×26 = 52 contacts | Fitted | PC/104-style backplane connector — power/ground |
| U43 | NXP `PCA9508DP,118` | Fitted | Hot-swappable I²C bus buffer/repeater (3.3 V ↔ 5 V PC104 segment) |
| R510, R511 | 4.7 k | Fitted | I²C pull-ups on U43 B-side to `+5V_PC104` |
| R512, R513 | 4.7 k | **DNP** | Optional I²C pull-ups on U43 A-side to `+3.3V` (local bus pull-ups live on sheet 9: R1/R2) |
| R514, R515 | 22 R | Fitted | Series damping on `PC104_I2C_SCL` / `PC104_I2C_SDA` |
| R516 | 10 k | Fitted | Pulldown on `PC104_I2C_EN` (buffer disabled by default) |
| C297 | 0.1 µF/10 V | Fitted | Decoupling on `+5V_PC104` (U43 VCCB) |
| C298 | 0.1 µF/10 V | Fitted | Decoupling on `+3.3V` (U43 VCCA) |

## 2. IC pin-function check vs datasheet — U43 PCA9508DP

Datasheet function names per NXP PCA9508 (hot-swappable I²C/SMBus bus extender). Pin numbering read from the schematic symbol.

| Pin | Datasheet name | Wired to | Matches intent? |
|---|---|---|---|
| 1 | VCCA (low-side supply) | `+3.3V` | Yes — A-side is the local 3.3 V MCU bus |
| 2 | SCLA | `SAM7_FLEX1_I2C_SCL` (MCU FLEXCOM1) | Yes |
| 3 | SDAA | `SAM7_FLEX1_I2C_SDA` (MCU FLEXCOM1) | Yes |
| 4 | GND | GND | Yes |
| 5 | EN | `PC104_I2C_EN` (MCU PD28), R516 10 k pulldown | Yes — buffer defaults OFF until firmware enables it |
| 6 | SDAB | R515 22 R → `PC104_I2C_SDA` → H1 pin 44 | Yes |
| 7 | SCLB | R514 22 R → `PC104_I2C_SCL` → H1 pin 46 | Yes |
| 8 | VCCB (high-side supply) | `+5V_PC104` | Yes — B-side rides the backplane 5 V |

Bus-side pull-ups R510/R511 (4.7 k to `+5V_PC104`) are present as the PCA9508 requires; A-side pull-ups are DNP because the local bus is already pulled up on sheet 9 (R1/R2, 4.7 k to `VDD_3V3`). Consistent, not a defect.

## 3. SAMA7G54 (MCU) pins reaching this sheet

All are routed via sheet 11 (PIO distribution). Direction is relative to the MCU.

| Ball | PIO | Peripheral function | Net on this sheet | H1 pin | Direction |
|---|---|---|---|---:|---|
| R14 | PA30 | FLEXCOM6_nCS1 | `PC104_SPI_nCS1` | 22 | **Out** |
| W20 | PA31 | FLEXCOM6_SPCK | `PC104_SPI_CLK` | 23 | **Out** |
| U18 | PB0 | FLEXCOM6_nCS0 | `PC104_SPI_nCS0` | 21 | **Out** |
| W21 | PB1 | FLEXCOM6_MISO | `PC104_SPI_MISO` | 27 | **In** |
| T21 | PB2 | FLEXCOM6_MOSI | `PC104_SPI_MOSI` | 25 | **Out** |
| K8 | PC6 | GPIO | `PC104_I2C_IQR1` | 43 | **In** (interrupt) |
| J8 | PC7 | GPIO | `PC104_SPI_IQR1` | 24 | **In** (interrupt) |
| E4 | PC21 | GPIO | `PC104_I2C_IQR2` | 45 | **In** (interrupt) |
| G2 | PC9 | FLEXCOM1 TWD/SDA | `SAM7_FLEX1_I2C_SDA` → U43 → `PC104_I2C_SDA` | 44 | **Bidirectional** |
| M10 | PC10 | FLEXCOM1 TWCK/SCL | `SAM7_FLEX1_I2C_SCL` → U43 → `PC104_I2C_SCL` | 46 | **Out** (clock master) |
| A16 | PD5 | GPIO | `PC104_CAM_IQR1` | 47 | **In** (interrupt) |
| G12 | PD6 | GPIO | `PC104_CAM_IQR2` | 49 | **In** (interrupt) |
| M12 | PD10 | GPIO | `PC104_SPI_IQR2` | 26 | **In** (interrupt) |
| J12 | PD28 | GPIO | `PC104_I2C_EN` → U43 EN | — | **Out** (enable) |

Signals reaching H1 from other on-board devices (not MCU balls directly): `PC104_CAN_H/L` (from CAN PHYs, sheet 21), `RS_422_RX±/TX±` (sheets 7/23), `PC104_RS232_1/2_RX/TX` (sheet 24), `PC104_RS485_A/B` (sheet 22), `MPU_USBB_N/P` (sheet 10 USB HS port B).

> Schematic net spelling is `IQR` (not `IRQ`) on all six interrupt nets — reproduced verbatim. See GM-06 in `GPIO_Mapping_Review.md`.

## 4. Connectors

### 4.1 H1 — PC104 signal connector (52 contacts)

| Pin | Net | Direction | Pin | Net | Direction |
|---:|---|---|---:|---|---|
| 1 | `PC104_CAN_L` | Bidir | 2 | `MPU_USBB_N` | Bidir |
| 3 | `PC104_CAN_H` | Bidir | 4 | `MPU_USBB_P` | Bidir |
| 5 | NC | — | 6 | NC | — |
| 7 | NC | — | 8 | NC | — |
| 9 | `RS_422_RX+` | In | 10 | NC | — |
| 11 | `RS_422_RX-` | In | 12 | NC | — |
| 13 | `RS_422_TX+` | Out | 14 | NC | — |
| 15 | `RS_422_TX-` | Out | 16 | NC | — |
| 17 | NC | — | 18 | NC | — |
| 19 | `PC104_RS232_1_RX` | In | 20 | `PC104_RS232_1_TX` | Out |
| 21 | `PC104_SPI_nCS0` | Out | 22 | `PC104_SPI_nCS1` | Out |
| 23 | `PC104_SPI_CLK` | Out | 24 | `PC104_SPI_IQR1` | In |
| 25 | `PC104_SPI_MOSI` | Out | 26 | `PC104_SPI_IQR2` | In |
| 27 | `PC104_SPI_MISO` | In | 28 | NC | — |
| 29-36 | NC | — | 30-36 (even) | NC | — |
| 37 | `PC104_RS485_B` | Bidir | 38 | `PC104_RS485_A` | Bidir |
| 39 | `PC104_RS232_2_RX` | In | 40 | NC | — |
| 41 | `PC104_RS232_2_TX` | Out | 42 | NC | — |
| 43 | `PC104_I2C_IQR1` | In | 44 | `PC104_I2C_SDA` | Bidir |
| 45 | `PC104_I2C_IQR2` | In | 46 | `PC104_I2C_SCL` | Out |
| 47 | `PC104_CAM_IQR1` | In | 48 | NC | — |
| 49 | `PC104_CAM_IQR2` | In | 50 | NC | — |
| 51 | NC | — | 52 | NC | — |

### 4.2 H2 — PC104 power connector (52 contacts)

| Pins | Net | Direction |
|---|---|---|
| 1-18 | NC | — |
| 19, 20 | `+5V_AI` | **Power out** (switched by U34, firmware-gated via PA15) |
| 21, 22 | NC | — |
| 23, 24 | `+12V_PC104` | **Power out** (12 V from J7 via U25 eFuse) |
| 25, 26 | `+5V_PC104` | **Power in** — this is the board's operating 5 V source |
| 27, 28 | NC | — |
| 29, 31, 47, 49 | GND | Ground (left column) |
| 30, 32, 48, 50 | GND | Ground (right column) |
| 33-46 | NC | — |
| 51, 52 | NC | — |

> **Verified correction:** only 8 of the 22 contacts in the nominal 29-50 span are tied to the ground bus (29/31/47/49 and 30/32/48/50). Pins 33-46 are unconnected pin stubs. An earlier revision of `hardware_architecture.md` stated all of 29-50 were GND; that was wrong and has been corrected there.

**Mating connector:** the BOM specifies **no mating part** (board-side only). Confirmed from the Samtec catalogue: `ESQ-126-14-G-D` is a 0.100" pitch **elevated socket strip**, double row, 26 positions per row, with .025" (0.635 mm) square tails, explicitly offered for PC/104 applications. It therefore mates with any 0.100" pitch **square-post (.025") header** — the Samtec TSW/HTSW terminal-strip family is the catalogue counterpart. **Exact mating P/N not verified** and not in the BOM; the required stack height must be chosen to match the ESQ elevated body.

## 5. Findings / observations

| ID | Observation |
|---|---|
| S08-01 | The board's operating 5 V arrives **into** H2 pins 25/26; only 12 V is passed outward. Supplying 12 V alone at J7 will not power the board. Carried as the top item in `power_supply_review.md`. |
| S08-02 | Two CAN transceivers (U21/U22, sheet 21) share the single `PC104_CAN_H/L` pair on H1 pins 1/3. Open item HW-02. |
| S08-03 | The PC104 I²C segment is disabled at power-up (R516 pulldown on `PC104_I2C_EN`); firmware must assert PD28 before any backplane I²C traffic. Worth stating in the software ICD. |
| S08-04 | Interrupt nets are spelled `IQR` throughout. Normalise across schematic, PCB, workbook and firmware in one controlled change (GM-06). |
| S08-05 | 14 contacts per connector in the 33-46 span are unused, and H1 has large unused blocks (5-8, 17-18, 29-36, 50-52). If backplane growth is expected, reserving/labelling them now is cheaper than a connector change later. |
