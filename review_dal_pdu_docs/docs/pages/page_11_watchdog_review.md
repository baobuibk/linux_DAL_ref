# Page 11 - Watchdog

Purpose: U13 TPL5010-Q1 periodically wakes the MCU, accepts DONE, and asserts reset if service is missed.

## Verified paths

R63 programs DELAY/M_RST to PGND; `MCU_TPL5010_DONE` reaches DONE through R64; WAKE reaches the MCU through R65; open-drain RSTn has pull-up R61 and reaches RESET through R62.

## Issues

- `BOM-003`: R61/R62/R64 are listed as 10 mΩ shunts rather than the schematic's 10k/22/22-ohm network. R61 would effectively short the reset pull-up path.
- Watchdog interval, MCU boot-to-DONE timing, sleep behavior, and reset pulse validation are absent.

## Recommendations

Correct the BOM, calculate the R63 interval using the exact datasheet curve/tolerance, and test missed-DONE, stuck-high/low, repeated reset, brownout, and cold-start cases.
