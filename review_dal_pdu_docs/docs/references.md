# References

## Local controlled evidence

The design package already contains the main component datasheets in `SpaceLiinTech_BEE_DAL_PDU_HW_V1.0/07_REF`:

- TPS25947 eFuse datasheet and EVM guide
- LMR33630 and TPS55287 regulator datasheets/EVM guides
- ATmega128A datasheet summary and PICkit guide
- MCP2515 and SN65HVD232/251 family references
- MAX485 family and RS-232 SN65C3232 datasheets
- PAC1934 current monitor datasheet
- PCA9508 and 24LC04B I2C device datasheets
- TC1047A temperature sensor datasheet
- TPL5010-Q1 watchdog datasheet

## External primary reference

- [Samtec ESQ-126-14-G-D product page](https://www.samtec.com/products/esq-126-14-g-d): confirms 52 contacts, two rows, vertical through-hole construction, 2.54 mm pitch, and lists compatible mating series.

## Missing closure references

- Exact X1 16 MHz crystal datasheet and load calculation
- Connector mating part numbers and cable/stack drawings
- PC104 signal/power interface-control document
- Input transient and EMC requirements
- Rail/load current budget and thermal limits
- Firmware pin mapping, boot defaults, I2C addresses, baud rates, and U5 register configuration
- ERC, DRC, stack-up/impedance, unrouted-net, and fabrication sign-off reports

## Issues

The references are not tied to a formal design-verification matrix or immutable revision manifest.

## Recommendations

Add a requirements-to-evidence table containing source revision, checked datasheet section, calculation/report filename, reviewer, date, and closure status for every open issue.
