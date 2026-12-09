# OBC (BEE-DAL) Hardware Architecture

| Item | Value |
|---|---|
| Project | BEE-DAL |
| Subsystem | OBC / IFB Interface Board |
| Schematic | `02_Sche_PDF/DAL_OBC_V104.pdf`, revision 1.0.4, 34 sheets, dated 2026-07-07 |
| BOM | `03_BOM/DAL_OBC_V10_final.xlsx` |
| Architecture review | `hardware_architecture_review.md` |
| Verification date | 2026-09-07 |
| Last content update | 2026-09-07 - added dedicated Interface & Buffer ICs section; corrected H2 ground-pin count and J8/J12 pin 11 (see revision note in Section 6) |

This document is a verified architectural description of the released schematic PDF and BOM. Electrical connectivity and pin names come from the schematic. Population status, quantities, and manufacturer part numbers come from the BOM. Items located below the BOM's `DNP List` heading are treated as not populated, although the BOM should make that status explicit for every such row.

## 1. System overview

The board is an OBC/interface board centered on a Microchip SAMA7G54 application processor and an AMD/Xilinx XC7A35T Artix-7 FPGA. The SAMA7G54 handles memory, storage, supervisory functions, communications, cameras, and backplane interfaces. The FPGA supplies deterministic parallel outputs for two external transducer/shift-register chains and also exposes debug GPIO and UART. Between the two processing domains and the outside world sits a layer of dedicated interface and buffer ICs - protocol transceivers, bus switches/level shifters, I2C buffers, USB/MIPI switches, and ESD protection - detailed in Section 5.

The two principal external interfaces are:

- J7, a 9-contact input connector carrying 12 V, a dedicated RS422 differential pair (TX+/TX-/RX+/RX-), and a select signal (`CONN_IN_SEL`) that switches whether that RS422 pair carries the board's RS422 UART traffic or the SAMA7 debug console — see `serial_interfaces_review.md`. **Correction (2026-09-08): J7 carries no USB signals** — an earlier pass mis-read this connector as USB/RS422 dual-use; re-verified against the schematic at high resolution.
- H1/H2, two 2x26 Samtec connectors collectively called `PC104`. H1 carries communications and logic signals. H2 carries 12 V, the board's required 5 V backplane input, the switched 5 V AI output, and ground.

Important power-system constraint: the board does not contain a 12 V-to-5 V converter. J7 12 V is protected and forwarded to `+12V_PC104`; it does not create `+5V_MASTER`. The operating rails originate from `+5V_PC104` on H2 pins 25 and 26.

## 2. Functional block diagram

```mermaid
flowchart LR
    J7["J7 CONN IN\n12 V + RS422 (console-switchable)"]
    PC104["H1/H2 PC104\nsignals + 5 V/12 V"]

    subgraph CPU["SAMA7G54 processing domain"]
        MPU["U3 SAMA7G54"]
        DDR["U4 DDR3L\n8 Gbit, 512M x16"]
        EMMC["U5 eMMC\n16 GB"]
        SD["J1 microSD"]
        RTC["U15 RTC + BT1 backup cell"]
        SUP["U16 watchdog\nU9 BME688\nU12 temperature\n4-channel NTC AFE"]
        PMON["U2/U6 PAC1934\n8 monitored rails"]
    end

    subgraph IFACE["Interface & buffer ICs (Section 5)"]
        CAN["U21/U22 CAN PHYs\nshared PC104 CAN pair"]
        RS485["U28 RS485 PHY"]
        RS422["U23 RS422 PHY"]
        RS232["U35 dual RS232 PHY"]
        I2C["U38/U39/U43 I2C buffers"]
        CONSOLE["U19 UART mux\nJ3 USB + J4 UART console"]
        USBSW["U32 USB 2.0 1:4 switch"]
        USBPWR["U10/U20/U40 port power switches"]
        MIPIBUF["U36 MIPI buffer"]
        MIPISW["U37 MIPI 1:2 switch"]
        CFGMUX["U13/U14 config-SPI bus switch"]
        XLATE["U26/U27/U31 level translators"]
        ESD["U7/U8 + D6/D7/D8/D13/D14 ESD arrays"]
    end

    subgraph CAM["Camera connectors"]
        USBCONN["J5/J6/J14/J15\nUSB cameras"]
        MIPICONN["J16/J17\nMIPI cameras"]
    end

    subgraph FPGA["Artix-7 domain"]
        FPGAIC["U11 XC7A35T"]
        FLASH["U18 128-Mbit SPI NOR"]
        EEPROM["U17 configuration EEPROM"]
        OUT["J8/J12 parallel outputs"]
        FDBG["J2 JTAG\nJ9/J11/J20 GPIO\nJ10 UART"]
    end

    J7 <--> RS422
    J7 --> PC104
    PC104 <--> CAN
    PC104 <--> RS485
    PC104 <--> RS232
    PC104 <--> I2C
    PC104 <--> MPU
    PC104 --> CPU

    MPU --- DDR
    MPU --- EMMC
    MPU --- SD
    MPU --- RTC
    MPU --- SUP
    MPU --- PMON
    MPU <--> CAN
    MPU <--> RS485
    MPU <--> RS422
    MPU <--> RS232
    MPU <--> I2C
    MPU <--> CONSOLE
    MPU <--> USBSW
    USBSW --> USBPWR --> USBCONN
    MPU --> MIPIBUF --> MIPISW --> MIPICONN
    MPU <--> I2C <--> MIPICONN
    ESD -.-> USBCONN
    ESD -.-> CONSOLE
    MPU <--> FPGAIC
    MPU <--> CFGMUX
    FPGAIC <--> CFGMUX
    CFGMUX <--> FLASH
    CFGMUX <--> EEPROM
    FPGAIC --> XLATE --> OUT
    FPGAIC --- FDBG
```

