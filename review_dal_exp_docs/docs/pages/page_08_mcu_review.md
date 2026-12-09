# Page 08 - MCU

Purpose: review SAMV71Q21B power, ground, reset, boot/test, clock, debug, and reference pins against the working NANORACK board, SAM V71 Xplained Ultra rev. 12, and the current MCU datasheet.

## Verified matches

- VDDIN/VDDIO/VDDUTMII/VDDPLLUSB use `3.3V_MCU` on both boards.
- VDDOUT feeds `+VDDCORE`; VDDCORE/VDDPLL/VDDUTMIC use that rail on both boards.
- ADVREFP/ADVREFN, VBG, NRST, TST, JTAGSEL, PB12/ERASE, crystal, and SWD topology are substantially the same.
- Xplained Ultra confirms the basic grouping of VDDIN/VDDIO/VDDUTMII/VDDPLLUSB on 3.3 V and VDDOUT/VDDCORE on the internal core rail.

## Issues

- PAGE-008-01: add the current-datasheet 1 µF ±20% plus 100 nF immediately at VDDOUT. Xplained uses a dedicated 2.2 µF plus 100 nF pair, confirming the local-output-network architecture; DAL_EXP's distributed 10 µF/100 nF bank is not explicit closure.
- PAGE-008-02: Xplained filters VDDPLL and VDDUTMIC through BLM18PG471SN1 ferrites with local 100 nF capacitors, while DAL_EXP ties both directly to `+VDDCORE`. Add or qualify equivalent branches.
- PAGE-008-06: VDDPLLUSB is direct to 3.3 V on both Xplained and DAL_EXP. This is a reference match, not evidence that the current datasheet's USB-PLL ripple/filter guidance can be ignored.
- PAGE-008-03: the 20 pF-load crystal and two 12 pF capacitors require a load calculation and measured-frequency check.
- PAGE-008-04: verify PB12 remains low during startup because it defaults to ERASE before becoming GPIO.
- PAGE-008-05: confirm supply sequencing and connector/debug pin numbering using native netlist and PCB.

## Recommendations

Retain the verified supply grouping. Add the VDDOUT local pair and VDDPLL/VDDUTMIC filtered branches, then close VDDPLLUSB, placement, and sequencing against the current datasheet and measurements. Treat both NANORACK and Xplained operation as useful reference evidence, not a waiver of datasheet or layout-dependent requirements.
