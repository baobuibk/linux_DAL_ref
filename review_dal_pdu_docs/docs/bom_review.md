# BOM and capacitor review

## Conclusion

**Do not use `DAL_PDU_V1.0.xlsx` for procurement or assembly.** The discrepancies are systematic, not isolated optimization opportunities.

## Confirmed high-risk mismatches

| Ref(s) | Schematic | XLSX BOM | Risk |
|---|---|---|---|
| C1/C2 | U1 dV/dt 1 nF / U2 dV/dt 1 nF | 22 uF / 100 nF | eFuse startup behavior changes by orders of magnitude |
| C3/C4 | U1/U2 ITIMER 4.7 nF | 22 uF / 100 nF | overcurrent timer grossly incorrect |
| C17/C18 | U3 output 47 uF each | 22 uF each | reduced effective output capacitance |
| C59 | AREF bypass 100 nF | 12 pF | ADC reference decoupling wrong |
| C67 | RESET capacitor 100 nF | 1 uF | reset timing changes |
| C89/C92 | EEPROM 1 uF / 100 nF | 100 nF / 47 uF | local decoupling not as designed |
| R32 | RESET pull-up 10k | 1k | reset current/timing mismatch |
| R33-R36 | I2C pull-ups 4.7k | 22 ohms | near-short whenever a device pulls low |
| R47/R48/R49 | RS-485 bias/termination 10k/120/10k | 22/10k/4.7k | bus bias and termination destroyed |
| R50/R51/R53/R55 | 10 mΩ four-terminal monitor shunts | 4.7k entries | current path will not function; reference shift evident |
| R61 | Watchdog reset pull-up 10k | 10 mΩ shunt | near-short on reset/open-drain output |
| R66 | PCA9508 I2C pull-up 4.7k | 10 mΩ shunt | near-short on I2C line |
| R70/R72/R73 | LED resistors 5.1k/1.5k/5.1k | 22 ohms | LED/output overcurrent |
| X1/XC1 | 16 MHz | MPN containing `12.0`, refdes `XC1` | wrong MCU clock frequency |
| H1/H2 | symbols pins 1-50 | ESQ-126-14-G-D, 52 contacts | symbol/part/footprint mismatch |

The BOM also omits or ambiguously renames P2, P3, P5, P6, P8, P9, JTAG1, JTAG2, and test points. Diode and connector reference sequences differ from the PDF, confirming that the BOM and schematic were produced from different annotation states.

## Capacitor optimization

Optimization is unsafe until reference synchronization is fixed. After regeneration:

- Standardize ordinary 100 nF X7R bypass parts at adequate voltage rating.
- Retain C0G/NP0 for crystal load and small compensation capacitors.
- Check effective, not nominal, capacitance of 22/47/100 uF MLCCs at DC bias and temperature.
- Do not merge eFuse dV/dt/ITIMER, regulator compensation, bootstrap, charge-pump, or crystal capacitors into generic values.
- Verify the 100 uF rail capacitors' technology, ESR, ripple, and voltage rating; the current BOM does not give a coherent reference mapping for them.
- Derate 25 V capacitors on 12 V transient-exposed rails using the calculated TVS clamp and tolerance.

## Issues

- `BOM-001`: global reference/value desynchronization.
- `BOM-002`: wrong MCU crystal frequency and designator.
- `BOM-003`: several values could short logic lines or disable power paths.
- Connector, DNP, test-point, mating, and variant information is incomplete.

## Recommendations

Quarantine the XLSX. Re-annotate intentionally, compile the project, resolve ERC, and generate the BOM from that exact revision and active variant. Run an automated designator/value/footprint/MPN diff and obtain independent sign-off before any optimization or purchase.
