# Page 24 - STEP_MOTOR_DRIVER_2

Purpose: review U22/U23 TMC2209 channels.

## Issues

- PAGE-024-01: U22/U23 and page 24 passives are absent from the BOM.
- PAGE-024-02: R200/R201 and R213/R214 are 220 ohm instead of calculated sub-ohm sense resistors.
- PAGE-024-03: C96/C106 are 100 nF instead of required 22 nF/50 V CPO-CPI capacitors.
- PAGE-024-04: C97/C107 are 10 uF instead of specified 2.2-4.7 uF 5VOUT capacitors.
- PAGE-024-05: both VREF networks default to ground; operation depends on undocumented firmware configuration.
- PAGE-024-06: MOTOR2_EN and MOTOR3_EN use pull-downs on active-low ENN, enabling both drivers during reset.

## Recommendations

Apply one corrected reference circuit to all three channels, then trace phases and DIAG/INDEX/UART paths to MCU and mating connector.
