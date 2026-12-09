# Page 15 - HD_PUMP

Purpose: review one Bartels mp-Highdriver4 (U15, four pump outputs) and the U11 single-driver position, which can be selected as mp-Lowdriver or mp-Highdriver (one pump output).

## Requirement result

The schematic provides five pump outputs. The I2C signal routing, U11 reset level, and U15 address straps are confirmed correct as drawn. Firmware and assembled-board tests remain open; this schematic review alone does not demonstrate five-pump operation.

## Issues

- PAGE-015-01 (**Corrected**): U15 SCL and SDA are routed through buffer U16 to the corresponding U15 SCL and SDA pins. The earlier review misread the pin/net crossing in the extracted sheet text; no SCL/SDA swap is present in the schematic.
- PAGE-015-02 (**Corrected**): U11 SCL and SDA are routed through buffer U12 to the corresponding U11 SCL and SDA pins. The earlier review misread the pin/net crossing; no SCL/SDA swap is present in the schematic.
- PAGE-015-03 (**Corrected**): U11 `/RESET` is connected to GND for I2C operation. The earlier review incorrectly described this connection as undefined.
- PAGE-015-04 (**Corrected**): U15 A0 and A1 are tied to GND. The earlier review incorrectly interpreted the strap levels as high and calculated address 0x7B. Confirm the address against the fitted driver variant and perform bus readback during bring-up.
- PAGE-015-05: the 5 V supply is inside the 2.7-5.5 V driver range. U15 draws about 75 mA with all four channels active under the vendor's stated condition; U11 is specified around 40 mA average at 5 V. Include transient and conversion losses in the shared `5V_SLN_HD` budget.
- PAGE-015-06 (**Needs confirmation**): the drivers can produce up to 250 Vpp. The 504050 Pico-Lock system is rated 150 V AC RMS/DC; verify the actual waveform RMS/DC stress, PCB creepage/clearance, cable insulation, and reduced-pressure qualification rather than comparing only peak-to-peak voltage.
- PAGE-015-07: verify J6/J8/J9 polarity against the two piezo elements of every pump. These are high-voltage outputs, not ordinary logic-level pump controls.

## Recommendations

Verify the U11 fitted driver option (mp-Lowdriver or mp-Highdriver), read back each isolated driver address, and test the five outputs, commanded-off behavior, thermal shutdown recovery, EMI, and rail load. Firmware must select the matching buffer enable and add U15 four-channel support.
