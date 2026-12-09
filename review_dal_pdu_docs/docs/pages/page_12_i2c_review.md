# Page 12 - I2C

Purpose: U14 24LC04B EEPROM sits on the MCU TWI bus; U15 PCA9508 buffers a second software-controlled I2C pair to PC104.

## Verified paths

- U14 SDA/SCL connect to `MCU_I2C_SDA/SCL`; WP has a 10k pull-up controlled by `EE_WP`.
- U15 A side connects to `MCU_PCA9508_SDA/SCL`; B side reaches PC104 SDA/SCL. Both sides have schematic pull-ups and EN has a 10k pull-down.
- U15 VCCA and VCCB are both +5, so this use is buffering/isolation rather than level translation.

## Issues

- `I2C-001`: schematic R33-R36/R66-R67 pull-ups are not represented correctly in the BOM; some corresponding BOM positions are 22 ohms or 10 mΩ.
- PE6/PE7 are GPIO, not ATmega hardware TWI; firmware timing and arbitration capability are undefined.
- EEPROM addressing, write-protect policy, PCA9508 enable sequencing, total capacitance, and pull-up calculation are undocumented.

## Recommendations

Correct the BOM, define bus ownership and addresses, and measure rise/fall/LOW levels at maximum load. Enable PCA9508 only while both sides are idle as required by its operating guidance.
