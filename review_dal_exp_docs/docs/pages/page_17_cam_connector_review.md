# Page 17 - CAM_CONNECTOR

Purpose: review the two connector interfaces used for the required MLX90640/MLX90642 thermal arrays.

## Requirement result

J15 and J17 each provide SCL, SDA, 3.3 V and GND through independently enabled PCA9508 buffers. The electrical resources are compatible with two MLX90640/MLX90642 sensors, but the implementation remains conditional because the sheet identifies them only as `CAM` and does not define the external cable/sensor pin map.

## Issues

- PAGE-017-01: J15/J17 pin order is SCL, SDA, 3.3 V, GND. Publish the cable mapping to the selected MLX90640/MLX90642 module; do not assume a straight-through four-pin pinout.
- PAGE-017-02: MLX90640 defaults to I2C address 0x33. Because both branches join MCU I2C1, firmware must keep one PCA9508 disabled while accessing the other, or assign a controlled alternate address.
- PAGE-017-03: CAM1_EN/CAM2_EN have 10 kohm pull-downs, so both branches default isolated. Verify firmware changes EN only while the bus is idle, as required by PCA9508.
- PAGE-017-04: local MCU I2C1 is selected by populated 0 ohm links; the alternate PC/104 path is DNP. Record these assembly options and prevent simultaneous population.
- PAGE-017-05: add or justify connector-side ESD protection and calculate pull-up/bus capacitance for the cable length and required frame rate.

## Recommendations

Rename the sheet/nets for the selected thermal-array function and cross-check the cable and connector position documents.
