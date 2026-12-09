# Page 13 - LEDs

Purpose: indicators for +12_EPS, +5_TRANS, +5, VOUT, both eFuse faults, and heartbeat.

## Issues

- `BOM-003`: R70/R72/R73 are 5.1k/1.5k/5.1k in the schematic but 22 ohms in the BOM; these values can overdrive LEDs and source nets.
- LED diode designators and BOM MPN sequence do not align with the PDF.
- Fault LED polarity and loading on eFuse open-drain outputs need confirmation.

## Recommendations

Regenerate the BOM and calculate each LED current at rail tolerance, fault-output sink limit, temperature, and chosen blue-LED forward voltage. Consider higher resistor values where continuous power is unnecessary.
