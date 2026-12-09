# Page 18 — IR_LED

Purpose: review IR LED driver and PWM control.

## Requirement result

Two PWM-capable AL8843 channels are present, but requirement 5.1.2 is not satisfied as drawn.

## Issues

- PAGE-018-01 (**Incorrect**): R173/R176 are 0.05 ohm. The AL8843 equation `IOUT = 0.1/RSET` sets 2 A nominal, above the SFH4715AS 1.5 A maximum continuous current. The vendor table uses 0.067 ohm for 1.5 A.
- PAGE-018-02 (**Incorrect/ambiguous**): J11/J12 are annotated for XHP70D, not the required SFH4715AS.
- PAGE-018-03: the schematic itself says to change the inductor and recalculate the resistor. Inductor saturation/RMS current, diode current, shunt pulse power, LED thermal path, PWM pulse limits, and startup/default-off behavior are not closed.

## Recommendations

Correct both channels for the selected LED and operating mode, then verify default-off behavior and LED temperature/current over the full supply and thermal range.