The SPI NOR and EEPROM are FPGA configuration memories. The SAMA7G54 can access them through U13/U14 for programming, but they are not dedicated SAMA7 boot memories.

## 3. Power architecture

### 3.1 Power tree

```mermaid
flowchart RL
    J7_12["J7 pins 1/2\n+12V_CONN_IN"] --> U25["U25 12 V eFuse"] --> V12["+12V_PC104\nH2 pins 23/24"]

    H2_5["H2 pins 25/26\n+5V_PC104"] --> U33["U33 master eFuse"] --> MASTER["+5V_MASTER"]

    MASTER --> U24["U24 SAMA7 eFuse"] --> SAMA_E["+5V_SAMA7_eFUSE"] --> R81["R81 10 mOhm shunt"] --> SAMA5["+5V_SAMA7"]
    SAMA5 --> VR1["VR1 LM1117-3.3"] --> SAMA33["+3.3V_SAMA7"]
    SAMA5 --> VR2["VR2 LM1117-3.3"] --> SENSE33["+3.3V_SENSE"] --> R103["R103 10 mOhm shunt"] --> PERIPH33["+3.3V"]
    SAMA5 --> PMIC["U1 MCP16502"] --> CPU_RAILS["VDD_3V3\nVDD_1V35\nVDD_1V15_OUT3\nVDD_1V15_OUT4\nVLDO1"]

    MASTER --> U34["U34 AI eFuse"] --> AI_E["+5V_AI_eFUSE"] --> R105["R105 10 mOhm shunt"] --> AI5["+5V_AI\nH2 pins 19/20"]

    MASTER --> U30["U30 FPGA eFuse"] --> FPGA_E["+5V_FPGA_eFUSE"] --> R83["R83 10 mOhm shunt"] --> FPGA5["+5V_FPGA"]
    FPGA5 --> LTC["IC1 LTC3569"] --> FPGA33["+3.3V_FPGA_IO"]
    LTC --> FPGA18["+1.8V_FPGA"]
    LTC --> FPGA10["+1V_FPGA"]

    PERIPH33 --> U44["U44 TLV75518"] --> V18["+1.8V MIPI-switch rail"]
```

### 3.2 Rail summary

