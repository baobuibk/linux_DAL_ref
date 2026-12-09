# Page 23 - STEP_MOTOR_DRIVER_1

Purpose: review U21 TMC2209 and the shared UART mux.

## Issues

- PAGE-023-01: U20/J13/C78/C79 collide with sheet 22; U21 and most page components are absent from the BOM.
- PAGE-023-02: R187/R188 are 220 ohm, but BRA/BRB require calculated sub-ohm current-sense resistors.
- PAGE-023-03: C86 is 100 nF; TMC2209 requires 22 nF/50 V between CPO and CPI.
- PAGE-023-04: C87 is 10 uF; TMC2209 specifies 2.2-4.7 uF on 5VOUT.
- PAGE-023-05: VREF defaults to ground, so default analog scaling commands negligible current.
- PAGE-023-06: ENN is active-low but MOTOR1_EN has a 10 kOhm pull-down, so the driver defaults enabled instead of the datasheet-recommended disabled startup state.

## Recommendations

Select RSENSE/VREF from rated motor current, correct charge-pump parts, re-annotate, regenerate the BOM, and verify UART mux behavior, connector phase order, exposed-pad layout, and thermal margin.
