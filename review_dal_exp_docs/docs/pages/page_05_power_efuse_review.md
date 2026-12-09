# Page 05 — POWER_EFUSE

Purpose: review input/output eFuse protection and fault signals.

## Issues

- PAGE-005-01 (**Incorrect**): U1's 470 kohm/47 kohm network sets a 13.2 V nominal OVLO. With 1% resistors and the TPS25947 minimum rising threshold, the trip can be about 12.78 V, inside the required 11.2-13.5 V operating range.
- PAGE-005-02: U2's 470 kohm/133 kohm network sets a 5.44 V nominal OVLO. Confirm it against the actual `BUS_5V` tolerance and every downstream absolute maximum.
- PAGE-005-03: calculate current limit, dV/dt, ITIMER, inrush, thermal rise, output reverse energy, and EN/reset defaults for both branches.

## Recommendations

For the 12 V U1 branch, reuse the PDU rev 1.1 input-referenced 499k/16.9k/47.5k divider and MOSFET pull-down enable topology, or an equivalently margined calculation. That reference gives about 10.50 V UVLO and 14.23 V OVLO nominal. Keep DAL_EXP-specific ILIM and timing values, verify PGTH/FLT routing, and test transient/inrush behavior.