| Rail | Source and protection | Principal consumers / destination |
|---|---|---|
| `+12V_CONN_IN` | J7 pins 1/2 | Input to U25 only |
| `+12V_PC104` | U25 eFuse output | H2 pins 23/24; not converted to 5 V on this board |
| `+5V_PC104` | H2 pins 25/26 | Input to U33 master eFuse |
| `+5V_MASTER` | U33 output | Source for SAMA7, FPGA, and AI branches |
| `+5V_SAMA7_eFUSE` | U24 output | Upstream side of R81 |
| `+5V_SAMA7` | R81 output | U1, VR1, VR2, USB and MIPI port power switches, other 5 V loads |
| `+3.3V_SAMA7` | VR1 output | 3.3 V SAMA7-side peripherals and interface logic |
| `+3.3V_SENSE` | VR2 output | Upstream side of R103 |
| `+3.3V` | R103 output | General sensors and peripherals |
| `VDD_3V3` | U1 OUT1 | SAMA7 3.3 V domains |
| `VDD_1V35` | U1 OUT2 | DDR3L supply |
| `VDD_1V15_OUT3` | U1 OUT3 | SAMA7 core rail |
| `VDD_1V15_OUT4` | U1 OUT4 | SAMA7 CPU rail; schematic notes DVFS use at 1.15/1.25 V |
| `VLDO1` | U1 LDO1 | 1.8 V backup/auxiliary rail; LDO2 is off by default |
| `+5V_AI_eFUSE` | U34 output | Upstream side of R105 |
| `+5V_AI` | R105 output | H2 pins 19/20, intended AI-board supply |
| `+5V_FPGA_eFUSE` | U30 output | Upstream side of R83 |
| `+5V_FPGA` | R83 output | IC1 LTC3569 input |
| `+3.3V_FPGA_IO` | IC1 SW1 | XC7A35T VCCO banks, FPGA configuration devices, level translators |
| `+1.8V_FPGA` | IC1 SW2 | XC7A35T VCCAUX, VCCBATT, and VCCADC through FB1 |
| `+1V_FPGA` | IC1 SW3 | XC7A35T VCCINT and VCCBRAM |

### 3.3 Monitoring and protection

- U6 (PAC1934) measures the four 10 mOhm shunts on `+5V_SAMA7`, `+5V_FPGA`, `+3.3V`, and `+5V_AI`.
- U2 (PAC1934) measures four 10 mOhm shunts on the SAMA7 PMIC outputs: 3.3 V, DDR 1.35 V, core 1.15 V, and CPU 1.15/1.25 V.
- The schematic shows no 12 V current-sense shunt despite the title on sheet 6.
- U25, U33, U24, U34, and U30 are TPS259470A eFuses. Schematic annotations state approximately 0.91 V/ms slew and 2.08 A current limit. The 12 V sheet states a 13.2 V overvoltage threshold; the 5 V sheets state 5.44 V. The resistor values and calculations need reconciliation as recorded in the review document.

## 4. Main components

Population status below follows the BOM.

| Reference | Manufacturer part number | Status | Function |
|---|---|---|---|
| U3 | Microchip SAMA7G54-V/4HB | Fitted | Main Cortex-A7 application processor |
| U4 | ISSI IS43TR16512BL-125KBLI | Fitted | 8-Gbit DDR3L, organized 512M x16 |
| U5 | Micron MTFC16GAKAEDQ-AIT TR | Fitted | 16-GB eMMC |
| U11 | AMD XC7A35T-1FTG256C | Fitted | Artix-7 FPGA |
| U1 | Microchip MCP16502TAB-E/S8B | Fitted | SAMA7 multi-output PMIC |
| IC1 | Analog Devices LTC3569EUDC#TRPBF | Fitted | FPGA triple-output switching regulator |
| U18 | Infineon S25FL128LAGMFI010 | Fitted | 128-Mbit FPGA configuration SPI NOR |
| U17 | CAT93C46BHU4I-GT3 | Fitted | FPGA configuration EEPROM |
| U2, U6 | Microchip PAC1934T-I/JQ | Fitted | Four-channel voltage/current monitors |
| U24, U25, U30, U33, U34 | TI TPS259470ARPWR | Fitted | Branch eFuses / electronic circuit breakers |
| VR1, VR2 | TI LM1117MP-3.3/NOPB | Fitted | SAMA7-side and sensor-side 3.3 V LDOs |
| U44 | TI TLV75518PDBVR | Fitted | 1.8 V LDO for the MIPI switch/buffer domain |
| U15, BT1 | RV-3129-C3; Keystone 3035 | Fitted | Battery-backed real-time clock |
| U9 | Bosch BME688 | Fitted | Gas, humidity, pressure, and temperature sensor |
| U12 | Microchip TC1047AVNBTR | Fitted | Board temperature sensor |
| U41, U42 | TI OPA2340UA | Fitted | Four NTC buffer channels total (see Section 5.5) |
| U16 | TI TPL5010DDCR | Fitted | External watchdog |
| U29 | AS3004204-0108X0PSAY | DNP | Optional 4-Mbit MRAM |
| X1 | SiTime SIT8924BA-11-33E-100.000000 | Fitted | 100 MHz FPGA clock oscillator |
| Y1 | NDK NX2012SA-32.768K-STD-MUB-1 | Fitted | SAMA7 32.768 kHz crystal |
| Y3 | Abracon ABM8G-24.000MHZ-18-D2Y-T | Fitted | SAMA7 24 MHz crystal |
| Y2, Y4 | Optional oscillator footprints | DNP | Alternate clock-source options |

