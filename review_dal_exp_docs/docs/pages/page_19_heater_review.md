# Page 19 - HEATER

Purpose: review heater switching and protection.

## Issues

- PAGE-019-01: all four AO3400A gates have 120 ohm series resistors and 10 kohm pull-downs, giving a defined off state during MCU reset.
- PAGE-019-02: AO3400A is specified at 3.3 V gate drive by interpolation between its 2.5 V and 4.5 V RDS(on) data, but heater resistance/current is absent. Calculate conduction loss and SOT-23 temperature at the hottest board condition.
- PAGE-019-03: J18 is an eight-circuit 504050 header; allowable current depends on wire gauge and circuit count. Record heater current per contact and harness gauge.
- PAGE-019-04: the 1N4007FL devices are slow rectifiers and a resistive Kapton heater does not need flyback in the usual sense. Define whether these diodes address cable inductance/ESD and verify their orientation and transient behavior.
- PAGE-019-05: no local current sensing, overtemperature cutoff, or stuck-on hardware protection is shown. Define the independent safety response to MOSFET short, open NTC, and stalled firmware.

## Recommendations

Check closed-loop temperature fault behavior, maximum duty cycle, simultaneous heater power, and default-off behavior in hardware.
