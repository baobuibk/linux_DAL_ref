# Page 02 - eFuse

Purpose: U1 protects/switches the transducer branch; U2 protects the MCU branch. Both are TPS259470 devices with UVLO/OVLO dividers, current-limit resistors, fault outputs, dV/dt, ITIMER, TVS, and local capacitors.

## Verified paths

- `+12` -> U1 -> `+12_TRANS`; `EFUSE1_MCU_FLT` is pulled up to +5.
- `+12` -> U2 -> `+12_MCU`; `EFUSE2_MCU_FLT` is pulled up to +5.
- `MCU_EFUSE_EN` drives Q1, which can pull U1 EN/UVLO low.

## Issues

- `PWR-001` (**Verified at schematic level**): in the current PDF, R1 and R2 connect to input `+12`. The 499k/16.9k/47.5k networks calculate to about 10.50 V UVLO and 14.23 V OVLO nominal; Q1 provides an MCU-controlled pull-down without removing the cold-start source.
- `BOM-001`: C1/C2 are 1 nF dV/dt capacitors and C3/C4 are 4.7 nF ITIMER capacitors in the schematic, but the BOM assigns 22 uF/100 nF values to C1-C4.
- `PWR-003`: SMBJ16A coordination and polarity/transient test are not documented.

## Recommendations

Retain the input-referenced divider and Q1 pull-down control. Verify start/stop/retry across all ramp rates and temperature. Confirm UVLO, OVLO, ILIM, ITIMER, and dV/dt using the exact datasheet limits and corrected BOM.