The interface/buffer/transceiver ICs that sit between these main components and the outside world (U21, U22, U28, U23, U35, U13, U14, U19, U26, U27, U31, U38, U39, U43, U32, U36, U37, U10, U20, U40, U7, U8, and the USBLC6-2SC6 diode arrays) are broken out separately in Section 5, grouped by interface domain rather than by BOM order.

## 5. Interface & buffer ICs

This section groups every IC whose job is to bridge, protect, switch, or condition a signal between two domains (SAMA7 <-> FPGA, board <-> backplane, board <-> camera/sensor, board <-> external comms) - as distinct from the "main" processing, memory, and power-conversion ICs in Section 4.

### 5.1 Protocol transceivers (external comms PHYs)

| Reference | Part | Interface | Notes |
|---|---|---|---|
| U21, U22 | TI SN65HVD230DR (x2) | CAN | 3.3 V CAN PHYs. **Both transceivers are wired to the same physical `PC104_CAN_H`/`PC104_CAN_L` pair** (H1 pins 1/3) - see review finding HW-02; do not drive both controllers independently until this parallel topology is accepted and an operating rule is defined. |
| U28 | Maxim/ADI MAX3485CSA+T | RS485 | Half-duplex driver/receiver to `PC104_RS485_A/B` (H1 pins 37/38). |
| U23 | Analog Devices LTC2865HMSE#TRPBF | RS422 | Full-duplex RS422 link; the differential pair is bussed (same net) across J7 (pins 6-9) and H1 (pins 9-15), and the logic-side data is time-shared by a mux (U19) between the dedicated RS422 UART (FLEXCOM10) and the SAMA7 debug console (FLEXCOM3) — full detail in `serial_interfaces_review.md`. RS485 (U28) is a separate, independent circuit that only reaches H1, not J7. |
| U35 | TI SN65C3232PWR | RS232 (x2 channel) | Dual driver/receiver serving both PC104 RS232 channels (H1 pins 19/20 and 39/41). |

### 5.2 Bus switches, multiplexers, and level shifters

| Reference | Part | Interface | Notes |
|---|---|---|---|
| U13, U14 | TI SN3257QPWRQ1 | Shared config-SPI bus switch | Arbitrates whether SAMA7 (via FLEXCOM5/PA26-29) or the FPGA masters the SPI bus to the shared U17 EEPROM / U18 flash. |
| U19 | TI SN74LV4052APWR | UART console mux | Dual 4:1 analog mux selecting the RS422 vs. local-console signal source presented to the SAMA7 debug UART (FLEXCOM3). |
| U26, U27, U31 | TI SN74AXCH8T245PWR (x3) | 3.3 V <-> 3.3 V_FPGA_IO level translation | Buffer the FPGA's parallel output bus (`FPGA_D0-D7`, `RCLK`, `SRCLK`) out to connectors J8/J12 for the external transducer/shift-register array, and buffer parts of the SAMA7<->FPGA link. J8 is driven by U26 (+ two lines from U27); J12 is driven by U31 (+ two lines from U27). |
| U38, U39, U43 | NXP PCA9508DP,118 (x3) | I2C buffering | Hot-swappable I2C bus buffers isolating the MIPI camera 1 (U38) and camera 2 (U39) I2C segments, and the PC104 I2C bridge (U43), from the SAMA7's local I2C bus. |

