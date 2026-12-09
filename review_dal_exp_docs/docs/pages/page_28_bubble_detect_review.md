# Page 28 - BUBBLE_DETECT

Purpose: connect two Panasonic BE-A301 bubble detectors.

## Findings

- PAGE-028-01 (**Incorrect**): J21 is 504050-0891, but requirement 5.2.4 explicitly requires one Molex 53261-0871.
- PAGE-028-02 (**Compatible concept**): each sensor has 5 V, ground, and two outputs pulled to 3.3 V with 10 kohm. BE-A301 accepts 5-24 V and has two NPN open-collector outputs, so direct MCU input is plausible.
- PAGE-028-03 (**Release blocker**): the new sheet reuses existing reference designators, including R89, R95, and R100. It cannot generate an unambiguous BOM/netlist until the whole project is re-annotated.
- PAGE-028-04 (**Needs confirmation**): the drawing does not identify connector contacts as brown +V, blue 0 V, black output 1, and white output 2. Cable polarity and mating-part documentation are required.
- PAGE-028-05 (**Needs confirmation**): no connector-side ESD/transient protection or open-wire diagnostic is shown.

## Required action

Replace J21 with 53261-0871, re-annotate the project, publish the harness table, and bench-test both active polarities, open outputs, shorted outputs, and power cycling.
