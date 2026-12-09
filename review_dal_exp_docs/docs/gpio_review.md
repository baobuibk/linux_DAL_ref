# GPIO and pin-mapping review

## Result and workbook

**GPIO-001 is not closed.** The [SAMV71 pin-mux workbook](assets/DAL_EXP_SAMV71_pin_mux_review.xlsx) inventories all 144 QFP pins, including 114 PIO pins and 30 dedicated power, ground, reset, reference, and USB pins. It compares the DAL_EXP rev 1.1 MCU sheet with the current SAMV71 datasheet QFP144 Table 6-1 and the SAM V71 Xplained Ultra rev. 12 target-MCU schematic. The workbook preserves the older `pin_configurations.xlsx` net in a separate column where available, but does not treat it as current design evidence.

The Xplained board is a useful example of pin usage, not an authority for DAL_EXP peripheral legality. The datasheet's pin-mux table is authoritative; the PDF review still requires native-netlist and firmware-register validation.

## Confirmed conflicts

| ID | Pin(s) | Evidence | Required correction |
|---|---|---|---|
| GPIO-001-A | PA0, PA1, PA11 | DAL_EXP assigns PA0 to `HEATER_PWM_2`, PA1 to `HEATER_PWM_3`, and PA11 to `MCU_IR_LED_1_PWM`. Datasheet Table 6-1 maps PA0 and PA11 to the **same** `PWMC0_PWMH0` output and PA1 to the complementary `PWMC0_PWML0` output of that channel. These cannot provide three independent duty controls. | Move loads to independent PWMC or qualified timer resources. Verify the PWM channel, frequency, duty range, reset state, and simultaneous operation for all heaters and IR LEDs. |
| GPIO-001-B | PB5, PB6 | PB5 is the legal `TWIHS1_TWCK1` pin and also `TRACESWO`; DAL_EXP connects PB5 to SWO. `MCU_I2C1_SCL` is shown through DNP R97 toward PB6, but PB6 is `SWDIO` and has **no** TWCK1 mux. With R97 DNP, the clock path is open; fitting it would put I²C clock on the debug pin without making it a legal peripheral clock. | Route SCL to PB5 or move SDA/SCL together to another legal TWIHS instance. Define mutually exclusive SWO/I²C population or preserve debug access by selecting the alternate bus. |

## Other pin-mux decisions

| Pin(s) | Finding | Closure |
|---|---|---|
| PB2, PA31 | PB2 is `SPI0_NPCS0/NSS`, the valid PC104 SPI0 client-select path via H1 pin 21. PA31 is `SPI0_NPCS1`, not the peripheral's client NSS. | Use PB2 for client select; use PA31 only for a separately defined CS/IRQ/GPIO purpose. Verify firmware SPI mode and active-low timing. |
| PA26, PA27 | `HEATER_PWM_4` and `HEATER_PWM_1` are on `TC0_TIOA2` and `TC0_TIOB2`, respectively. They are timer outputs, not PWMC outputs, and share TC channel 2. | Demonstrate both required duty waveforms can coexist with one counter and meet frequency/resolution and reset-off requirements. |
| PB8, PB9 | Schematic net names `MCU_OSCIN`/`MCU_OSCOUT` appear opposite the datasheet's PB8/XOUT and PB9/XIN names. | Verify crystal connections in the native netlist, then rename misleading nets if confirmed. |
| PC24/25/26/27/28 | Local SPI1 SPCK/NPCS0/MISO/MOSI/NPCS1 selections are legal and separate from PC104 SPI0. | Check chip-select exclusivity, electrical direction and mode/speed compatibility for the step driver and PRAM. |
| PD20/21/22 | PC104 SPI0 MISO/MOSI/SPCK selections are legal. | Check slave/client direction, master timing, isolation and PB2 NSS behavior on the assembled stack. |
| PD1, PA14 | Burn-wire PWM assignments use `PWMC1_PWMH0` and `PWMC1_PWMH1`, respectively, and are separate channels. | Validate firmware pin configuration, reset-off polarity and current/thermal interlocks. |

## Remaining release checks

1. Correct the two confirmed conflicts in the native schematic and regenerate the netlist, BOM, and pin-mux workbook.
2. Generate a firmware table with one row per used pin: port/pin, package number, PIO peripheral A/B/C/D or GPIO, direction, pull state, reset state, and owning driver. Compile-check duplicate claims.
3. Test I²C1/SWD coexistence, PC104 SPI0 client mode, all heater/IR PWM outputs simultaneously, and burn-wire default-off behavior.
4. Resolve workbook rows marked `firmware open`, `Needs mux verification`, or `Netlist check` before changing GPIO-001 to closed.

## Sources

- DAL_EXP `BEE-DAL_EXP_V1.1.pdf`, sheet 8 of 29, dated 18-Sep-2026.
- Supplied `SAM-E70-S70-V70-V71-Family-Data-Sheet-DS60001527.pdf`, revision J, Table 6-1 (144-lead package pinout and alternate functions).
- Supplied `SAM V71 Xplained Ultra_design_documentation_release_rev12.pdf`, target-MCU schematic, PDF page 5.
- Supplied `Atmel-42408-SAMV71-Xplained-Ultra_User-Guide.pdf`, which identifies the separate design-documentation package.
- The original `pin_configurations.xlsx` is retained as a legacy inventory, not a released pin assignment.