### 5.3 USB / MIPI switching and port power

| Reference | Part | Interface | Notes |
|---|---|---|---|
| U32 | onsemi FSUSB74MPX | USB 2.0 1:4 switch | Routes the SAMA7's single USB host port to one of the four USB camera connectors (J5/J6/J14/J15). |
| U36 | Diodes Inc. PI2MEQX2503XEAEX | MIPI signal buffer/redriver | Signal-integrity buffer ahead of the MIPI-CSI switch. |
| U37 | Diodes Inc. PI3WVR626XEBEX | MIPI 1:2 switch | Routes the SAMA7's MIPI-CSI interface to camera port J16 or J17. |
| U10, U20, U40 | Microchip MIC2026-1YM (x3) | Switched port power | U10/U20 together switch and fault-monitor 5 V to the four USB camera ports; U40 switches and fault-monitors 5 V to the two MIPI camera ports. Each output has an associated `_nFAULT` flag read back by the SAMA7. |

### 5.4 ESD / surge protection

| Reference | Part | Interface | Notes |
|---|---|---|---|
| U7, U8 | Nexperia IP4220CZ6F (x2) | USB ESD array | Protect the USB host/device lines feeding the camera-switch and debug-console paths. |
| D6, D7, D8, D13, D14 | USBLC6-2SC6 (x5) | USB ESD diode arrays | One per external USB-facing port: four USB camera connectors plus the USB debug console. |

### 5.5 Analog signal conditioning

| Reference | Part | Interface | Notes |
|---|---|---|---|
| U41, U42 | TI OPA2340UA (dual op-amp, x2 = 4 channels) | NTC analog front end | Buffer the four external NTC thermistor inputs (J18) into the SAMA7's ADC as `ADC_TEMP1`-`ADC_TEMP4`. |

## 6. Connector inventory

**Revision note (2026-09-07):** two entries in the pinout tables below (Section 7.3 H2, Section 7.8 J8/J12) have been corrected after re-inspecting the schematic at high resolution. H2 pins 29-50 were previously stated as all-GND (22 contacts); only 8 of those 22 pins are actually tied to the ground bus (29, 31, 47, 49 / 30, 32, 48, 50) - the rest are unconnected pin stubs. J8/J12 pin 11 was previously stated as GND; it is unconnected (only the M1/M2 shield tabs are grounded on those connectors).

| Reference | Part / form | Contacts | BOM status | Function |
|---|---|---:|---|---|
| J1 | Molex 1051620001 | microSD | Fitted | Removable storage |
| J2 | 1x8 header | 8 | DNP section | FPGA JTAG |
| J3 | Molex 0473460001 | 5 + shield | Fitted | USB debug console |
| J4 | Molex 0532610471 | 4 | Fitted | SAMA7 UART console |
| J5, J6, J14, J15 | Molex 0532610671 | 6 each | Fitted | USB camera ports 1-4 |
| J7 | Molex 5090500991 | 9 | Fitted | 12 V, RS422 (console-switchable), and select input |
| J8, J12 | Molex 0532611171 | 11 each | Fitted | FPGA parallel outputs 1 and 2 |
| J9, J11, J20 | 1x4 header | 4 each | DNP section | FPGA GPIO breakouts |
| J10 | Molex 0532610471 | 4 | Fitted | FPGA UART console |
| J13 | 1x8 pad/header | 8 | DNP section | SAMA7 JTAG/SWD |
| J16, J17 | Molex 0532611171 | 11 each | Fitted | MIPI camera ports 1 and 2 |
| J18 | Molex 5040500891 | 8 | Fitted | Four external NTC channels |
| H1, H2 | Samtec ESQ-126-14-G-D | 52 each | Fitted | PC104 signal and power interface |

For Molex wire connectors, `M1` and `M2` are shield/mechanical pads connected to ground; they are not numbered signal contacts.

## 7. Connector pinouts

### 7.1 J7 - CONN IN

**Correction (2026-09-08):** re-verified against sheet 7 at high resolution. Pins 6-9 carry RS422 only — there is no USB signal on this connector (an earlier pass mis-read this). Pin 5 is `CONN_IN_SEL` only. Full switching-logic detail (what `CONN_IN_SEL` actually does) is in `serial_interfaces_review.md` Section 3.3.

