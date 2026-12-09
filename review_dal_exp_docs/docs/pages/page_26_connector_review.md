# Page 26 — CONNECTOR_INTERFACE

Purpose: review all external connector pin assignments and mating.

## Verified finding

The page-26 H1/H2 assignment is not compatible with OBC revision 1.0.4 sheet 8. DAL_EXP H2 pins 23/24 are the `BUS_5V` input while the OBC drives `+12V_PC104` on the same contacts. DAL_EXP expects `STX_12V` on pins 21/22, which are NC on OBC. H1 also uses a shifted/incompatible RS-422 pin map. SPI clock/data directions are compatible when DAL_EXP is a client, but its native client select must use PB2/`SPI0_NPCS0` on H1 pin 21, not PA31/`SPI0_NPCS1` on pin 22.

## Issues

- PAGE-026-01: release blocker — correct the H2 power-pin conflict before the boards are connected.
- PAGE-026-02: use PB2/`SPI0_NPCS0` on H1 pin 21 for the SAMV71 client select. PA31/`SPI0_NPCS1` is unused by the SPI peripheral in client mode.
- PAGE-026-03: remap RS-422 and resolve the DNP state of R229-R232.
- PAGE-026-04: correct interrupt/control direction mismatches on H1 pins 24, 26, 43, 45, 47, and 49.
- PAGE-026-05: specify mating connector, stack height, and pin-1 orientation.

## Recommendations

Use the complete pin and direction table in [OBC-to-EXP PC/104 interconnect review](../pc104_interconnect_review.md) as the interface correction checklist. Reconcile schematic, PCB, position document, BOM, firmware roles, and cable/backplane drawings, then verify the unpowered assembly by continuity test.
