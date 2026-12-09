# CPU / SAMA7G54 Review Check

| Item | Value |
|---|---|
| Review date | 2026-09-07 |
| Device | SAMA7G54 U3 |
| Schematic checked | `02_Sche_PDF/DAL_OBC_V104.pdf`, sheets 9, 10, 11, 12, 20, 34 |
| BOM checked | `03_BOM/DAL_OBC_V10_final.xlsx` |
| Reference | `CPU_review.md`, GPIO mapping review, Microchip AN4598 and SAMA7G5 data sheet |
| Status | Corrections required before release |

## 1. Executive result

The current `CPU_review.md` contains useful pin and peripheral tracing, but several of its capacitor findings are reversed or based on an incorrect net interpretation. High-resolution inspection of sheet 10 shows:

- VDDCORE has two 4.7 uF bulk capacitors, C34 and C50; CPU-01 in `CPU_review.md` is not a valid deficiency.
- VDDIN33 has both C63 (100 nF) and C64 (4.7 uF); CPU-02 in `CPU_review.md` is not a valid deficiency.
- C64 is on VDDIN33, not VDDBU. VDDBU has C66 (100 nF) locally.
- VDDANA/VDDDPHY and VDDANAOUT are shown with separate net labels. The current review's claim that VDDANA and VDDDPHY are tied to the internal VDDANAOUT/VDDOUT25 output is not demonstrated by the schematic and requires native-netlist confirmation.
- The visible sheet-10 wiring around H3 (VDDIN33) and P11 (VBAT/VDDBU) is ambiguous and appears to continue toward P11. This conflicts with the current review's statement that VDDBU is definitely floating. The native CAD netlist must decide whether VBAT is supplied, shorted to another rail, or actually open.

## 2. Corrected MCU power and decoupling audit

| Rail / pins | Sheet-10 capacitors observed | Correct assessment |
|---|---|---|
| VDDCPU | C19 4.7 uF plus C20-C24 100 nF | Matches the documented bulk-plus-local-decoupling pattern. |
| VDDIOP0/P1, VDDQSPI0/1, VDDSDMMC0/1/2 | One 100 nF per listed supply pin | No schematic capacitor omission identified. |
| VDDCORE | C34 4.7 uF and C50 4.7 uF, plus local 100 nF capacitors C35-C49 | The two-bulk-capacitor requirement is met. Withdraw CPU-01. Confirm exact population/value in BOM. |
| VDDUTMI | C51 4.7 uF plus local 100 nF capacitors | Bulk and local decoupling are present. |
| VDDANA | C59/C60, 100 nF | Separate `VDDANA` net label; not proven connected to VDDANAOUT. |
| VDDANAOUT | C61, 4.7 uF | Local output capacitor is present, but its connection to VDDANA/VDDDPHY must be verified. |
| VDDIN33 | C63 100 nF and C64 4.7 uF | Required bulk-plus-local pair is present. Withdraw CPU-02. |
| VDDBU / VBAT (P11) | C66, 100 nF | Local decoupling is present; DC source and net identity remain unresolved. |
| VDDDPHY | C67/C68, 100 nF | Separate `VDDDPHY` label is shown; connection to VDDANAOUT must be verified. |

The capacitor values above are schematic values. BOM population, dielectric, voltage rating, and package must still be checked for every critical bulk capacitor; a schematic value alone does not prove the fitted component.

## 3. MCU supply/connectivity findings

### CPU-CHECK-01 - VDDANA/VDDDPHY to VDDANAOUT connection is not proven

**Severity:** High

Sheet 10 labels the VDDANA input pins as `VDDANA`, the VDDANAOUT pin as `VDDANAOUT`, and the VDDDPHY pins as `VDDDPHY`. C59/C60, C61, and C67/C68 are on the corresponding labeled sections. The current `CPU_review.md` says the nets continue together with no label break, but that is not supported by the visible labels/wiring.

**Required fix:** Confirm the native Altium netlist. If VDDANA and VDDDPHY are intended to use the MCP16502/internal 2.5 V output, connect and label them consistently and document the required output capacitor. If they are intentionally separate, prove that each has a valid supply within the SAMA7G54 limits.

### CPU-CHECK-02 - VBAT/VDDBU connectivity conflicts with the current review

**Severity:** High

R34 is shown as a DNP 0 ohm link from `3.3_VBAT` to `VDDBU`, but sheet-10 geometry appears to continue the VDDIN33 area toward the P11 VBAT node. The current review states that VDDBU is definitely isolated; that conclusion cannot be accepted without the native netlist because the drawing appears ambiguous and includes nearby `VDDIN33`, `VDDBU`, and `VDDANA` labels.

**Required fix:** Export the native netlist and identify the exact net on P11, C66, C64, and R34. Ensure VBAT is either supplied within the SAMA7 timing requirement or intentionally connected to an approved source; do not leave a mislabeled or unintended rail short.

### CPU-CHECK-03 - Current CPU-01 and CPU-02 capacitor findings are false

**Severity:** None (withdrawn)

C34 and C50 provide the two 4.7 uF VDDCORE capacitors. C63 and C64 provide the 100 nF plus 4.7 uF VDDIN33 pair. Update `CPU_review.md` and any release checklist so these are not reported as missing components.

