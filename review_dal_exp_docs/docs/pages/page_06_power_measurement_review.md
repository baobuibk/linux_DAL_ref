# Page 06 — POWER_MEASUREMENT

Source: `BEE-DAL_EXP_V1.1.pdf`, sheet 6 (`06_POWER_MEASUREMENT`) and sheet 8 (`08_MCU`). This is a schematic-to-source review; assembled-board continuity, shunt polarity and current scale still need measurement.

## U25 connection to the SAMV71 MCU

| U25 PAC1934 pin | Schematic connection | SAMV71 / firmware |
| --- | --- | --- |
| 5 `SM_DATA` | `MCU_I2C0_SDA` | PA3 / TWD0, TWIHS0 (`i2c0`) |
| 4 `SM_CLK` | `MCU_I2C0_SCL` | PA4 / TWCK0, TWIHS0 (`i2c0`) |
| 1 `SLOW/ALERT` | `MCU_PAC1934_INT`, R250 10 kΩ pull-up to `3.3V_MCU` | PA21 GPIO input; no PAC interrupt handler or alert policy is implemented |
| 2 `VDD`, 15 `VDD/IO` | `3.3V_MCU`; local C109/C110/C111/C112 decoupling | Powered from MCU 3.3 V rail |
| 3 `GND`, 17 exposed pad | GND | Common ground |
| 6 `ADDRSEL` | R251 10 kΩ to `3.3V_MCU` | Code uses 7-bit I²C address `0x1F`; confirm with `pac1934_detect` on the assembled board |
| 16 `PWRDN` | R249 10 kΩ to `3.3V_MCU` | Hardware pull-up, no MCU control |

R247/R248, the local 4.7 kΩ I²C pull-ups, are marked DNP on sheet 6. Check effective bus pull-ups on the assembled I²C0 bus.

## Sense connections and channel comparison

All four shunts are specified as 0.01 Ω, 1206, 1%, 0.75 W. `P` is wired to U25 `SENSE+`; `N` to `SENSE-`. Confirm Kelvin connections and current sign on the assembled PCB.

| Channel | U25 + / − pins | Sense nets | Shunt and schematic rail path | Current CLI / JSON name | Review |
| ---: | --- | --- | --- | --- | --- |
| 1 | 11 / 12 | `SENSE_5V_MOTOR_P/N` | R255, `12V_MOTOR_eFuse` → `12V_MOTOR` | `12V_MOTOR` | The sense-net names still say 5 V, but the shunt and firmware label are `12V_MOTOR`. The motor-driver supply selector is downstream: it can choose this 12 V rail or U33's 5 V output. Channel 1 does not measure the selector output. |
| 2 | 13 / 14 | `SENSE_12V_EXP_P/N` | R252, `efuse_STX_12V` → `12V_EXP` | `12V_EXP` | Rail name agrees. |
| 3 | 8 / 7 | `SENSE_5V_EXP_P/N` | R253, `efuse_BUS_5V` → `5V_EXP` | `5V_EXP` | Rail name agrees. |
| 4 | 10 / 9 | `SENSE_5V_SLN_HD_P/N` | R254, `5V_SLN_HD_eFuse` → `5V_SLN_HD` | `5V_SLN_HD` | Rail name agrees. |

## Source and command status

| Item | Source | Result |
| --- | --- | --- |
| MCU I²C routing | `board_v71_dal_exp.h`, `plib_pio.c`, `bsp_pac1934.c` | PA3/PA4 are configured for TWIHS0; U25 uses `i2c0`, address `0x1F`, and 10 mΩ sense scaling. Matches the schematic except that address needs an on-board check. |
| `pac1934_detect` | `cli_pac1934.c`, `pac1934.c` | Registered; reads product ID register `0xFD` and expects `0x5B`. Returns only `detected` / `not detected`, so I²C failure and wrong ID look the same. |
| `pac1934_read` | `cli_pac1934.c`, `pac1934.c` | Registered; initializes on first use, refreshes and reads all four channels, prints V/A/W or `init fail` / `read fail`. Channel 1 output is `12V_MOTOR`. |
| JSON telemetry | `cli_telemetry_json.c`, `app_sensor_cache.c` | Background PAC polling feeds the four named arrays `[V,A,W]`; channel 1 key is `12V_MOTOR`. A failed cached read yields null values and `pac1934_hi` in `err`. |
| Alert and energy | `board_v71_dal_exp.h`, `pac1934.c` | PA21 is defined but not serviced. Accumulated energy, alert thresholds and fault reaction are not exposed. |
| Burn-wire current feedback | `app_sensor_cache.c`, `app_burn_wire.c` | The sensor-cache task owns periodic PAC acquisition (500 ms normally, 25 ms target during a burn lease). The burn owner reads fresh cached channel 1 voltage/current, with no I²C in its 5 ms loop. This is 12 V feed current and voltage, not a direct 5 V burn-wire measurement. |

`burn_wire.c` uses persisted `motor_12v_min_mv`/`motor_12v_max_mv` limits and requires a new PAC sample before firing. There are no firing defaults; set qualified board limits and reconfigure version 1 burn records. Current thresholds still measure 12 V input-current changes. Loaded firing remains unqualified until voltage/current limits, PAC averaging and stop latency are verified on hardware.

The existing `peripheral-plan.md` assigned R252/R253/R254/R255 to channels 1/2/3/4; sheet 6 actually assigns R255/R252/R253/R254. This document and that table record the corrected schematic mapping. The firmware array index order for channels 2–4 agrees with U25 wiring.

## Open board checks

1. Trace R255 on the assembled PCB and measure PAC channel 1 voltage with motor power off/on. Record the motor-driver supply-selector position (`12V_MOTOR` or U33 `5V_MOTOR`) separately; the PAC channel remains named `12V_MOTOR` in either position. Qualify burn-wire thresholds for the actual electrical path.
2. For each rail, apply one known load at a time and compare PAC V/A/W, shunt polarity and current sign with a meter. Confirm shunt values and fitted I²C pull-ups.
3. Confirm U25 address and `SLOW/ALERT` idle/active behavior at PA21. Decide whether alert handling and accumulated energy are required for operational fault protection.

For current observable CLI behavior, see `docs/testing/10_power_measurement.md` in the firmware repository.
