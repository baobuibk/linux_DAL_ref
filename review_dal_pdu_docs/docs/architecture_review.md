# Hardware architecture review

## Block diagram

```mermaid
flowchart LR
  PC104["H1/H2 board-stack connectors"]
  VIN["+12_EPS input"]
  SH12["R51 10 mΩ monitor shunt"]
  EFMCU["U2 TPS259470 eFuse"]
  EFTR["U1 TPS259470 eFuse"]
  B5M["U4 LMR33630 5 V MCU"]
  B5T["U3 LMR33630 5 V transducer"]
  BB["U5 TPS55287 5-12 V buck-boost"]
  MCU["U6 ATmega128A"]
  MON["U10 PAC1934"]
  IO["CAN / RS-485 / RS-232 / I2C"]
  LOAD["P5/P8 load outputs"]

  PC104 --> VIN --> SH12
  SH12 --> EFMCU --> B5M --> MCU
  SH12 --> EFTR --> B5T --> LOAD
  EFTR --> BB --> LOAD
  MON -. "4 current channels" .-> SH12
  MON -.-> B5M
  MON -.-> B5T
  MON -.-> BB
  MCU <--> MON
  MCU <--> IO <--> PC104
```

## Power tree

```mermaid
flowchart TD
  A["H1/H2: +12_EPS"] --> R51["R51 10 mΩ"] --> B["+12"]
  B --> U1["U1 eFuse, MCU-controlled"] --> T12["+12_TRANS"]
  B --> U2["U2 eFuse, divider-enabled"] --> M12["+12_MCU"]
  T12 --> U3["U3 LMR33630"] --> S5T["+5_SENSE_TRANS"] --> R53["R53 10 mΩ"] --> V5T["+5_TRANS"]
  M12 --> U4["U4 LMR33630"] --> S5["+5_SENSE"] --> R55["R55 10 mΩ"] --> V5["+5"]
  T12 --> U5["U5 TPS55287"] --> VS["VOUT_SENSE"] --> R50["R50 10 mΩ"] --> VO["VOUT"]
  V5 --> LOGIC["MCU, monitors, serial transceivers"]
  V5T --> PLOAD["P5/P8 transducer outputs"]
  VO --> PLOAD
```

## Main components

| Ref | Device | Function |
|---|---|---|
| U1/U2 | TPS259470ARPWR | 12 V eFuse/protection branches |
| U3/U4 | LMR33630ADDA | 12 V to 5 V, nominal 3 A buck rails |
| U5 | TPS55287RYQR | I2C-configurable buck-boost output |
| U6 | ATmega128A-AU | PDU controller |
| U7/U8 | MCP2515 / SN65HVD251 | CAN controller and transceiver |
| U9 | MAX485ESA+ | Half-duplex RS-485 transceiver |
| U10 | PAC1934T-I/JQ | Four-channel current/voltage monitor |
| U11 | TC1047AVNBTR | Analog temperature sensor |
| U12 | SN65C3232PWR | Dual RS-232 line interface |
| U13 | TPL5010-Q1 | External watchdog |
| U14/U15 | 24LC04B / PCA9508 | EEPROM and buffered PC104 I2C |

## Issues

- `MCU-001`, `IF-001`, and `BOM-001` break the intended architecture as drawn or assembled. `PWR-001` was rechecked and is valid in the current PDF because both eFuse divider tops connect to input `+12`.
- The architecture has no supplied current budget showing simultaneous output loads versus eFuse, converter, shunt, connector, copper, and thermal limits.
- The MCU rail and transducer rail share the same upstream `+12` source; fault-containment and restart behavior need a defined state machine.

## Recommendations

Correct the blockers, then add rated current and fault state to every power-tree edge. Define power-up defaults, MCU-controlled shutdown behavior, watchdog recovery, and behavior when the board-stack master is unpowered.