### CPU-CHECK-04 - C64 is misassigned to VDDBU in the current review

**Severity:** Medium (documentation)

C64 is drawn on the VDDIN33 node and is marked 4.7 uF. The VDDBU local capacitor is C66 (100 nF). Correct the CPU review table and any BOM cross-reference that lists C64 as a VDDBU capacitor.

## 4. MCU peripheral and signal audit

Sheet 11 provides the SAMA7 PIO routing and sheet 12 provides the DDR3L interface. The ball-level inventory is broadly consistent with the schematic, but the following signal/documentation issues remain open:

| ID | Signal/check | Finding | Required fix |
|---|---|---|---|
| CPU-CHECK-05 | PC22 / C3 | Schematic net is `ADC_TEMP_1`; sheet 34 uses `ADC_TEMP1`. These are different Altium net names. | Rename one net in the native design and verify the temperature sensor path end-to-end. |
| CPU-CHECK-06 | PC6, PC7, PC21, PD5, PD6, PD10 interrupts | Schematic uses `IQR` spelling while the mapping workbook uses `IRQ`. | Choose one controlled spelling and update schematic, workbook, firmware, and interface documents together. |
| CPU-CHECK-07 | PB18 / D21 | Exact net is `SAMA7_FLASH_SPI_FPGA_SEL`; older review text uses an incomplete name/sheet reference. | Correct the CPU review and mapping references to sheets 11 and 30. |
| CPU-CHECK-08 | PA0-PA11, PA14, PB28, PC25-PC29 | Mapping workbook classifies real SDMMC/debug capabilities as plain GPIO. | Correct alternate-function and reset/debug descriptions using the SAMA7G5 pin table. |
| CPU-CHECK-09 | Per-pin I/O voltage domains | Workbook applies one blanket VDDIOP0/1 note to all pins, including SDMMC and PIOBU pins. | Add a per-pin supply-domain and voltage field; retain the correct non-5-V-tolerant limits. |
| CPU-CHECK-10 | FPGA spare-GPIO headers | J9/J11/J20 are present in schematic but listed DNP in the BOM. | Mark the headers DNP in the interface documentation and include bank, VCCO, resistor, and constraint data. |

No schematic-only review can verify PCB trace length, DDR3 fly-by topology, impedance, return-path continuity, or oscillator load-capacitance accuracy. Those checks require layout data and exact fitted crystal specifications.

## 5. Power-management and reset checks

- U1 MCP16502 `SHDN`, `LPM`, `WKUP0`, `nSTRT`, and `PWRHLD` routing must be checked against the native netlist and the SAMA7/MCP16502 reference sequence.
- `nRSTO` to SAMA7 `nRST` pull-up and reset-button networks are present on sheet 10; verify resistor population and reset timing on hardware.
- PB15 `MCP16502_HPM` is the DVFS control. Firmware must document HPM unmask/initialization, valid voltage states, rail settling, and CPU clock order.
- PE1 and PA15 control the FPGA and AI eFuse enables. Verify safe GPIO reset state and watchdog behavior; do not infer a 0.47 s delay from C191/C192 because those capacitors are not on the enable node.

## 6. Issues requiring closure

1. Resolve the VDDANA/VDDDPHY/VDDANAOUT net relationship and prove valid analog/PHY supply voltage.
2. Resolve the exact VBAT/VDDBU net and R34 population; check for an unintended VDDIN33/VBAT/VDDANA short.
3. Correct the false CPU-01/CPU-02 capacitor omissions and the C64 rail assignment in `CPU_review.md`.
4. Fix PC22 `ADC_TEMP_1` versus `ADC_TEMP1`.
5. Normalize the six `IQR`/`IRQ` names across all design records.
6. Correct PB18 net naming and all SDMMC/debug alternate-function classifications.
7. Add per-pin voltage domains and FPGA header DNP/bank/VCCO information to the GPIO reference.
8. Complete PCB-level DDR3, decoupling placement, impedance, crystal CL, load, inrush, and thermal verification.

## 7. Reference documents downloaded

The following authoritative documents are stored in `OBC_DAL/reference/`:

| File | Use |
|---|---|
| `AN4598_SAMA7G54_Hardware_Design_Considerations.pdf` | Microchip SAMA7G54 schematic and layout checklist |
| `SAMA7G5-Series-Data-Sheet-DS60001765.pdf` | SAMA7G5 pin functions, power requirements, and electrical limits |
| `MCP16502-Data-Sheet-DS20006275.pdf` | PMIC sequencing, voltage-select straps, and supply requirements |
| `SAMA7G54-EK-Users-Guide-DS50003273.pdf` | Microchip evaluation-board implementation and DDR reference details |
| `UG483_7Series_FPGAs_PCB_Design_Guide.pdf` | AMD 7-Series FPGA PCB, decoupling, power distribution, and routing guidance |

## 8. Final assessment

`CPU_review.md` should not be treated as release-complete until CPU-CHECK-01 and CPU-CHECK-02 are resolved from the native CAD/netlist. CPU-CHECK-03 and CPU-CHECK-04 are documentation corrections that should be applied immediately. The peripheral mapping also remains unsuitable as a controlled firmware/interface reference until the GPIO mapping findings are corrected.
