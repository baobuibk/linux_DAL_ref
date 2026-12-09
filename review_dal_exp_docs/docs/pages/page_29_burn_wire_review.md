# Page 29 - BURN_WIRE

Purpose: drive two burn wires from MCU PWM controls.

## Findings

- PAGE-029-01 (**Present but not demonstrated**): two AO3400A low-side channels and one 504050-0491 connector satisfy the required count and connector identity, but no calculation or test proves 1.5 A per channel.
- PAGE-029-02 (**Release blocker**): references C62, R166-R169 and J10 conflict with references on earlier sheets; Q5/Q6 and D22/D23 are not unique rev 1.1 BOM entries.
- PAGE-029-03 (**Release blocker**): the channels use `5V_MOTOR`, derived from the motor domain whose U27 12 V-input OVLO network is annotated as 5.44 V. The burn-wire supply is therefore not proven operational.
- PAGE-029-04 (**Needs confirmation**): burn-wire resistance, tolerance, cold/hot current, pulse duration, simultaneous firing, connector/contact current, AO3400A loss, and copper temperature rise are unspecified.
- PAGE-029-05 (**Needs confirmation**): U33 is a nominal 3 A, 5 V buck. Two simultaneous 1.5 A firings consume its entire rated output and 15 W before conversion loss, leaving no margin for other motor-domain loads and conflicting with the payload's 15 W operation limit unless firing modes are explicitly exclusive.
- PAGE-029-06 (**Needs confirmation**): there is no per-channel current measurement or positive hardware inhibit. A single MCU fault can command a firing channel.

## Required action

Correct the rail, re-annotate/regenerate the manufacturing data, define the burn-wire load and firing envelope, and qualify each channel at worst-case voltage/temperature. Add independent inhibit and current/fault protection if mission safety analysis requires it.
