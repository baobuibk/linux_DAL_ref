# BOM optimization review

## Revision 1.1 reconciliation blocker

The available spreadsheet is named `BEE-DAL_EXP_V1.0.xlsx`, while the reviewed schematic is rev 1.1.0 with new sheets 28-29. Those sheets reuse existing references (including J10, C62, R89/R95/R100 and R166-R169), and Q5/Q6 plus D22/D23 are not represented as unique burn-wire entries. Re-annotate the complete 29-sheet project and regenerate BOM, netlist, and placement outputs before procurement or assembly.

## Conclusion

Do not optimize part count or price from the current BOM yet. It is not synchronized with schematic sheets 23-25 and contains reference collisions with sheet 22. First re-annotate and regenerate the BOM; otherwise substitutions can be applied to the wrong physical component.

## Release-blocking BOM mismatches

| ID | Schematic evidence | Current BOM evidence | Action |
|---|---|---|---|
| BOM-001 | U20 is DRV8910 on sheet 22 and SN74LV4052 on sheet 23. | Only U20=DRV8910 is listed. | Re-annotate; add the mux under a unique reference. |
| BOM-002 | U21/U22/U23 are TMC2209-LA-T. | No TMC2209 line exists. | Add three qualified TMC2209 devices, footprint, manufacturer, and alternates. |
| BOM-003 | U24 is TLP291-4. | U24 is absent. | Add the optocoupler and verify package/CTR rank. |
| BOM-004 | J13/J14 identify both 5-pin and 8-pin motor connectors. | J13/J14 are listed only as 504050-0591 5-pin; 8-pin 504050-0891 uses other references. | Re-annotate connectors and verify mating housings/contacts. |
| BOM-005 | C78/C79 and other C80-C107 references have different functions/values across sheets 22-24. | C78/C79 are 47 uF; C80-C93 are grouped as 100 nF. | Re-annotate and regenerate; never hand-edit only the quantity. |
| BOM-006 | Many stepper resistors/capacitors, including RSENSE and 470 pF EMI parts, appear on sheets 23-24. | The corresponding reference/value groups are absent or conflict with older values. | Run schematic-to-BOM and PCB-to-BOM reference-set comparisons. |

## Functional value corrections

| Part/function | Current schematic | Recommended BOM definition |
|---|---|---|
| TMC2209 CPO-CPI | 100 nF: C86/C96/C106 | 22 nF, 50 V, X7R, one per driver |
| TMC2209 5VOUT | 10 uF: C87/C97/C107 | 2.2-4.7 uF ceramic, voltage/dielectric/effective capacitance qualified |
| TMC2209 BRA/BRB | 220 ohm: six resistors | Calculated sub-ohm, low-inductance current-sense parts; approximately 0.22 ohm for about 0.96 A RMS at full scale, subject to motor requirement |
| TMC2209 VREF | DNP upper / 100 kOhm lower | Fit a validated divider or formally depend on early firmware configuration and keep ENN disabled until complete |
| TMC2209 ENN bias | 10 kOhm pull-down on each active-low ENN net | Change to a default-disabled pull-up value compatible with MCU voltage and firmware polarity |
| Step-limit LED input | No resistor | Add current-limiting and reverse-protection components for the specified cable voltage, unless guaranteed externally |

## Cost and assembly optimization after correction

1. Consolidate CPO-CPI capacitors with the existing BOM 22 nF class only if its 50 V rating, X7R dielectric, tolerance, and package meet the TMC requirement.
2. Consolidate 5VOUT capacitors with an existing qualified 2.2 uF or 4.7 uF part; this removes oversized 10 uF parts and follows the datasheet.
3. Use one RSENSE MPN across all equal-current motors. Choose 1% or better, adequate pulse power, low inductance, and Kelvin-compatible footprint.
4. Treat the 470 pF motor-output capacitors as DNP EMI tuning options until emissions and thermal testing justify population.
5. Review the repeated two 47 uF plus two 10 uF MLCC network per TMC. At 12 V, check DC-bias loss. A shared low-ESR 100 uF bulk capacitor plus local ceramic bypass may reduce cost and area, but only after inrush, cable-inductance, ripple, and load-step verification.
6. Keep the MAX22200 values that match the working NANORACK design: 22 nF CFP-CFN, 2.2 uF V18, 1 uF VCP, 20 kOhm IREF, and local VM bypass.
7. Standardize ordinary 100 nF bypass capacitors by voltage/package where layout allows; keep motor-output/EMI capacitors as separate controlled classes.
8. Add approved alternates for TMC2209, optocoupler CTR rank, connectors, and low-ohm shunts only after footprint and electrical equivalence review.

## SAMV71 power/configuration BOM notes

- Add or explicitly identify a dedicated 1 uF VDDOUT capacitor; the SAMV71 checklist calls for 1 uF plus 100 nF at the internal-regulator output.
- The DAL_EXP `CL05B104KA5NNNC` 100 nF value field is more accurate than the older NANORACK value field; do not copy NANORACK's `10V` text for the same MPN.
- Check whether 10 uF/25 V parts on 3.3 V and 1.2 V rails can use a lower-cost voltage class while retaining required effective capacitance.
- Keep the 5.62 kOhm VBG resistor and C0G capacitor as a controlled analog/USB network rather than merging them into generic passives.
- Recalculate the crystal load before changing C25/C26 or substituting XC1; the fitted crystal is a 20 pF-load part.

## Required BOM release checks

- [ ] No duplicate schematic reference designators.
- [ ] Schematic, PCB, BOM, and PnP reference sets match.
- [ ] Quantity equals the comma-separated designator count for every row.
- [ ] Every DNP option has a documented assembly variant.
- [ ] Connector row includes mating housing, crimp/contact, keying, and cable drawing.
- [ ] Capacitor effective capacitance and resistor pulse/thermal ratings are recorded.
