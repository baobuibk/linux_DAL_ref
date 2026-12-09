# Page 07 - RS-485

Purpose: U9 MAX485 half-duplex transceiver with tied `/RE` and `DE`, fixed termination, and idle bias.

## Verified paths

`RS485_TX` drives DI; RO drives `RS485_RX`; `RS485_DIR` drives `/RE` and DE; A/B reach H1 pins 38/37 respectively.

## Issues

- `IF-002`: 10k pull-up, 120-ohm termination, and 10k pull-down generate only about 30 mV idle differential, below a conventional MAX485 failsafe threshold margin.
- `IF-003`: R48 fixed 120 ohms is valid only at an endpoint.
- `BOM-001`: BOM values for R47/R48/R49 are 22 ohms/10k/4.7k rather than 10k/120/10k.
- No cable-side ESD/surge protection or stub/cable specification is shown.

## Recommendations

Use a calculated bias network or a modern true-failsafe transceiver, make termination configurable, and validate A/B polarity plus direction turnaround at the system baud rate.