| Pin | Schematic signal / description |
|---:|---|
| 1 | `VIN_12V` / net `+12V_CONN_IN` |
| 2 | `VIN_12V` / net `+12V_CONN_IN` |
| 3 | GND |
| 4 | GND |
| 5 | `CONN_IN_SEL` - drives an NPN inverter (Q6) whose output, `RS422_CONSOLE_SEL`, selects (via mux U19 on sheet 17) whether pins 6-9 carry the dedicated RS422 UART (FLEXCOM10) or the SAMA7 debug console (FLEXCOM3) |
| 6 | `RS_422_TX+` |
| 7 | `RS_422_TX-` |
| 8 | `RS_422_RX+` (via jumper SB3 - population ambiguous, see `serial_interfaces_review.md` SI-02) |
| 9 | `RS_422_RX-` (via jumper SB2 - population ambiguous, see `serial_interfaces_review.md` SI-02) |
| M1, M2 | GND shield/mechanical pads |

### 7.2 H1 - PC104 signal connector

| Pin | Signal | Pin | Signal |
|---:|---|---:|---|
| 1 | `PC104_CAN_L` | 2 | `MPU_USBB_N` |
| 3 | `PC104_CAN_H` | 4 | `MPU_USBB_P` |
| 5 | NC | 6 | NC |
| 7 | NC | 8 | NC |
| 9 | `RS_422_RX+` | 10 | NC |
| 11 | `RS_422_RX-` | 12 | NC |
| 13 | `RS_422_TX+` | 14 | NC |
| 15 | `RS_422_TX-` | 16 | NC |
| 17 | NC | 18 | NC |
| 19 | `PC104_RS232_1_RX` | 20 | `PC104_RS232_1_TX` |
| 21 | `PC104_SPI_nCS0` | 22 | `PC104_SPI_nCS1` |
| 23 | `PC104_SPI_CLK` | 24 | `PC104_SPI_IRQ1` |
| 25 | `PC104_SPI_MOSI` | 26 | `PC104_SPI_IRQ2` |
| 27 | `PC104_SPI_MISO` | 28 | NC |
| 29 | NC | 30 | NC |
| 31 | NC | 32 | NC |
| 33 | NC | 34 | NC |
| 35 | NC | 36 | NC |
| 37 | `PC104_RS485_B` | 38 | `PC104_RS485_A` |
| 39 | `PC104_RS232_2_RX` | 40 | NC |
| 41 | `PC104_RS232_2_TX` | 42 | NC |
| 43 | `PC104_I2C_IRQ1` | 44 | `PC104_I2C_SDA` |
| 45 | `PC104_I2C_IRQ2` | 46 | `PC104_I2C_SCL` |
| 47 | `PC104_CAM_IRQ1` | 48 | NC |
| 49 | `PC104_CAM_IRQ2` | 50 | NC |
| 51 | NC | 52 | NC |

Note: the schematic itself spells these interrupt nets `IQR` rather than `IRQ` (e.g. `PC104_SPI_IQR1`); this is almost certainly a schematic typo, reproduced here as `IRQ` for readability but tracked verbatim (as `IQR`) in `GPIO_Mapping.xlsx`. Resolve and standardize the spelling in one direction across schematic, PCB, and documentation before release.

### 7.3 H2 - PC104 power connector

| Pins | Signal | Direction / use |
|---|---|---|
| 1-18 | NC | Not connected |
| 19-20 | `+5V_AI` | Switched output from U34/R105 to the external AI board |
| 21-22 | NC | Not connected |
| 23-24 | `+12V_PC104` | U25-protected 12 V from J7 |
| 25-26 | `+5V_PC104` | Backplane input to U33 and all operating rails |
| 27-28 | NC | Not connected |
| 29, 31, 47, 49 | GND | Left-column ground return (4 contacts, verified tied to the ground bus) |
| 30, 32, 48, 50 | GND | Right-column ground return (4 contacts, verified tied to the ground bus) |
| 33-46 | NC | Not connected (14 pins per side, no wire reaches these pin stubs) |
| 51-52 | NC | Not connected |

Only 8 of the 22 pins in the nominal "29-50" range are actually grounded; the remainder are unpopulated pin stubs with no net attached. Verified by tracing the ground bus at high render resolution on sheet 8 (`CONNECTOR_BUS.SchDoc`).

