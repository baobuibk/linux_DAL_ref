# Interface and data-path review

## Paths to review

```mermaid
flowchart LR
  MCU["SAMV71 GPIO/peripherals"] --> UART["Console / UART0, UART2, UART4"]
  MCU --> RS["RS-485 / RS-232 transceiver"]
  MCU --> CAN["CAN transceiver"]
  MCU --> I2C["On-board I²C sensors"]
  MCU --> SPI["FRAM / stepper SPI"]
  MCU --> FLOW["Flow sensor / ADC / NTC"]
  MCU --> ACT["Pump / heater / solenoid / stepper"]
  MCU --> CAM["Camera connector"]
  MCU --> EXT["Connector interface"]
```

## Issues

- IF-PUMP-001 (**review corrected**): sheet 15 routes both pump SCL/SDA pairs through their PCA9508 buffers to corresponding driver pins. U11 `/RESET` is tied to GND; U15 A0/A1 are tied to GND. U11 can be selected as mp-Lowdriver or mp-Highdriver. Firmware now uses I2C0, separate buffer enables, and U15's four channels; hardware continuity, address readback, and output operation remain to be demonstrated.
- IF-000: the OBC and DAL_EXP PC/104 pinouts are incompatible. H2 connects OBC 12 V to the EXP 5 V input and RS-422 is shifted/misdirected. SPI clock/data are compatible with DAL_EXP in client mode, but PB2/`SPI0_NPCS0` on H1 pin 21 must be used for select; PA31/`SPI0_NPCS1` is not a client-select input. See [OBC-to-EXP PC/104 interconnect review](pc104_interconnect_review.md). Do not connect the boards before correcting the power pinout.
- IF-001: RS-485 direction control, termination, bias, TVS protection, and connector ground require confirmation.
- IF-002: MAX3232 charge-pump capacitors and RS-232 connector pinout must match the selected MPN and cable.
- IF-003: CAN termination, common-mode range, standby behavior, and connector shield/ground require confirmation.
- IF-004: I²C pull-up voltage, address conflicts, bus capacitance, and interrupt direction require confirmation.
- IF-005: SPI chip-select ownership for FRAM and stepper devices must be checked against MCU pin mux and polarity.
- IF-006: actuator outputs need flyback/current-sense and fault-return paths; verify external connector signal direction.

## Recommendations

Document each path from MCU pin to mating connector with signal direction, voltage, protection, termination, and return path. Validate with native netlist and layout.
