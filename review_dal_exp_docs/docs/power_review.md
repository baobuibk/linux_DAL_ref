# Power supply review

## Observed power tree

The schematic shows 12 V input branches feeding TPS25947 eFuses, a `BUS_5V` branch, 3.3 V logic power, and motor/actuator branches. U25/U26/U27-style function eFuse pages also provide switched outputs for expansion, motor, and actuator loads.

## PWR-001 comparison with the PDU

The current PDU PDF, revision 1.1.0 dated 15-Sep-2026, is an acceptable schematic reference for the **12 V threshold and enable cell**. Its U1/U2 divider is fed from protected input `+12`, not from switched `+12_TRANS`. The earlier PDU review statement that U1 self-referenced its output was incorrect.

| Design | Divider / control | Nominal result | Review result |
|---|---|---|---|
| PDU U1/U2 | 499k / 16.9k / 47.5k combined UVLO/OVLO divider; Q1 can pull EN/UVLO low | UVLO 10.50 V; OVLO 14.23 V | Suitable for the 11.2-13.5 V input range. With 1% resistors and TPS25947 rising-threshold limits, calculated UVLO is 10.17-10.89 V and OVLO is 13.78-14.77 V. |
| DAL_EXP U1, `STX_12V` to `12V_EXP` | 470k / 47k OVLO divider; no UVLO | OVLO 13.20 V | **Incorrect for the requirement.** The calculated worst-case-low trip is about 12.78 V, so valid input up to 13.5 V can be disconnected. |
| DAL_EXP U27, `STX_12V` to `12V_MOTOR` | 470k / 133k 5 V OVLO divider | OVLO 5.44 V | **Incorrect rail configuration.** It trips far below the required 12 V range. |
| DAL_EXP U2/U26, 5 V branches | 470k / 133k OVLO divider | OVLO 5.44 V | Plausible only after the actual 5 V source tolerance and downstream absolute maxima are defined. |

The PDU values must not be copied as a complete eFuse design. Its 2.21k ILM resistor selects about 1.51 A nominal, while DAL_EXP uses 1.6k (about 2.08 A); the boards also use different dV/dt, ITIMER, and output-capacitance values. Those parameters must be selected from the DAL_EXP rail budget and inrush/fault requirements.

## Issues

- PWR-000 (**Release blocker**): U27 is fed from `STX_12V`, but its 470 kohm/133 kohm OVLO network is annotated as a 5.44 V trip. This is incompatible with the 11.2-13.5 V payload range and can disable `12V_MOTOR`, the 5 V motor buck, and every motor-domain peripheral.
- PWR-001 (**Release blocker**): U1's 13.2 V nominal OVLO also conflicts with the permitted 13.5 V input. Use the PDU 12 V threshold/enable topology as the redesign baseline for U1 and U27, then complete rail-specific tolerance, current, timing, and thermal calculations.
- PWR-002: prove that every eFuse enable has a defined power-up state independent of an uninitialized MCU GPIO.
- PWR-003: calculate motor/solenoid/heater inrush, current limit, thermal rise, reverse energy, and flyback paths.
- PWR-004: verify regulator minimum capacitance, ESR, effective MLCC capacitance, and capacitor placement at each converter.
- PWR-005: define fault indication and recovery behavior for `PGTH/FLT` and MCU reset/watchdog events.

## Recommendations

For U1 and U27, adopt the PDU's input-referenced 499k/16.9k/47.5k threshold chain and MOSFET pull-down control, or recalculate an equivalent network with at least the same worst-case margin. Preserve the required DAL_EXP default-off behavior in the MCU/reset state. Do not automatically copy the PDU's 2.21k ILM, 1 nF dV/dt, 4.7 nF ITIMER, or output capacitors.

Create a rail budget with min/nominal/max voltage and continuous/peak current. Simulate or measure hot-plug and load-step behavior. Bench-check UVLO/OVLO at temperature and resistor tolerance, startup into maximum capacitance, short circuit, retry/recovery, and MCU-controlled shutdown. Confirm copper, connector, fuse, and thermal limits in the PCB review before release.

Reference: [TI TPS25947 datasheet](https://www.ti.com/lit/ds/symlink/tps25947.pdf), especially the threshold equations and electrical limits for `VUVLO(R)` and `VOV(R)`.