### 7.4 J1 - microSD

| Contact | Signal |
|---|---|
| P1 | DAT2 |
| P2 | CD/DAT3 |
| P3 | CMD |
| P4 | VDD |
| P5 | CLK |
| P6 | VSS / GND |
| P7 | DAT0 |
| P8 | DAT1 |
| P9 | Card detect |
| G1-G4 | GND / shell |

### 7.5 J3 - USB debug console

| Pin | Signal |
|---:|---|
| 1 | VBUS (`VUSB`; optional link to `+5V_SAMA7` through DNP JP6) |
| 2 | `CONN_USB_N` / D- |
| 3 | `CONN_USB_P` / D+ |
| 4 | ID, NC |
| 5 | GND |
| 6 | Shield, GND |

### 7.6 J4 and J10 - UART console connectors

| Pin | J4 SAMA7 console | J10 FPGA console |
|---:|---|---|
| 1 | `+3.3V` | `+3.3V_FPGA_IO` |
| 2 | `MPU_UART_CONSOLE_TX` | `FPGA_UART_CONSOLE_TX` |
| 3 | `MPU_UART_CONSOLE_RX` | `FPGA_UART_CONSOLE_RX` |
| 4 | GND | GND |
| M1, M2 | GND shield/mechanical pads | GND shield/mechanical pads |

The console TX/RX pull-ups shown on both sheets are DNP; this does not change the connector pin assignment.

### 7.7 J5, J6, J14, J15 - USB camera ports

Port index mapping: J5 = 1, J6 = 2, J14 = 3, J15 = 4.

| Pin | Signal for port `n` |
|---:|---|
| 1 | `USB_PWRn`, switched 5 V |
| 2 | `CONN_USB_n_R_P`, USB D+ |
| 3 | `CONN_USB_n_R_N`, USB D- |
| 4 | GND |
| 5 | `USB_CONN_LED_n` |
| 6 | GND |
| M1, M2 | GND shield/mechanical pads |

### 7.8 J8 and J12 - FPGA parallel outputs

| Pin | J8 output channel 1 | J12 output channel 2 |
|---:|---|---|
| 1 | `FPGA_D7` | `FPGA_2_D7` |
| 2 | `FPGA_D6` | `FPGA_2_D6` |
| 3 | `FPGA_D5` | `FPGA_2_D5` |
| 4 | `FPGA_D4` | `FPGA_2_D4` |
| 5 | `FPGA_RCLK` | `FPGA_2_RCLK` |
| 6 | `FPGA_SRCLK` | `FPGA_2_SRCLK` |
| 7 | `FPGA_D3` | `FPGA_2_D3` |
| 8 | `FPGA_D2` | `FPGA_2_D2` |
| 9 | `FPGA_D1` | `FPGA_2_D1` |
| 10 | `FPGA_D0` | `FPGA_2_D0` |
| 11 | NC (not connected) | NC (not connected) |
| M1, M2 | GND shield/mechanical pads | GND shield/mechanical pads |

Signals are driven through U26/U27 for J8 and U31/U27 for J12 (see Section 5.2). Output enable is controlled on the level translators and is not a connector contact. Pin 11 was previously documented as GND; verified against sheet 31 (`FPGA_CONN_OUT.SchDoc`) at high resolution, no wire reaches this pin - only the M1/M2 shield tabs are grounded.

### 7.9 J16 and J17 - MIPI camera ports

| Pin | J16 camera 1 | J17 camera 2 |
|---:|---|---|
| 1 | `CAM1_D0_N` | `CAM2_D0_N` |
| 2 | `CAM1_D0_P` | `CAM2_D0_P` |
| 3 | `CAM1_D1_N` | `CAM2_D1_N` |
| 4 | `CAM1_D1_P` | `CAM2_D1_P` |
| 5 | `CAM1_CK_N` | `CAM2_CK_N` |
| 6 | `CAM1_CK_P` | `CAM2_CK_P` |
| 7 | GND | GND |
| 8 | `CAM1_I2C_SCL` | `CAM2_I2C_SCL` |
| 9 | `CAM1_I2C_SDA` | `CAM2_I2C_SDA` |
| 10 | GND | GND |
| 11 | `+5V_MIPI_1` | `+5V_MIPI_2` |
| M1, M2 | GND shield/mechanical pads | GND shield/mechanical pads |

