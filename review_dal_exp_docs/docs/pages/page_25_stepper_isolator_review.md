# Page 25 - STEP_MOTOR_ISOLATOR_INPUT

Purpose: review four TLP291-4 isolated limit inputs.

## Issues

- PAGE-025-01: U24 and its page resistors are absent from the BOM.
- PAGE-025-02: optocoupler LEDs are exposed directly as IN/OUT pairs with no on-board current limiter.
- PAGE-025-03: the emitter-output network (1 kOhm collector feed and 100 kOhm output pull-down) needs CTR, VIH/VIL, temperature, and failure-state calculation.

## Recommendations

Define external loop voltage/current and add current limiting/reverse protection if not guaranteed externally. Verify CTR, logic thresholds, connector polarity, creepage/clearance, and fault containment.
