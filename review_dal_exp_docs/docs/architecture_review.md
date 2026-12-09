# Hardware architecture review

## Verified architecture

```mermaid
flowchart TD
  IN12["12V input"] --> EF1["TPS25947 U1 / STX 12V eFuse"] --> STX["12V_EXP"]
  IN12 --> EF2["TPS25947 U2 / bus 5V eFuse"] --> BUS["BUS_5V"]
  IN12 --> MOTOR["Motor / pump power path"]
  BUS --> VR1["3.3V regulator"] --> MCU["SAMV71Q21B MCU"]
  MCU --> CAN["CAN transceiver"]
  MCU --> SER["RS485 / RS232"]
  MCU --> SENS["Flow, I2C, NTC, limit sensors"]
  MCU --> ACT["Heater, solenoid, IR, pump, stepper drivers"]
  MCU --> CON["Connector interface"]
```

## Main components

SAMV71Q21B is the controller. Power switching uses TPS25947 devices; the BOM also includes MAX3232, TMC2209, AL8843, FRAM, CAN/serial circuitry, and external connector assemblies. Confirm exact fitted MPNs and variants in the released BOM.

## Issues

- ARCH-001: the block diagram should identify every regulated rail and load current, not only functional blocks.
- ARCH-002: connector mating and direction are not fully captured by the PDF; the connector-position document must be cross-referenced.
- ARCH-003: motor, heater, solenoid, and camera interfaces need explicit protection and return-current paths.

## Recommendations

Add a single controlled architecture diagram with rail names, nominal voltage, current budget, connector IDs, and isolation boundaries. Add a connector table with pin number, signal, direction, voltage/current class, mating part, and shield/ground treatment.
