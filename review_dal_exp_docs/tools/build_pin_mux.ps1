$ErrorActionPreference = 'Stop'

$root = 'D:\PROJECT\LIINSPACE\DAL\REVIEW'
$source = Join-Path $root 'DAL_EXP\SpaceLiin_BEE-DAL_EXP_V1.0_HW\07_REF\pin_configurations.xlsx'
$output = Join-Path $root 'review_dal_exp_docs\docs\assets\DAL_EXP_SAMV71_pin_mux_review.xlsx'
$outputDir = Split-Path -Parent $output
if (-not (Test-Path -LiteralPath $outputDir)) { New-Item -ItemType Directory -Path $outputDir | Out-Null }

# Rev 1.1 schematic sheet 8. Empty pins are deliberately not inherited from the older workbook.
$current = @'
PA0|HEATER_PWM_2|PWMC0_PWMH0|Output
PA1|HEATER_PWM_3|PWMC0_PWML0|Output
PA2|MCU_STATUS_LED_1|GPIO|Output
PA3|MCU_I2C0_SDA|TWIHS0_TWD0|Bidirectional
PA4|MCU_I2C0_SCL|TWIHS0_TWCK0|Bidirectional
PA9|MCU_UART0_RX_OBC_TX|UART0_URXD0|Input
PA10|MCU_UART0_TX_OBC_RX|UART0_UTXD0|Output
PA11|MCU_IR_LED_1_PWM|PWMC0_PWMH0|Output
PA12|MCU_IR_LED_2_PWM|PWMC0_PWMH1|Output
PA14|MCU_BURNWIRE2_PWMC1_PWMH1|PWMC1_PWMH1|Output
PA19|ADC_TEMP1|AFE0_AD8|Analog input
PA20|ADC_TEMP2|AFE0_AD9|Analog input
PA21|MCU_PAC1934_INT|GPIO|Input
PA24|PM-L25_1_LIGHT_ON|GPIO|Input
PA25|PM-L25_1_DARK_ON|GPIO|Input
PA26|HEATER_PWM_4|TC0_TIOA2|Output
PA27|HEATER_PWM_1|TC0_TIOB2|Output
PA28|MCU_HD_I2C_EN|GPIO|Output
PA30|MCU_RS485_RE_DE|GPIO|Output
PA31|MCU_PC104_SPI0_CS2|SPI0_NPCS1|Input
PB0|ADC_TEMP4|AFE0_AD10|Analog input
PB2|MCU_PC104_SPI0_CS1|SPI0_NPCS0|Input
PB4|MCU_I2C1_SDA|TWIHS1_TWD1|Bidirectional
PB5|MCU_TRACESWO|TRACE/SWO or TWIHS1_TWCK1|Output
PB6|MCU_SWDIO; R97 DNP to MCU_I2C1_SCL|SWDIO only|Bidirectional
PB7|MCU_TSWCLK|SWCLK|Input
PB8|MCU_OSCIN|XOUT|Output
PB9|MCU_OSCOUT|XIN|Input
PB12|ERASE strap to GND|ERASE/GPIO|Input
PB13|MCU_SPI0_nCS_SOLE_A|GPIO|Output
PC1|MCU_CAM1_EN|GPIO|Output
PC3|MCU_RTC_CLKOUT|GPIO|Input
PC4|MCU_RTC_INT|GPIO|Input
PC7|PM-U25_2_LIGHT_ON|GPIO|Input
PC8|PM-U25_2_DARK_ON|GPIO|Input
PC9|SENSOR1_EN|GPIO|Output
PC10|SENSOR2_EN|GPIO|Output
PC12|CANRX1|MCAN1_CANRX1|Input
PC14|CANTX1|MCAN1_CANTX1|Output
PC16|PC104_I2C_IRQ1|GPIO|Input
PC17|MCU_HD4_I2C_EN|GPIO|Output
PC18|MCU_CAM2_EN|GPIO|Output
PC19|MCU_SPI0_CMD_SOLE_A|GPIO|Output
PC20|LSM6DSOX_INT|GPIO|Input
PC22|MCU_STEP_SLEEP|GPIO|Output
PC23|MCU_STEP_FAULT|GPIO|Input
PC24|MCU_SPI1_SCK|SPI1_SPCK|Output
PC25|MCU_STEP_SPI1_nCS|SPI1_NPCS0|Output
PC26|MCU_SPI1_MISO|SPI1_MISO|Input
PC27|MCU_SPI1_MOSI|SPI1_MOSI|Output
PC28|MCU_PRAM_SPI1_nCS|SPI1_NPCS1|Output
PC29|MCU_PC104_SPI0_IRQ1|GPIO|Input
PC30|MCU_PC104_SPI0_IRQ2|GPIO|Input
PC31|ADC_TEMP3|AFE1_AD6|Analog input
PD0|POW_ONOFF_STX_12V|GPIO|Output
PD1|MCU_BURNWIRE1_PWMC1_PWMH0|PWMC1_PWMH0|Output
PD2|POW_ONOFF_SLN_HD|GPIO|Output
PD3|MCU_UART4_TX|UART4_UTXD4|Output
PD4|POW_ONOFF_MOTOR|GPIO|Output
PD6|BE-A301_2_OUT1_BLACK|GPIO|Input
PD7|BE-A301_2_OUT2_WHITE|GPIO|Input
PD8|BE-A301_1_OUT1_BLACK|GPIO|Input
PD9|BE-A301_1_OUT2_WHITE|GPIO|Input
PD10|PM-U25_1_DARK_ON|GPIO|Input
PD11|PM-U25_1_LIGHT_ON|GPIO|Input
PD13|PM-L25_2_LIGHT_ON|GPIO|Input
PD14|PM-L25_2_DARK_ON|GPIO|Input
PD15|MCU_USART_RXD2|USART2_RXD2|Input
PD16|MCU_USART_TXD2|USART2_TXD2|Output
PD17|MCU_USART_SCK2|USART2_SCK2|Input/Output
PD18|MCU_UART4_RX|UART4_URXD4|Input
PD19|MCU_FRAM_nCS|GPIO|Output
PD20|MCU_PC104_SPI0_MISO|SPI0_MISO|Input/Output
PD21|MCU_PC104_SPI0_MOSI|SPI0_MOSI|Input/Output
PD22|MCU_PC104_SPI0_SCK|SPI0_SPCK|Input/Output
PD23|MCU_SENSOR1_nIRQ|GPIO|Input
PD24|MCU_SENSOR2_nIRQ|GPIO|Input
PD25|MCU_CONSOLE_RX|UART2_URXD2|Input
PD26|MCU_CONSOLE_TX|UART2_UTXD2|Output
PD27|MCU_PC104_I2C2_SDA|TWIHS2_TWD2|Bidirectional
PD28|MCU_PC104_I2C2_SCL|TWIHS2_TWCK2|Bidirectional
PE0|MCU_SPI0_nCS_SOLE_B|GPIO|Output
PE1|MCU_WD_DONE|GPIO|Output
PE2|MCU_WD_WAKE|GPIO|Input
PE3|ADC_TEMP_SENSOR|AFE1_AD10|Analog input
PE5|MCU_SPI0_CMD_SOLE_B|GPIO|Output
'@

