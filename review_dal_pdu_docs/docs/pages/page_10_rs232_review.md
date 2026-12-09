# Page 10 - RS-232

Purpose: U12 SN65C3232 should translate between ATmega USART0 logic and PC104 RS-232 levels.

## Confirmed path failure

The schematic connects `MCU_RS232_TX` through R57 to **R1IN pin 13**, whose output R1OUT pin 12 is labeled `TXD_RS232`. This is a receiver path in the wrong direction. It connects `RS232_MCU_RX` through R59 to **T1IN pin 11**, whose T1OUT pin 14 is labeled `RXD_RS232`. This is a driver path in the wrong direction.

```mermaid
flowchart LR
  MTX["MCU TX"] -->|wrong| RIN["R1IN: RS-232 input"] --> ROUT["R1OUT: logic output"] --> HTX["H1 TXD_RS232"]
  HRX["H1 RXD_RS232"] <-- TOUT["T1OUT: RS-232 output"] <-- TIN["T1IN: logic input"] <--|wrong| MRX["MCU RX"]
```

## Issues

- `IF-001`: both signal directions/electrical domains are reversed.
- BOM lists R57/R59 as 120 ohms while the schematic shows 0 ohms.
- Charge-pump capacitor reference/value mapping does not consistently match the BOM.

## Recommendations

Connect MCU TX to T1IN and T1OUT to connector TX. Connect connector RX to R1IN and R1OUT to MCU RX. Mark the unused second channel per datasheet guidance, regenerate the BOM, and scope logic and RS-232 levels end-to-end.
