# GPIO Mapping Review

**Review status:** Corrections required before release  
**Review date:** 2026-09-07  
**Board:** BEE-DAL OBC  
**Schematic revision:** 1.0.4

## 1. Review scope

This review compares the following files:

- [`GPIO_Mapping.xlsx`](./GPIO_Mapping.xlsx)
- [`DAL_OBC_V104.pdf`](./02_Sche_PDF/DAL_OBC_V104.pdf), principally sheets 8, 11, 29, 30, and 34
- [`DAL_OBC_V10_final.xlsx`](./03_BOM/DAL_OBC_V10_final.xlsx)
- Microchip [SAMA7G5 Series Data Sheet](https://ww1.microchip.com/downloads/aemDocuments/documents/MPU32/ProductDocuments/DataSheets/SAMA7G5-Series-Data-Sheet-DS60001765.pdf)
- AMD [7 Series FPGAs Configuration User Guide (UG470)](https://docs.amd.com/v/u/en-US/ug470_7Series_Config)

The review covers:

- SAMA7G54 GPIO names and BGA ball assignments
- Intended schematic net names
- Default and alternate-function descriptions
- Series-resistor references
- FPGA spare-GPIO header pinout
- GPIO electrical-domain notes
- BOM fitted/DNP status

The reviewed workbook was open in Excel at the time of review. This document therefore applies to the last saved workbook contents; unsaved Excel changes were not available for verification.

## 2. Executive summary

The physical SAMA7G54 pin inventory is substantially correct and complete. The workbook contains all expected PA through PE pins and the four PIO Backup Unit pins, with no duplicate GPIO names or BGA balls. The FPGA header signal order also agrees with schematic sheet 29.

Corrections are nevertheless required before the workbook should be used as a controlled hardware or firmware reference. The most important issues are:

1. Nineteen SAMA7 rows identify real SDMMC or debug functions as plain GPIO in the alternate-function column.
2. The blanket SAMA7 electrical note assigns every pin to `VDDIOP0/1`, although the pins occupy several different supply domains.
3. The FPGA sheet incorrectly reuses SAMA7 voltage-domain terminology and gives an inaccurate description of FPGA I/O behavior after configuration.
4. PB18 has an incomplete net name and an incorrect sheet reference.
5. Six interrupt nets are normalized from schematic `IQR` names to `IRQ`, contrary to the workbook's claim that intended-function entries reproduce exact schematic net names.
6. `ADC_TEMP_1` on PC22 does not match `ADC_TEMP1` on sheet 34 and is therefore a different electrical net in the schematic.
7. The FPGA GPIO headers are in the BOM DNP section, but that assembly status is absent from the mapping.

## 3. Verification results

### 3.1 Items verified as correct

| Check | Result |
|---|---|
| SAMA7 PIO inventory | 140 entries: PA0-PA31, PB0-PB31, PC0-PC31, PD0-PD31, PE0-PE7, and PIOBU0-PIOBU3 |
| Duplicate GPIO names | None found |
| Duplicate SAMA7 BGA balls | None found |
| Duplicate series resistors extracted from the notes | None found |
| FPGA GPIO count | 12 signals, `FPGA_IO0` through `FPGA_IO11` |
| J11 pin order | Pins 1-4 are `FPGA_IO0` through `FPGA_IO3` |
| J20 pin order | Pins 1-4 are `FPGA_IO4` through `FPGA_IO7` |
| J9 pin order | Pins 1-4 are `FPGA_IO8` through `FPGA_IO11` |
| General SAMA7 ball/net/resistor mapping | Matches schematic sheet 11 except for the named findings below |

### 3.2 Review disposition

| Priority | Required action |
|---|---|
| Release blocker | Resolve the PC22 `ADC_TEMP_1` versus `ADC_TEMP1` schematic-net mismatch. |
| Required | Correct the SAMA7 peripheral classifications and electrical-domain notes. |
| Required | Correct PB18 and the six `IRQ`/`IQR` entries. |
| Required | Replace the FPGA electrical and configuration-state descriptions. |
| Required | Record that J9, J11, and J20 are DNP by default. |
| Recommended | Add FPGA ball, resistor, bank, and I/O-standard fields to the FPGA sheet. |

## 4. Detailed findings

### GM-01 — SDMMC and debug pins incorrectly described as plain GPIO

**Severity:** High  
**Workbook location:** `SAMA7G54 PIO`, column E

The following rows say `No peripheral function labeled in schematic (used as plain GPIO)`, even though their intended nets and the SAMA7G5 pin-multiplex table identify a specific on-chip peripheral function.

| Excel row(s) | GPIO | Correct capability/use |
|---|---|---|
| 2-13 | PA0-PA11 | SDMMC0 clock, command, reset, data 0-7, and data strobe |
| 16 | PA14 | SDMMC0 card detect |
| 62 | PB28 | SDMMC1 reset capability; downstream connection is not populated/routed in this schematic |
| 91 | PC25 | NTRST debug/test function, active at reset |
| 92 | PC26 | TCK/SWCLK debug/test function, active at reset |
| 93 | PC27 | TMS/SWDIO debug/test function, active at reset |
| 94 | PC28 | TDI debug/test function, active at reset |
| 95 | PC29 | TDO debug/test function, active at reset |

The default-state description that most pins reset as PIO inputs is generally valid. The error is the alternate-capability description, which labels the above signals as plain GPIO despite their actual peripheral assignments.

**Required correction:** Replace the plain-GPIO text in `E2:E13`, `E16`, `E62`, and `E91:E95` with the applicable SDMMC or debug function. The five debug rows must not imply that the pins are ordinary GPIO at reset.

### GM-02 — Blanket SAMA7 electrical-domain note is inaccurate

**Severity:** High  
**Workbook location:** `Notes` row 13 and `SAMA7G54 PIO` column F

Every SAMA7 row contains the note:

> Not 5V tolerant (3.3V CMOS I/O, VDDIOP0/1 = 1.7-3.6V).

The general warning against applying 5 V is appropriate, but the supply-domain statement is not valid for every listed pin. Examples include:

| Pin group | Actual pin power domain represented in the SAMA7G5 pin table |
|---|---|
| PA0-PA11 | `VDDSDMMC0` |
| PB29-PC2 | `VDDSDMMC1` |
| PC25-PC29 | `VDDIN33` |
| Various general-purpose pins | `VDDIOP0`, `VDDIOP1`, or `VDDIN33`, depending on the pin |
| PIOBU0-PIOBU3 | Backup-domain supply, not `VDDIOP0/1` |

Calling every line `3.3V CMOS` is also too broad for switchable SDMMC domains and alternate analog functions.

**Required correction:** Add a per-pin `Power domain` column based on the current SAMA7G5 data sheet. Retain a non-5-V-tolerant warning only with the applicable input limits and the board's actual rail voltage for that pin.

### GM-03 — FPGA rows contain SAMA7 voltage terminology

**Severity:** High  
**Workbook location:** `FPGA Spare GPIO`, `G2:G13`

The FPGA notes refer to `VDDIOP0/1`, which are SAMA7 power-domain names and do not apply to the XC7A35T. Schematic sheet 29 marks:

- FPGA bank 34 as `LVCMOS33`; it contains `FPGA_IO0` through `FPGA_IO7`.
- FPGA bank 35 as `LVDS_25`; it contains `FPGA_IO8` through `FPGA_IO11`.

The FPGA constraints file was not present in the reviewed source set, so the configured `IOSTANDARD`, direction, pull behavior, and drive strength cannot be verified from the workbook or PDF alone.

**Required correction:** Replace the SAMA7 note with the actual FPGA bank, schematic bank marking, board VCCO rail, and a requirement to verify the implementation constraints before connecting external equipment.

### GM-04 — FPGA post-configuration I/O behavior is described incorrectly

**Severity:** Medium  
**Workbook location:** `FPGA Spare GPIO`, `D2:D13`

The present text states that the Artix-7 IOB default is a tri-stated input after configuration. This combines two different states:

- During configuration, the device's global three-state control holds user I/O drivers in a high-impedance state, subject to configuration-pin and pull-control behavior.
- After startup, used I/O behavior is defined by the loaded bitstream. Unused pins follow the bitstream's unused-pin configuration rather than a universal post-configuration input default.

**Required correction:** Use wording such as:

> During FPGA configuration, user I/O is held high-impedance subject to the device configuration and pull settings. After startup, direction, I/O standard, pull behavior, and drive strength are defined by the implemented bitstream and constraints.

### GM-05 — PB18 net name and sheet reference are incorrect

**Severity:** Medium  
**Workbook location:** `SAMA7G54 PIO`, row 52

| Field | Workbook | Verified correction |
|---|---|---|
| GPIO/ball | PB18 / D21 | Correct |
| Series resistor | R85, 22 ohm | Correct |
| Intended net | `SAMA7_FLASH_SPI_(see sheet 9)` | `SAMA7_FLASH_SPI_FPGA_SEL` |
| Sheet reference | 9 | 11 and 30 |

The exact signal name is legible on schematic sheet 11 and is used by the FPGA configuration-bus selection circuitry on sheet 30.

### GM-06 — `IRQ` names do not reproduce the actual schematic `IQR` nets

**Severity:** Medium  
**Workbook location:** `SAMA7G54 PIO`, column D

The workbook notes say that the intended-function column contains the net name exactly as labeled. The following entries instead normalize the schematic spelling from `IQR` to `IRQ`:

| Excel row | GPIO | Workbook name | Exact schematic name |
|---|---|---|---|
| 72 | PC6 | `PC104_I2C_IRQ1` | `PC104_I2C_IQR1` |
| 73 | PC7 | `PC104_SPI_IRQ1` | `PC104_SPI_IQR1` |
| 87 | PC21 | `PC104_I2C_IRQ2` | `PC104_I2C_IQR2` |
| 103 | PD5 | `PC104_CAM_IRQ1` | `PC104_CAM_IQR1` |
| 104 | PD6 | `PC104_CAM_IRQ2` | `PC104_CAM_IQR2` |
| 108 | PD10 | `PC104_SPI_IRQ2` | `PC104_SPI_IQR2` |

`IQR` is likely a spelling error in the source schematic, but it remains the actual electrical net name.

**Required correction:** Choose one controlled approach:

1. Preserve the exact `IQR` names in the workbook; or
2. Rename the six schematic nets to `IRQ` and then use the corrected names consistently in the workbook, harness/interface documents, PCB data, and firmware definitions.

Changing only the workbook creates a cross-document mismatch.

### GM-07 — PC22 temperature net is not connected to `ADC_TEMP1` as named

**Severity:** High / release blocker  
**Workbook location:** `SAMA7G54 PIO`, row 88  
**Schematic location:** Sheets 11 and 34

PC22, ball C3, connects through R386 to the net label `ADC_TEMP_1`. Sheet 34 uses `ADC_TEMP1` without the underscore. Altium treats these as different net names, so the two signals are not electrically connected merely because their names look similar.

The workbook currently calls the PC22 function tentative but still points the reader to sheet 34, which can incorrectly imply a verified connection.

**Required correction:** Confirm the intended destination in the native Altium project and rename one side so both sheets use exactly the same net name. Until then, document PC22 as an unmatched/orphan net rather than a confirmed temperature input.

### GM-08 — Several tentative markers can now be resolved

**Severity:** Low  
**Workbook location:** Rows 52, 87, and 125

High-resolution inspection resolves the following labels:

| Excel row | GPIO | Verified text |
|---|---|---|
| 52 | PB18 | `SAMA7_FLASH_SPI_FPGA_SEL` |
| 87 | PC21 | `PC104_I2C_IQR2` |
| 125 | PD27 | `SAMA7_CONF_SPI_FPGA_SEL` |

**Required correction:** Remove the `tentative`/`verify exact` wording for these three rows and update their sheet references. The PC22 issue in GM-07 must remain open until the schematic source is corrected.

### GM-09 — FPGA GPIO header DNP status is omitted

**Severity:** Medium  
**Workbook location:** `FPGA Spare GPIO`, all rows

The BOM's DNP section lists J9, J11, and J20 as three `Header 4x1` components. The schematic routing exists, but the headers are not fitted in the default assembly.

**Required correction:** Add `Assembly status: DNP` for every FPGA spare-GPIO row. External access requires fitting an approved connector or using test access appropriate to the assembly.

### GM-10 — FPGA sheet omits FPGA ball, resistor, and bank data

**Severity:** Low  
**Workbook location:** `FPGA Spare GPIO`

The connector mapping is correct, but it is not sufficient to trace a signal back to the FPGA. The following data should be added:

| Header | Pin | Net | FPGA ball | Series resistor | FPGA bank | Schematic marking |
|---|---:|---|---|---|---:|---|
| J11 | 1 | `FPGA_IO0` | M1 | R335, 22 ohm | 34 | `LVCMOS33` |
| J11 | 2 | `FPGA_IO1` | M2 | R336, 22 ohm | 34 | `LVCMOS33` |
| J11 | 3 | `FPGA_IO2` | N1 | R334, 22 ohm | 34 | `LVCMOS33` |
| J11 | 4 | `FPGA_IO3` | P4 | R332, 22 ohm | 34 | `LVCMOS33` |
| J20 | 1 | `FPGA_IO4` | P1 | R333, 22 ohm | 34 | `LVCMOS33` |
| J20 | 2 | `FPGA_IO5` | P3 | R331, 22 ohm | 34 | `LVCMOS33` |
| J20 | 3 | `FPGA_IO6` | M5 | R330, 22 ohm | 34 | `LVCMOS33` |
| J20 | 4 | `FPGA_IO7` | F5 | R185, 22 ohm | 34 | `LVCMOS33` |
| J9 | 1 | `FPGA_IO8` | E3 | R362, 22 ohm | 35 | `LVDS_25` |
| J9 | 2 | `FPGA_IO9` | D3 | R363, 22 ohm | 35 | `LVDS_25` |
| J9 | 3 | `FPGA_IO10` | C2 | R329, 22 ohm | 35 | `LVDS_25` |
| J9 | 4 | `FPGA_IO11` | C1 | R364, 22 ohm | 35 | `LVDS_25` |

The schematic marking alone does not prove the final implemented FPGA `IOSTANDARD`; that must be checked against the released constraints and bitstream.

## 5. Recommended workbook correction matrix

| Workbook location | Recommended change |
|---|---|
| `Notes!A8` | State that normal PIO reset behavior is pin-specific and must include the data-sheet reset pull/state where relevant. Do not describe Function A as a universal default. |
| `Notes!A9` | Either retain the exact-net-name rule and use schematic `IQR` spelling, or state explicitly that names may be normalized. Exact names are preferred. |
| `Notes!A13` | Remove the blanket `VDDIOP0/1` statement and refer to a per-pin power-domain field. |
| `SAMA7G54 PIO!E2:E13` | Identify the SDMMC0 Function A assignments. |
| `SAMA7G54 PIO!E16` | Identify SDMMC0 card detect. |
| `SAMA7G54 PIO!D52/G52` | Use `SAMA7_FLASH_SPI_FPGA_SEL`; reference sheets 11 and 30. |
| `SAMA7G54 PIO!E62` | Identify the SDMMC1 reset capability while retaining the downstream-NC note. |
| `SAMA7G54 PIO!D72,D73,D87,D103,D104,D108` | Use exact `IQR` names unless the source schematic is renamed. |
| `SAMA7G54 PIO!D88/F88` | Mark `ADC_TEMP_1` as unmatched to sheet 34 until the schematic is corrected. |
| `SAMA7G54 PIO!E91:E95` | Identify the reset-default debug/test functions, not plain GPIO. |
| `SAMA7G54 PIO!D125/F125` | Retain `SAMA7_CONF_SPI_FPGA_SEL` and remove tentative wording. |
| SAMA7 sheet | Add actual pin power domain and board rail voltage. |
| `FPGA Spare GPIO!D2:D13` | Replace the post-configuration tri-state claim with configuration/startup-accurate wording. |
| `FPGA Spare GPIO!G2:G13` | Remove SAMA7 `VDDIOP0/1` terminology; add FPGA bank/VCCO/constraint information. |
| FPGA sheet | Add FPGA ball, resistor, bank, schematic marking, and `DNP` assembly status. |

## 6. Final assessment

The workbook is suitable as a draft extraction of the schematic GPIO inventory, but it should not yet be treated as a released interface-control or firmware pin-multiplexing reference. The BGA-ball and connector mapping is generally reliable; the remaining work is concentrated in function classification, electrical-domain documentation, exact net naming, FPGA startup behavior, and assembly status.

Approval should remain pending until GM-01 through GM-07 and GM-09 are corrected and the PC22 schematic net has been resolved in the native design source.