$mux = @{}
foreach ($line in ($current -split "`n")) {
    $line = $line.Trim()
    if (-not $line) { continue }
    $parts = $line -split '\|',4
    $mux[$parts[0]] = @{Net=$parts[1];Function=$parts[2];Direction=$parts[3]}
}

$findings = @{
    'PA0' = @('Conflict','PWMC0_PWMH0 also appears on PA11 (IR LED 1); cannot command two independent duties on one channel.','Use another PWM channel/pin or implement and qualify a genuinely independent timer/GPIO waveform.','Xplained PA00 exports PWMC0_H0 to I/O; does not duplicate channel as a separate peripheral.')
    'PA1' = @('Conflict','PWMC0_PWML0 is complementary low output of the same channel 0 used by PA0/PA11. It is not an independent heater PWM.','Move heater 3 to an independent channel or qualify software/TC PWM with timing analysis.','Xplained PA01 is an I/O routing; datasheet controls PWM identity.')
    'PA11' = @('Conflict','IR LED 1 requests PWMC0_PWMH0, identical channel/output to PA0 heater 2.','Move IR LED 1 or heater 2 to an independent PWM output/channel.','Xplained routes PA11 as an available I/O; does not prove dual independent use.')
    'PA26' = @('Conditional','TC0_TIOA2 can generate a timer waveform; this is not a PWMC output.','Document TC channel 2 configuration and demonstrate independent heater 4 duty and fail-safe reset.','Evaluation board uses PA26 for external I/O, not a heater.')
    'PA27' = @('Conditional','TC0_TIOB2 can generate a timer waveform, sharing TC channel 2 counter with PA26.','Prove both heater waveforms/duties can coexist with the required frequency and safe reset state.','Evaluation board uses PA27 for camera/other I/O.')
    'PB5' = @('Conflict','PB5 is the legal TWIHS1_TWCK1 pin but currently carries TRACESWO through R94; SCL is not routed directly here.','Move SCL to PB5 and make SWO population mutually exclusive, or remap the sensor bus to another legal TWIHS instance.','Xplained PB05 is TRACE/SWO; pin sharing must be intentionally selected.')
    'PB6' = @('Incorrect','PB6 is SWDIO and has no TWIHS1_TWCK1 alternate function. R97 is DNP; fitting it would mix I2C clock with debug.','Do not use PB6 for I2C1 SCL. Re-route to PB5 or another legal clock pin; preserve SWDIO access.','Xplained PB06 is SWDIO, consistent with the datasheet.')
    'PA31' = @('Conditional','PA31 supports SPI0_NPCS1, not SPI0_NPCS0/NSS required as SPI client select.','Keep CS2 only if used as a separate GPIO/interrupt; use PB2/CS1 for SPI0 client select.','Evaluation board uses PA31 for other functions; datasheet NPCS number is authoritative.')
    'PB2' = @('Valid','PB2 supports SPI0_NPCS0/NSS and is routed to PC104 CS1 through the interface sheet.','Use PB2/H1.21 as the single SPI0 client select and verify firmware mode.','Xplained uses PB02 as an external I/O; function legality comes from datasheet.')
    'PB0' = @('Valid','ADC_TEMP4 must use AFE0_AD10 on PB0; the old workbook did not carry the current net.','Select AFE0 channel 10 in firmware and verify calibration/analog input range.','Xplained uses PB00 for a separate external function.')
    'PB8' = @('Review','Net name MCU_OSCIN is attached to PB8/XOUT, opposite the datasheet pin name.','Verify crystal pins and rename MCU_OSCIN/OSCOUT nets after native-netlist check.','Xplained connects PB08 to XOUT.')
    'PB9' = @('Review','Net name MCU_OSCOUT is attached to PB9/XIN, opposite the datasheet pin name.','Verify crystal pins and rename MCU_OSCIN/OSCOUT nets after native-netlist check.','Xplained connects PB09 to XIN.')
    'PB12' = @('Valid','PB12 is the system ERASE input at startup and is pulled low in DAL_EXP.','Verify ERASE remains low through power-up and is not inadvertently driven high by a shared circuit.','Xplained provides a deliberate ERASE jumper on PB12.')
    'PC25' = @('Valid','PC25 is SPI1_NPCS0; this is a separate SPI1 bus from PC104 SPI0.','Retain as local SPI1 select and confirm unique firmware chip-select.','Xplained uses SPI0 for its routed debug/peripheral bus; not directly equivalent.')
    'PC28' = @('Valid','PC28 is SPI1_NPCS1 for PRAM; shares SPI1 SPCK/MOSI/MISO with the step driver.','Ensure mutually exclusive chip-selects and compatible SPI mode/speed.','Different evaluation-board peripheral population.')
    'PD20' = @('Valid','PD20 supports SPI0_MISO.','For SPI client mode, verify electrical direction and PC104 master/slave timing.','Xplained uses SPI0 with other pins; datasheet validates this route.')
    'PD21' = @('Valid','PD21 supports SPI0_MOSI.','For SPI client mode, verify electrical direction and PC104 master/slave timing.','Xplained routes PD21 as a multifunction I/O.')
    'PD22' = @('Valid','PD22 supports SPI0_SPCK.','For SPI client mode, verify clock input and PC104 timing.','Xplained routes PD22 as a multifunction I/O.')
}
$datasheetChecked = @('PA0','PA1','PA3','PA4','PA9','PA10','PA11','PA12','PA14','PA19','PA20','PA26','PA27','PA31','PB0','PB2','PB4','PB5','PB6','PB7','PB8','PB9','PC12','PC14','PC24','PC25','PC26','PC27','PC28','PC31','PD1','PD3','PD15','PD16','PD17','PD18','PD20','PD21','PD22','PD25','PD26','PD27','PD28','PE3')

