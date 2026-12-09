# Page 03 - Buck 5 V rails

Purpose: U3 creates the transducer 5 V rail from `+12_TRANS`; U4 creates the logic 5 V rail from `+12_MCU`.

## Verified paths

- Both LMR33630 devices use 8.2 uH inductors, 100 nF bootstrap capacitors, 1 uF VCC capacitors, local input/output MLCCs, and 100k/24.9k feedback dividers consistent with about 5 V.
- `+5_SENSE_TRANS` and `+5_SENSE` are upstream of the PAC1934 shunts; final rails are `+5_TRANS` and `+5`.

## Issues

- `BOM-001`: output and input capacitor reference/value entries do not match this sheet; examples include C17/C18 drawn 47 uF but listed 22 uF.
- `PWR-004`: PG pins are not routed to a system monitor; their local resistor/capacitor networks do not provide an observed power-good signal.
- Inductor saturation, effective MLCC capacitance, switching frequency, loop layout, and thermal rise are unverified.

## Recommendations

Regenerate the BOM, validate both rails at maximum load and input range, inspect hot-loop/ground layout, and either route PG to the MCU/reset supervisor or explicitly mark it unused.
