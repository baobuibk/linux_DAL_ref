# Page 08 - Power monitoring

Purpose: U10 PAC1934 monitors four 10 mΩ high-side shunts on VOUT, +12 input, +5_TRANS, and +5.

## Verified paths

All four SENSE+/SENSE- pairs are drawn across their respective shunts; VDD/VDD_IO use +5; alert reaches `PAC1934_MCU_INT`; SCL/SDA reach the hardware TWI bus.

## Issues

- `BOM-003`: schematic shunts R50/R51/R53/R55 are listed as 4.7k parts, while the BOM's 10 mΩ four-terminal parts are assigned to unrelated R61/R62/R64/R66.
- `MON-001`: Kelvin routing, input filtering, shunt tolerance/TCR, self-heating, and full-scale current accuracy are not verified.
- Pull-up and alert defaults depend on the invalid BOM mapping.

## Recommendations

Correct the shunt reference mapping, inspect true Kelvin connections in PCB CAD, and calculate maximum differential voltage, dissipation, ADC range, error budget, alert polarity, and calibration method.