$excel = New-Object -ComObject Excel.Application
$excel.Visible = $false
$excel.DisplayAlerts = $false
try {
    $sourceBook = $excel.Workbooks.Open($source, 0, $true)
    $sourceSheet = $sourceBook.Worksheets.Item(1)
    $rows = @()
    for ($r=2; $r -le $sourceSheet.UsedRange.Rows.Count; $r++) {
        $number = [int]$sourceSheet.Cells.Item($r,1).Value2
        $pin = [string]$sourceSheet.Cells.Item($r,2).Text
        if (-not $pin) { continue }
        $legacy = [string]$sourceSheet.Cells.Item($r,5).Text
        $item = $mux[$pin]
        if ($null -eq $item) {
            $net='No named external net on sheet 8'
            $function='PIO/unallocated'
            $direction='Unassigned'
            $status='Netlist check'
            $finding='Former workbook assignment is not present on rev 1.1 MCU sheet; do not carry it forward.'
            $action='Confirm with native compiled netlist and mark true NC or internal connection.'
        } else {
            $net=$item.Net; $function=$item.Function; $direction=$item.Direction
            if ($function -eq 'GPIO') {
                $status='PIO legal; firmware open'
                $finding='General-purpose PIO use is legal; native connectivity, reset state and firmware direction remain unverified.'
            } elseif ($pin -in $datasheetChecked) {
                $status='Mux legal; firmware open'
                $finding='Requested alternate function appears in SAMV71 QFP144 Table 6-1; native connectivity and firmware selection remain unverified.'
            } else {
                $status='Needs mux verification'
                $finding='Function has not yet been matched to a specific Table 6-1 alternate-function entry.'
            }
            $action='Confirm native netlist, firmware mux register, reset state, and board-level direction.'
        }
        $eval='Different board application; no direct net equivalence claimed.'
        if ($findings.ContainsKey($pin)) {
            $status=$findings[$pin][0]; $finding=$findings[$pin][1]
            $action=$findings[$pin][2]; $eval=$findings[$pin][3]
        }
        $rows += ,@($number,$pin,$net,$function,$direction,$legacy,$status,$finding,$action,$eval,'SAMV71 DS60001527J Table 6-1; DAL_EXP rev1.1 sheet 8; Xplained rev12 Target MCU p5')
    }
    $sourceBook.Close($false)

    # Complete the 144-pin package by adding the 30 supply, ground, reset, reference and USB pins.
    $nonPio = @'
3|VDDOUT|+VDDCORE|Internal 1.2 V regulator output
5|VDDIN|3.3V_MCU|3.3 V regulator input
8|ADVREFN|GND|Analog reference negative
9|ADVREFP|3.3V_MCU|Analog reference positive
29|VDDCORE|+VDDCORE|Core supply
30|VDDIO|3.3V_MCU|I/O supply
33|VDDCORE|+VDDCORE|Core supply
43|VDDIO|3.3V_MCU|I/O supply
44|GND|GND|Ground
50|VDDCORE|+VDDCORE|Core supply
61|GND|GND|Ground
72|VDDIO|3.3V_MCU|I/O supply
80|VDDIO|3.3V_MCU|I/O supply
81|VDDCORE|+VDDCORE|Core supply
83|NRST|MCU_nRESET|System reset
85|TST|MCU_TST|Test select
95|GND|GND|Ground
96|VDDIO|3.3V_MCU|I/O supply
104|JTAGSEL|MCU_JTAGSEL|Debug mode select
107|VDDCORE|+VDDCORE|Core supply
115|GND|GND|Ground
123|VDDPLL|+VDDCORE|PLLA supply
134|VDDUTMII|3.3V_MCU|USB PHY interface supply
135|GND|GND|Ground
136|HSDM|Not connected|USB D-
137|HSDP|Not connected|USB D+
138|GND|GND|Ground
139|VDDUTMIC|+VDDCORE|USB PHY core supply
140|VBG|5.62k and 12pF to GND|Bandgap reference
143|VDDPLLUSB|3.3V_MCU|USB PLL supply
'@
    foreach ($line in ($nonPio -split "`n")) {
        $line=$line.Trim(); if (-not $line) { continue }
        $p=$line -split '\|',4
        $status='Power/config review'; $finding='Dedicated non-PIO pin; compare its connection with MCU-001 power/configuration review.'
        $action='Confirm native netlist, local placement and current datasheet requirements.'
        if ($p[1] -eq 'VDDOUT') { $finding='Core regulator output is connected, but no dedicated local 1uF plus 100nF pair is identified.'; $action='Add the current-datasheet VDDOUT capacitor pair and verify placement.' }
        if ($p[1] -eq 'VDDPLL' -or $p[1] -eq 'VDDUTMIC') { $finding='Direct connection lacks the Xplained rev12 ferrite plus 100nF filter.'; $action='Add or qualify an equivalent local filtered branch.' }
        $rows += ,@([int]$p[0],$p[1],$p[2],$p[3],'Dedicated pin','Not in legacy I/O workbook',$status,$finding,$action,'Xplained rev12 uses the same supply grouping; see MCU-001 for detailed filter comparison.','SAMV71 DS60001527J Table 6-1; DAL_EXP rev1.1 sheet 8; Xplained rev12 Target MCU p5')
    }
    $rows = @($rows | Sort-Object { [int]$_[0] })

    $book = $excel.Workbooks.Add()
    while ($book.Worksheets.Count -lt 4) { $book.Worksheets.Add() | Out-Null }
    $summary = $book.Worksheets.Item(1); $summary.Name='Read Me'
    $pins = $book.Worksheets.Item(2); $pins.Name='Pin Mux'
    $issues = $book.Worksheets.Item(3); $issues.Name='Critical Findings'
    $sources = $book.Worksheets.Item(4); $sources.Name='Sources'

    $summaryRows = @(
        @('DAL_EXP SAMV71Q21B-AABT pin-mux review','Rev 1.1 schematic vs DS60001527J and Xplained Ultra rev12'),
        @('Scope','All 144 package pins: 114 PIO rows plus 30 supply, ground, reference, reset and USB pins.'),
        @('Evidence boundary','PDF-based review. Native Altium netlist and firmware mux-register check still required.'),
        @('Disposition','GPIO-001 is NOT closed: I2C1 SCL route and PWM channel independence have confirmed conflicts.'),
        @('Package pin count',$rows.Count),
        @('Conflict rows',(@($rows | Where-Object { $_[6] -eq 'Conflict' }).Count)),
        @('Incorrect rows',(@($rows | Where-Object { $_[6] -eq 'Incorrect' }).Count)),
        @('Conditional rows',(@($rows | Where-Object { $_[6] -eq 'Conditional' }).Count)),
        @('Do not use','The legacy pin_configurations.xlsx is stale: PA31 and PC24-30 are examples.'),
        @('Status meaning','Mux legal / PIO legal means datasheet pin identity checked; it does not prove final electrical or firmware behavior.'),
        @('Release gate','Correct conflicts, regenerate netlist, compile firmware pinmux, and bench-test simultaneous operation.')
    )
    for ($r=0; $r -lt $summaryRows.Count; $r++) {
        $summary.Cells.Item($r+1,1).Value2=$summaryRows[$r][0]
        $summary.Cells.Item($r+1,2).Value2=[string]$summaryRows[$r][1]
    }

    $headers=@('Pin number','Pin ID','DAL_EXP rev1.1 net','Requested mux/function','Direction','Legacy workbook net','Review status','Datasheet / circuit finding','Recommended correction / test','Xplained Ultra comparison','Source')
    for ($c=0; $c -lt $headers.Count; $c++) { $pins.Cells.Item(1,$c+1).Value2=$headers[$c] }
    for ($r=0; $r -lt $rows.Count; $r++) {
        for ($c=0; $c -lt $headers.Count; $c++) { $pins.Cells.Item($r+2,$c+1).Value2=[string]$rows[$r][$c] }
    }
    $pins.ListObjects.Add(1,$pins.Range("A1:K$($rows.Count+1)"),$null,1) | Out-Null
    $pins.Range('A1:K1').Font.Bold=$true
    $pins.Range('A1:K1').Interior.Color=0xC08040
    $pins.Rows.Item(1).WrapText=$true
    $pins.Range('A:K').VerticalAlignment=-4160
    $pins.Columns.Item(1).ColumnWidth=12; $pins.Columns.Item(2).ColumnWidth=10
    $pins.Columns.Item(3).ColumnWidth=32; $pins.Columns.Item(4).ColumnWidth=24
    $pins.Columns.Item(5).ColumnWidth=17; $pins.Columns.Item(6).ColumnWidth=30
    $pins.Columns.Item(7).ColumnWidth=18; $pins.Columns.Item(8).ColumnWidth=60
    $pins.Columns.Item(9).ColumnWidth=62; $pins.Columns.Item(10).ColumnWidth=55
    $pins.Columns.Item(11).ColumnWidth=72
    $pins.Range("C2:K$($rows.Count+1)").WrapText=$true
    $pins.Range("A2:K$($rows.Count+1)").EntireRow.RowHeight=45
    $pins.Activate() | Out-Null
    $excel.ActiveWindow.SplitRow=1; $excel.ActiveWindow.FreezePanes=$true

    $issueRows=@(
        @('GPIO-001-A','PA0, PA1, PA11','PWM0 channel 0 shared: PA0 and PA11 are PWMH0; PA1 is complementary PWML0. Heater 2, heater 3 and IR LED 1 cannot be independent hardware PWM outputs.','Move loads to separate PWMC/TC resources or demonstrate qualified software PWM and safe reset.'),
        @('GPIO-001-B','PB5, PB6','I2C1 clock legal on PB5/TWCK1, but sheet uses PB5 for SWO and a DNP R97 toward PB6/SWDIO. PB6 has no TWCK1 mux.','Route SCL to PB5 with mutually exclusive SWO use, or move bus to a different legal TWIHS instance.'),
        @('GPIO-001-C','PA31, PB2','PA31 is SPI0_NPCS1, not SPI0 client NSS. PB2 is SPI0_NPCS0 and is the valid H1.21 client-select route.','Use PB2 for SPI0 client select. Treat PA31 CS2 only as separate GPIO/IRQ if needed.'),
        @('GPIO-001-D','PA26, PA27','Heater 4/1 are TC0_TIOA2/TIOB2, not PWMC outputs; both share TC channel 2.','Prove two required heater waveforms and duty ranges can coexist, including startup safe state.'),
        @('GPIO-001-E','PB8, PB9','Oscillator net names are opposite datasheet pin functions XOUT and XIN.','Verify physical crystal connection in native netlist and rename nets as appropriate.'),
        @('GPIO-001-F','All 144 pins','PDF net labels do not prove compiled native connectivity or firmware-selected peripheral A/B/C/D.','Export netlist; compare to workbook; compile pinmux configuration and run simultaneous interface tests.')
    )
    $ih=@('ID','Pins','Finding','Required closure')
    for($c=0;$c -lt $ih.Count;$c++){ $issues.Cells.Item(1,$c+1).Value2=$ih[$c] }
    for($r=0;$r -lt $issueRows.Count;$r++){for($c=0;$c -lt 4;$c++){$issues.Cells.Item($r+2,$c+1).Value2=$issueRows[$r][$c]}}
    $issues.Range('A1:D1').Font.Bold=$true; $issues.Range('A1:D1').Interior.Color=0xC08040
    $issues.Columns.Item(1).ColumnWidth=17; $issues.Columns.Item(2).ColumnWidth=22
    $issues.Columns.Item(3).ColumnWidth=100; $issues.Columns.Item(4).ColumnWidth=95
    $issues.Range('A2:D7').WrapText=$true; $issues.Range('A2:D7').EntireRow.RowHeight=70

    $sourceRows=@(
        @('DAL_EXP MCU schematic','DAL_EXP/SpaceLiin_BEE-DAL_EXP_V1.0_HW/02_schematic_pdf/BEE-DAL_EXP_V1.1.pdf','Sheet 8 of 29; dated 18-Sep-2026','Current net labels and physical pin numbers'),
        @('SAMV71 datasheet','DAL_EXP/SpaceLiin_BEE-DAL_EXP_V1.0_HW/07_REF/SAM-E70-S70-V70-V71-Family-Data-Sheet-DS60001527.pdf','DS60001527J, Table 6-1','QFP144 alternate functions and reset states'),
        @('Xplained evaluation board','DAL_EXP/SpaceLiin_BEE-DAL_EXP_V1.0_HW/07_REF/SAM V71 Xplained Ultra_design_documentation_release_rev12.pdf','Rev12 Target MCU schematic, PDF p5','Board-level pin examples; not a substitute for datasheet mux'),
        @('Xplained user guide','DAL_EXP/SpaceLiin_BEE-DAL_EXP_V1.0_HW/07_REF/Atmel-42408-SAMV71-Xplained-Ultra_User-Guide.pdf','Atmel-42408C, Sep 2015','Explains board; detailed schematic in separate design package'),
        @('Legacy workbook','DAL_EXP/SpaceLiin_BEE-DAL_EXP_V1.0_HW/07_REF/pin_configurations.xlsx','Older than released schematic','Inventory only; obsolete assignments preserved in comparison column')
    )
    $sh=@('Source','Path','Revision/location','Use')
    for($c=0;$c -lt 4;$c++){$sources.Cells.Item(1,$c+1).Value2=$sh[$c]}
    for($r=0;$r -lt $sourceRows.Count;$r++){for($c=0;$c -lt 4;$c++){$sources.Cells.Item($r+2,$c+1).Value2=$sourceRows[$r][$c]}}
    $sources.Range('A1:D1').Font.Bold=$true; $sources.Range('A1:D1').Interior.Color=0xC08040
    $sources.Columns.Item(1).ColumnWidth=27; $sources.Columns.Item(2).ColumnWidth=110
    $sources.Columns.Item(3).ColumnWidth=42; $sources.Columns.Item(4).ColumnWidth=70
    $summary.Columns.Item(1).ColumnWidth=28; $summary.Columns.Item(2).ColumnWidth=110
    $summary.Range('A1:B1').Font.Bold=$true; $summary.Range('A1:B1').Interior.Color=0xC08040
    $summary.Range('A1:B11').WrapText=$true
    $book.SaveAs($output,51)
    $book.Close($true)
    Write-Output "Created $output with $($rows.Count) package-pin rows"
} finally {
    $excel.Quit()
    [System.Runtime.InteropServices.Marshal]::ReleaseComObject($excel) | Out-Null
}
