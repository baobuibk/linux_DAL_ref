# Page 16 - SOLENOID_HB_1

Purpose: review MAX22200 full-bridge drive for latching solenoid valves.

## Requirement result

U17 provides eight independently controlled half bridges, which can form four full bridges and satisfies the required four latching valves in principle. U35 and outputs 5-8 are stale or extra circuitry that conflicts with the V1.1 note `4 SOLENOID`; the production population must be resolved.

## Issues

- PAGE-016-01: document the half-bridge pairing and polarity sequence for each latching valve; merely routing OUT0..OUT7 as pairs does not prove correct set/reset firmware.
- PAGE-016-02: both MAX22200 devices share SDO/SCK/SDI and have separate chip selects. Confirm the SAMV71 USART synchronous mode meets MAX22200 SPI timing and that inactive SDO behavior permits this bus topology.
- PAGE-016-03: resolve whether U35/J7/channels 5-8 are DNP or required. Remove them if V1.1 truly reduces the design to four valves.
- PAGE-016-04: the 5 V supply is valid for MAX22200, but valve coil MPN, resistance, hit/hold current, pulse time, and simultaneous-valve schedule are absent. Verify the approximately 2.08 A shared eFuse and thermal limits.
- PAGE-016-05: connect and use `FAULT`; define safe disable and retry behavior during MCU reset, watchdog recovery, open load, overcurrent, and overtemperature.

## Recommendations

Approve only after a four-valve polarity/current table and worst-case set/reset test are complete.
