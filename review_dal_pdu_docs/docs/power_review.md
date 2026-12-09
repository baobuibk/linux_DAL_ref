# Power supply review

## Rail verification

| Path | Intended function | Schematic result |
|---|---|---|
| `+12_EPS` -> R51 -> `+12` | Input current measurement | Topology is coherent; Kelvin routing and shunt derating open |
| `+12` -> U1 -> `+12_TRANS` | MCU-switchable protected branch | R1 is fed from input `+12`; Q1 provides a pull-down shutdown path |
| `+12` -> U2 -> `+12_MCU` | Always-enabled protected MCU branch | R2 is fed from input `+12`; calculation/test still required |
| `+12_TRANS` -> U3 -> `+5_TRANS` | 5 V transducer rail | 100k/24.9k feedback is consistent with about 5 V |
| `+12_MCU` -> U4 -> `+5` | 5 V logic rail | 100k/24.9k feedback is consistent with about 5 V |
| `+12_TRANS` -> U5 -> `VOUT` | Programmable/nominal 12 V output | Topology resembles datasheet application; configuration and limit tests open |

## PWR-001 recheck: threshold and enable cell is valid

Direct inspection of the current PDF, revision 1.1.0 dated 15-Sep-2026, shows that U1 R1 and U2 R2 are both connected to protected input `+12`. U1 therefore has a valid cold-start path. Q1 can pull U1 EN/UVLO low for MCU-controlled shutdown and defaults off through R11, leaving the divider to enable U1 at power-up.

For each 499k/16.9k/47.5k chain, the TPS25947 equations give 10.50 V UVLO and 14.23 V OVLO nominal. Assuming 1% resistors and the datasheet's 1.183-1.223 V rising-threshold limits, calculated UVLO is about 10.17-10.89 V and OVLO is about 13.78-14.77 V. These thresholds bracket an 11.2-13.5 V operating window. This corrects the previous review statement that U1 self-referenced `+12_TRANS`.

## Protection and calculations

- U1/U2 each show 2.21k ILM resistors, 4.7 nF ITIMER capacitors, and 1 nF dV/dt capacitors. Current limit, blanking time, and inrush must be calculated from the exact TPS259470 revision.
- SMBJ16A devices are present on 12 V nodes, but source transient, dynamic clamp voltage, pulse energy, and coordination with downstream absolute maxima are not recorded.
- LMR33630 input/output networks have suitable categories of local ceramic capacitance and 8.2 uH inductors, but stability and saturation require effective-capacitance, ripple-current, frequency, and layout confirmation.
- U5 uses a 4.7 uH inductor, 20 mΩ internal current-sense shunt, 10-ohm sense filters, and an additional 10 mΩ PAC1934 shunt. Firmware-set output, current limit, startup, and reverse-current cases remain open.

## Issues

- `PWR-001` (**Verified at schematic level**): U1/U2 divider sources, thresholds, and Q1 shutdown topology are coherent for an 11.2-13.5 V rail; bench verification remains required.
- `PWR-002`: no worst-case current/inrush/thermal/fault coordination table.
- `PWR-003`: TVS selection is not supported by a transient calculation.
- `PWR-004`: U3/U4 PG pins terminate in local RC networks and are not used for system supervision.
- `BOM-001`: many capacitor values disagree with these sheets; assembling the XLSX cannot be assumed to implement the reviewed power design.

## Recommendations

Retain the current input-referenced divider and Q1 pull-down control. Test cold start, MCU shutdown, UVLO/OVLO trip and recovery across input ramp rates, component tolerance, and temperature. Regenerate the BOM, run each regulator vendor calculation, and document steady state, startup, short circuit, recovery, and cross-power tests before release.

Reference: [TI TPS25947 datasheet](https://www.ti.com/lit/ds/symlink/tps25947.pdf).
