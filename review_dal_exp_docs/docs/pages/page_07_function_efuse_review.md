# Page 07 - FUNCTION_EFUSE

Purpose: review switched functional loads.

## Issues

- PAGE-007-01 (**Incorrect**): U27 receives `STX_12V`, but R268 = 470 kohm and R273 = 133 kohm set approximately 5.44 V OVLO using the TPS25947 1.2 V threshold equation. The nominal 11.2-13.5 V input will trip it.
- PAGE-007-02: U26 and U27 both use RILM = 1.6 kohm, annotated as approximately 2.08 A. Do not compare that 12 V-side limit directly with 5 V load current: produce a power/efficiency budget through U33. Two 1.5 A burn wires consume 15 W at 5 V before conversion loss, reach U33's nominal 3 A output limit, and leave no margin for other `5V_MOTOR` loads or the payload's 15 W operating ceiling.
- PAGE-007-03: both EN/UVLO inputs depend on MCU control with 10 kohm pull-downs. Confirm they remain off throughout reset and that firmware handles fault recovery without unsafe actuator activation.
- PAGE-007-04: calculate reverse energy, output capacitance, short-circuit response, and thermal rise for motors, valves, pumps, heaters, and burn wires.
- PAGE-007-05: the PDU rev 1.1 12 V cell is a valid redesign reference: its input-referenced 499 kohm/16.9 kohm/47.5 kohm chain gives about 10.50 V UVLO and 14.23 V OVLO nominal, with worst-case thresholds outside the 11.2-13.5 V operating window. Its current-limit and timing parts are not automatically suitable for DAL_EXP.

## Recommendations

Redesign U27 using the PDU threshold/enable cell or an equivalently margined network for the complete 11.2-13.5 V range. Preserve the DAL_EXP safe default-off behavior, size ILIM/dVdt/ITIMER from the motor-domain budget, and verify thresholds on hardware before enabling any motor-domain peripheral.
