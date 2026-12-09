# Page 09 - Temperature sensor

Purpose: U11 TC1047A converts board temperature to analog voltage for U6 PF1/ADC1.

## Verified paths

U11 is powered from +5 with 100 nF bypass. VOUT passes through R56 1k to `TEMP`, with C81 100 nF to PGND as an ADC input low-pass filter.

## Issues

- Sensor placement, thermal coupling, ADC reference selection, RC settling time, and conversion calibration are not documented.
- BOM capacitor mapping around C80/C81 is inconsistent with the sheet and must be reconciled.

## Recommendations

Define the measured thermal point, ADC reference, acquisition time, calibration equation, tolerance budget, and overtemperature response. Verify RC settling against the selected ADC clock/sample method.
