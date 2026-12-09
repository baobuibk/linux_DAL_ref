# Page 20 - NTC

Purpose: review NTC divider and ADC measurement.

## Issues

- PAGE-020-01: four 10 kohm pull-downs and four OPA2340 unity-gain buffers provide four independent ADC channels. OPA2340 is rail-to-rail input/output and is compatible with a 3.3 V single supply.
- PAGE-020-02: the connector places 3.3 V on pins 1/3/5/7 and NTC returns on 2/4/6/8. Publish the harness pinout and selected NTC MPN/Beta/tolerance.
- PAGE-020-03: with a remote NTC from 3.3 V to the input and 10 kohm to ground, an open sensor reads near 0 V and a short-to-3.3 V reads full scale, but open-to-ground and a legitimately cold/hot sensor may overlap. Define diagnostic thresholds.
- PAGE-020-04: calculate ADC range, resistor/NTC tolerance, op-amp offset, reference tolerance, filtering, self-heating, and conversion-table error over the required temperature range.
- PAGE-020-05: confirm the 22 ohm input/output resistors and capacitors do not create op-amp stability or ADC acquisition errors; verify cable-side ESD protection.

## Recommendations

Document the complete resistance-to-temperature error budget and inject open/short faults on all four channels.