### 7.10 J18 - NTC connector

| Pin | Signal |
|---:|---|
| 1 | `+3.3V` |
| 2 | `NTC1-` |
| 3 | `+3.3V` |
| 4 | `NTC2-` |
| 5 | `+3.3V` |
| 6 | `NTC3-` |
| 7 | `+3.3V` |
| 8 | `NTC4-` |
| M1, M2 | GND shield/mechanical pads |

Each NTC return is filtered and buffered by U41/U42 (Section 5.5) before reaching `ADC_TEMP1` through `ADC_TEMP4` on the SAMA7G54.

### 7.11 J2 - FPGA JTAG (in BOM DNP section)

| Pin | Signal |
|---:|---|
| 1 | NC |
| 2 | `+3.3V_FPGA_IO` |
| 3 | GND |
| 4 | `JTAG_TDI` |
| 5 | `JTAG_TCK` |
| 6 | NC |
| 7 | `JTAG_TDO` |
| 8 | `JTAG_TMS` |

### 7.12 J13 - SAMA7 JTAG/SWD (in BOM DNP section)

| Pin | Signal |
|---:|---|
| 1 | GND |
| 2 | `VDD_3V3` |
| 3 | GND |
| 4 | TDI / PC28 |
| 5 | TCK / SWCLK / PC26 |
| 6 | NTRST / PC25 |
| 7 | TDO / PC29 |
| 8 | TMS / SWDIO / PC27 |

### 7.13 J9, J11, J20 - FPGA GPIO headers (in BOM DNP section)

| Pin | J9 | J11 | J20 |
|---:|---|---|---|
| 1 | `FPGA_IO8` | `FPGA_IO0` | `FPGA_IO4` |
| 2 | `FPGA_IO9` | `FPGA_IO1` | `FPGA_IO5` |
| 3 | `FPGA_IO10` | `FPGA_IO2` | `FPGA_IO6` |
| 4 | `FPGA_IO11` | `FPGA_IO3` | `FPGA_IO7` |

Full per-pin detail (FPGA ball, series resistor, FPGA bank, I/O standard) for these three headers is maintained in `GPIO_Mapping.xlsx`, sheet "FPGA Spare GPIO".

## 8. Integration constraints and open review items

- Provide `+5V_PC104` on H2 pins 25/26 for board operation. Supplying only 12 V on J7 does not power the 5 V master rail.
- Treat H2 pins 19/20 as a switched output (`+5V_AI`), not as a board input.
- Do not independently drive both SAMA7 CAN controllers (U21/U22, Section 5.1) until the parallel-transceiver topology has been accepted and its operating rules are defined.
- ~~J7 pins 6/7 dual-use RS422/USB~~ — **closed, not applicable (2026-09-08):** re-verified against the schematic; J7 carries RS422 only, no USB. The real switching item to control is `CONN_IN_SEL` (J7 pin 5), which determines whether J7/H1's RS422 pair carries RS422 data (FLEXCOM10) or the debug console (FLEXCOM3) — see `serial_interfaces_review.md` for the full logic, including an open design-margin finding (SI-01) on whether the console-select state is reliably reachable as currently populated.
- Debug and GPIO headers located in the BOM's DNP section (J2, J9, J11, J13, J20) require explicit assembly-status confirmation before relying on physical access.
- The `IQR`/`IRQ` net-spelling inconsistency (Section 7.2) should be resolved in the native schematic before it propagates further into PCB silkscreen, harness labeling, or firmware constants.
- Confirm SB2/SB3 (RS422 receive-path jumpers) population before relying on RS422 receive over J7/H1, and bench-verify the `CONN_IN_SEL` console-switch logic — both are open findings (SI-01, SI-02) in `serial_interfaces_review.md`.
- See `hardware_architecture_review.md` for BOM discrepancies, schematic-control issues, and closure actions; `GPIO_Mapping.xlsx` / `GPIO_Mapping_Review.md` for the full SAMA7G54 PIO and FPGA spare-GPIO pin-level mapping; and `serial_interfaces_review.md` for the detailed RS422/RS485/RS232 switching and routing logic.
