# Page 21 — LIMIT_SENSORS

Purpose: review limit-switch inputs and protection.

## Requirement result

The four 5 V sensor interfaces and 3.3 V pull-ups are electrically compatible with the NPN open-collector outputs of two PM-U25 and two PM-L25 sensors. Requirement 5.3.2 is nevertheless not satisfied because the specified connector family is wrong.

## Issues

- PAGE-021-01 (**Incorrect**): J16 and J20 are 504050-0891; the requirement explicitly specifies two Molex 53261-0871 headers.
- PAGE-021-02: verify brown/black/white/blue wire order, pull states, debounce, connector-side protection, active polarity, and cable fault behavior.

## Recommendations

Define safe response to an open or stuck sensor.
