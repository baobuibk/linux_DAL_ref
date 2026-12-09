# Page 04 - 5-12 V buck-boost

Purpose: U5 TPS55287 converts `+12_TRANS` to `VOUT_SENSE`, with I2C control, a 4.7 uH inductor, 20 mΩ regulation shunt, compensation, and output capacitors.

## Verified paths

- U5 SCL/SDA connect to the MCU I2C bus.
- ISP/ISN sense across R20 through R21/R24; `VOUT_SENSE` then passes through the PAC1934 channel-1 shunt to `VOUT`.
- R23/R25 define EN/UVLO; R22/R29 provide output feedback.

## Issues

- Desired startup voltage, I2C address/register program, current limit, fault response, and behavior if firmware never starts are undocumented.
- Effective output capacitance, inductor saturation, compensation margin, hot-loop layout, and thermal performance are unverified.
- `BOM-001`: the sheet cannot be released until all C/R references are reconciled.

## Recommendations

Record the default and commanded voltage range, load limits, and firmware transaction sequence. Validate startup, dropout, load step, short, recovery, and reverse/backfeed cases with the corrected BOM.
