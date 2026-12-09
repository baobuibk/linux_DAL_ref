# ICD v1.2 · Tra cứu payload TC/TM theo từng lệnh

Địa chỉ viết theo dạng `TYPE/ADDR` ở hệ hex. Trong các bảng, `b0` là byte đầu của **payload**, ở offset 5 của frame RS‑422. Các số nhiều byte dùng little-endian (byte thấp trước). Các ví dụ hex chỉ gồm payload. Độ dài TC/TM lấy theo ICD v1.2, còn ý nghĩa từng trường mô tả cách FSW DAL xử lý. [PDF ICD v1.2](icd/BEE-DAL_ICDr1p2_EE-TMTC.pdf)

## Danh mục lệnh

| Địa chỉ | Lệnh | Mô tả chi tiết |
|---|---|---|
| `00/00` | `ping` | [Kiểm tra liên lạc với OBC](#cmd-00-00) |
| `01/00` | `sys_info` | [Đọc thông tin và kiểm tra kết nối các board](#cmd-01-00) |
| `01/01` | `sys_rtc_cfg` | [RTC và reset board](#cmd-01-01) |
| `01/02` | `pwr_adj_cfg` | [Cấu hình điện áp VOUT của PDU](#cmd-01-02) |
| `01/03` | `pwr_en` | [Bật/tắt các đường nguồn](#cmd-01-03) |
| `01/04` | `pwr_stat` | [Đọc trạng thái và số đo nguồn](#cmd-01-04) |
| `01/05` | `sen_cfg` | [Cấu hình BME và IMU trên EXP](#cmd-01-05) |
| `01/06` | `sen_stat` | [Đọc nhiệt độ, BME, IMU và lưu lượng](#cmd-01-06) |
| `01/10` | `uvc_cfg` | [Cấu hình camera](#cmd-01-10) |
| `01/11` | `uvc_ctl` | [Điều khiển và chụp ảnh](#cmd-01-11) |
| `01/12` | `uvc_stat` | [Đọc trạng thái camera](#cmd-01-12) |
| `01/13` | `thm_cfg` | [Cấu hình heater, IR LED, profile PI và đọc nhiệt độ feedback](#cmd-01-13) |
| `01/14` | `thm_ctl` | [Điều khiển đầu ra nhiệt](#cmd-01-14) |
| `01/15` | `thm_stat` | [Đọc trạng thái sáu đầu ra và hai profile IR](#cmd-01-15) |
| `01/16` | `fld_cfg` | [Cấu hình van, lưu lượng, profile và driver bơm](#cmd-01-16) |
| `01/17` | `fld_ctl` | [Điều khiển van và bơm bằng tay](#cmd-01-17) |
| `01/18` | `fld_stat` | [Đọc trạng thái van và bơm](#cmd-01-18) |
| `01/19` | `rba_cfg` | [Đặt và đọc lại mode, cấu hình và limit](#cmd-01-19) |
| `01/1A` | `rba_ctl` | [Điều khiển động cơ và DRV8910](#cmd-01-1a) |
| `01/1B` | `rba_stat` | [Đọc trạng thái cả hai động cơ](#cmd-01-1b) |
| `01/20` | `lev_calib` |  |
| `01/21` | `lev_cfg` |  |
| `01/22` | `lev_ctl` |  |
| `01/23` | `lev_stat` |  |
| `02/00` | `exp_stat` | [Trạng thái và cờ của thí nghiệm](#cmd-02-00) |
| `02/01` | `exp_cfg` | [Nhóm cấu hình, profile và phản hồi GET/SET](#cmd-02-01) |
| `02/02` | `exp_ctl` | [Thao tác và chọn case/preset](#cmd-02-02) |
| `02/03` | `thp_cfg` | Chưa triển khai (ERR 03). |
| `02/04` | `thp_en` | Chưa triển khai (ERR 03). |
| `02/05` | `mon_cfg` |  |
| `02/06` | `mon_en` |  |
| `02/07` | `rsv_op1` |  |
| `02/08` | `rsv_op2` |  |
| `02/09` | `rsv_op3` |  |
| `03/00` | `dat_lst` | [Đếm file theo bộ lọc nhãn](#cmd-03-00) |
| `03/01` | `dat_sel` | [Chọn file và đọc thông tin](#cmd-03-01) |
| `03/02` | `dat_get` | [Đọc một khối dữ liệu](#cmd-03-02) |
| `03/03` | `dat_des` | [Bỏ chọn file](#cmd-03-03) |
| `03/04` | `dat_del` | [Xóa file theo loại và chỉ số](#cmd-03-04) |
| `03/05` | `dat_mrk` | [Gắn hoặc bỏ nhãn của file](#cmd-03-05) |
| `04/00` | `tm_get` |  |
| `04/01` | `tm_cfg` |  |

<a id="cmd-00-00"></a>

## 00/00 · ping — kiểm tra liên lạc với OBC

| Chiều | LENGTH | Payload |
|---|---:|---|
| TC · `ping` | 0 | Rỗng. CRC của payload rỗng là `FF FF` |
| TM ACK | 4 | b0–3: U32 LE, số giây kể từ khi OBC khởi động. FSW lấy phần giây nguyên của `/proc/uptime`; nếu đọc thất bại thì trả 0 |

Ví dụ TM `10 0E 00 00` nghĩa là OBC đã chạy **3600 giây**. Ngay cả khi uptime bằng 0, nhận được TM ACK hợp lệ vẫn xác nhận FSW đã trả lời. [Frame 00/00](../dal_obc_fsw/docs/icd1.2.md#cmd-00-00-frame)

<a id="cmd-01-00"></a>

## 01/00 · sys_info — đọc thông tin và kiểm tra kết nối PDU, EXP, OBC

Empty GET returns the existing identity report (schema 1). The one-byte TC `01` starts the peripheral self-test. DAL assigns `02` to a status query on the same address. Start during a running job returns its current summary. Status never starts a job. Console forms are `sys_info`, `sys_info self_test` and `sys_info self_test status`.

The self-test TM has 96 bytes, schema 2. All multi-byte integers are little-endian.

| Bytes | Meaning |
|---|---|
| 0–3 | Schema 2, state (0 idle, 1 running, 2 pass, 3 fail, 4 incomplete), current board (1 OBC, 2 EXP, 3 PDU), current inventory ID (one-based) |
| 4–11 | Run ID and start UTC epoch, U32 each |
| 12–35 | Three 8-byte records in OBC, EXP, PDU order. Each contains total, done, OK, fail, missing, blocked, unsupported and first issue ID (zero if none). |
| 36–47 | Per-board U32 issue masks. Bits 0–16 correspond to board link, sensor sample, RTC, reserved, USB, MIPI, EXP device ACK, EXP RTC, PSRAM ID, DRV8910 model ID, limit input, PDU temperature, PDU PAC, TPS, unavailable readback, reserved and FPGA ID. |
| 48–67 | CSV basename, ASCII, zero padded |
| 68 | CSV state (0 none, 1 writing, 2 saved, 3 error) |
| 69–88 | Current device name, ASCII, zero padded |
| 89–95 | Reserved, zero |

Use **SYSTEM → Self-test → Run self-test**. **Read status** retrieves the latest run from the current FSW process. Reports persist under `/home/bee/data/self_test/` (or `$DAL_DATA_DIR/self_test/`) and appear as HK in `dat_lst`. One English CSV row per physical device or input gives `board,device,test,value,status`. For MIPI1 and MIPI2, the test isolates each powered board in turn and reads the TCA6416 configuration (0x20) and the selected AR2020 chip ID (0x36, expected 0x0653). If AR2020 does not acknowledge and both TCA6416 ports are still inputs (0xFF), FSW temporarily selects sensor 0 and PCA9544 lane 0, retries the ID read and restores the previous hardware register values. A failed lane-register read yields `lane70`; a failed sensor selection yields `select0`. FSW restores the initial board selector and buffers after both probes. CSV values include `20+36` for OK, `nack20` or `nack36` for MISS, `id36`, `io20`, `io36` or `restore` for FAIL, and `power_off`, `lock`, `gpio`, `route` or `bus` for BLOCK. For USB1–USB4 the test selects each camera, captures one JPEG and restores its previous route and power. The capture waits up to 60 seconds for the USB lock. An OK capture records its JPEG basename in the value column; a failed capture records FAIL and the test continues. Samples are stored beside the report as `ST_MMDDHHMMSSU1.jpg` through `ST_MMDDHHMMSSU4.jpg` and appear as SCI1. The shared UTC timestamp matches the report (ST_MMDDHHMMSS.csv). The OBC RTC row contains UTC read from /dev/rtc2 (YYYY-MM-DDTHH:MM:SSZ). The OBC FPGA chip_id row contains the 57-bit Device DNA from GET_ID, as 0x followed by 15 hexadecimal digits. Both values are empty if the check is blocked or fails. OBC BoardTemp is in degrees Celsius. The OBC BME688 row gives temperature (°C), pressure (Pa), humidity (% RH) and gas resistance (ohms, NA if unavailable). PAC-U6 and PAC-U2 each have four channel rows with the rail name, voltage (V) and signed current (A). For NTC rows on OBC, EXP and PDU, a valid sample records the temperature in degrees Celsius with two decimal places in the value column. An unavailable or invalid reading leaves the value empty. For presence checks, value 1 records positive evidence and 0 an address NACK or missing enumeration. An inaccessible rail, route or stale sample yields BLOCK. Outputs without independent readback yield UNSUP. U35 is checked by reading its configuration register. FPGA is checked with GET_ID on its idle UART. A failed read or missing device yields FAIL for the run. Blocked or unsupported checks alone yield INCOMPLETE. A CSV error is visible independently at byte 68.

### TM · header 12 byte

| Byte TM | Kiểu | Ý nghĩa trong FSW |
|---|---|---|
| b0 | U8 | Phiên bản bố cục báo cáo, hiện bằng 1 |
| b1 | U8 | Số bản ghi board, hiện bằng 3 |
| b2 | U8 | Mask online: bit 0 = PDU, bit 1 = EXP, bit 2 = OBC. Bit bằng 1 khi có thông tin nhận dạng; FSW luôn đặt bit OBC. Bit 3–7 bằng 0 |
| b3 | U8 | 0: SD unavailable. Otherwise unit = 2^(b3−1) bytes. |
| b4–7 | U32 LE | Giờ hệ thống OBC lúc lập báo cáo, tính bằng giây Unix UTC |
| b8–11 | U16 LE × 2 | Mounted SD data partition: used, then size, in the unit above. |

### TM · ba bản ghi board, mỗi bản ghi 28 byte

| Trường | PDU | EXP | OBC | Cách đọc |
|---|---|---|---|---|
| ID | b12 | b40 | b68 | U8: 01 = PDU, 02 = EXP, 03 = OBC |
| Online | b13 | b41 | b69 | U8: 1 = online, 0 = chưa lấy được thông tin nhận dạng |
| Phiên bản phần cứng | b14–16 | b42–44 | b70–72 | Ba U8 theo thứ tự major, minor, patch |
| Phiên bản firmware/FSW | b17–19 | b45–47 | b73–75 | Ba U8 theo cùng thứ tự |
| Build ID | b20–39 | b48–67 | b76–95 | 20 byte ký tự, đọc tới byte 00 đầu tiên hoặc hết 20 byte |

FSW lấy phiên bản phần cứng PDU từ hằng số khi build; nếu truy vấn PDU thất bại, ba byte phiên bản firmware là `FF FF FF`. Với EXP, cả sáu byte phiên bản là `FF` khi thiếu nhận dạng CSP. OBC dùng phiên bản cục bộ và hiện để trống Build ID. Bản ghi của board offline vẫn chiếm đủ 28 byte.

Ví dụ GET bắt đầu bằng `01 03 05 00` khi PDU và OBC online.

<a id="cmd-01-01"></a>

## 01/01 · sys_rtc_cfg — RTC và reset board

| Chiều | LENGTH | Payload |
|---|---:|---|
| TC GET · `sys_rtc_cfg` | 0 | Rỗng |
| TC SET · `sys_rtc_cfg <epoch>` | 4 | b0–3: U32 LE, số giây kể từ 1970-01-01 00:00:00 UTC |
| TM của GET hoặc SET | 4 | b0–3: U32 LE, giờ hệ thống OBC đọc lại, cùng đơn vị |

Ví dụ `sys_rtc_cfg 1735689600` gửi `80 85 74 67`, tương ứng **2025-01-01 00:00:00 UTC**. Với `sys_rtc_cfg now`, bộ xử lý lệnh console lấy epoch hiện tại và đóng gói thành bốn byte theo cùng cách.

Trên OBC, SET đặt đồng hồ hệ thống Linux rồi thử ghi RTC phần cứng. Nếu đặt giờ Linux thất bại, FSW trả lỗi. TM thành công xác nhận giờ hệ thống đọc lại; FSW hiện không báo kết quả ghi RTC phần cứng trong TM. [Frame 01/01](../dal_obc_fsw/docs/icd1.2.md#cmd-01-01-frame)

DAL also accepts an **8-byte TC extension** on this address. Bytes 0 and 1 select the object and action. Bytes 2–3 are reserved and must be zero. The PDF defines the original 0- and 4-byte RTC requests. A 4-byte request always remains an epoch.

| b0 object | b1 action | b4–7 (U32 LE) | Console arguments after `sys_rtc_cfg` |
|---|---|---|---|
| 01 OBC_RTC | 00 GET | 0 | `rtc get` |
| 01 OBC_RTC | 01 SET | Unix epoch | `rtc set <epoch>` |
| 02 OBC_Reboot | 01 REBOOT | 0 | `obc reboot` |
| 03 EXP_Reset | 01 RESET | 0 | `exp reset` |
| 04 PDU_Reset | 01 RESET | 0 | `pdu reset` |
| 04 PDU_Reset | 02 ENTER BOOTLOADER | 0 | `pdu bootloader` |

A successful TM carries the OBC epoch in four bytes. For reboot/reset it acknowledges dispatch. Verify board startup separately. PDU application reset requires firmware supporting Modbus holding offset 59 with key `0xA501`. The existing bootloader action uses `0xB007`.


<a id="cmd-01-02"></a>

## 01/02 · pwr_adj_cfg — đọc hoặc đặt điện áp VOUT của PDU

**TC GET 0 byte · TC SET 8 byte · TM thành công 8 byte.** Lệnh này luôn nhắm tới VOUT điều chỉnh được trên PDU. Điện áp đặt và điện áp đo là hai trường riêng trong TM.

| Byte TC | GET | SET |
|---|---|---|
| b0–1 | Payload rỗng | U16 LE, điện áp đích 800–20000 mV |
| b2–7 | | Sáu byte dự phòng, gửi 00 |

Ví dụ `pwr_adj_cfg set 12000` gửi `E0 2E 00 00 00 00 00 00` vì 12000 = 0x2EE0. Để chỉ đọc, gửi `pwr_adj_cfg get` với LENGTH = 0. FSW lấy GET từ cache PDU. Với SET, FSW ghi setpoint qua Modbus rồi đọc lại. PDU xử lý trình tự cấp nguồn TRANS cho TPS55287.

| Byte TM | Kiểu | Trường | Điều kiện sử dụng |
|---|---|---|---|
| b0–1 | U16 LE | Setpoint đọc lại, mV | Bit 2 của flags = 1 |
| b2–3 | U16 LE | Điện áp VOUT đo được, mV | Bit 3 = 1 |
| b4–5 | U16 LE | Dòng VOUT đo được, mA | Bit 4 = 1 |
| b6–7 | U16 LE | Flags | Giải mã theo bảng dưới |

| Bit flags | Ý nghĩa khi bằng 1 |
|---|---|
| 0 | TRANS đang ON. Để kiểm tra tính hợp lệ của trạng thái TRANS, đọc trailer của 01/04 |
| 1 | VOUT đang ON. Chỉ diễn giải khi bit 5 bằng 1 |
| 2 / 3 / 4 | Lần lượt xác nhận setpoint / điện áp đo / dòng đo hợp lệ |
| 5 | Đã đọc được trạng thái bật/tắt VOUT |
| 6–15 | Dự phòng, hiện bằng 0 |

Ví dụ TM `E0 2E C2 2E FA 00 3F 00` cho biết setpoint **12000 mV**, điện áp đo **11970 mV**, dòng **250 mA**, TRANS và VOUT đều ON. Trường số liệu thiếu dùng `FF FF`; hãy kiểm tra bit hợp lệ trước khi hiển thị. Khi TRANS tắt và bit 5 bằng 0, trạng thái VOUT là **chưa xác định**. [Frame 01/02](../dal_obc_fsw/docs/icd1.2.md#cmd-01-02-frame)

<a id="cmd-01-03"></a>

## 01/03 · pwr_en — bật/tắt các đường nguồn OBC, EXP và PDU

**TC GET 0 byte · TC SET 2 byte · TM thành công 2 byte.** Hai byte `b0–b1` tạo thành một U16 LE. Bit 0–12 có cùng ánh xạ đường nguồn ở cả hai chiều. Trong TC, đặt một bit bằng 1 để **chọn** đường đó. Trong TM, giá trị 1 tại cùng vị trí nghĩa là đường đó được báo **ON**.

| Bit trong U16 | Board | Đường nguồn theo thứ tự bit tăng dần |
|---|---|---|
| 0, 1 | OBC | AI, FPGA |
| 2, 3, 4, 5 | OBC | USB1, USB2, USB3, USB4 |
| 6, 7 | OBC | MIPI1, MIPI2 |
| 8, 9, 10 | EXP | 12V_EXP, SLN_HD, MOTOR |
| 11, 12 | PDU | VOUT, TRANS |

| Bit | TC SET | TM của GET hoặc SET |
|---|---|---|
| 13 | Trạng thái yêu cầu chung cho mọi đường được chọn: 1 = ON, 0 = OFF | 1 = đủ trạng thái của 8 đường OBC |
| 14 | 1 = force OFF. Chỉ hợp lệ khi bit 13 = 0 và toàn bộ đường được chọn thuộc EXP | 1 = đủ trạng thái của 3 đường EXP |
| 15 | Dự phòng, bắt buộc bằng 0 | 1 = đủ trạng thái của 2 đường PDU |

| Lệnh console | Cách ghép TC | Payload TC |
|---|---|---|
| `pwr_en get` | GET | Rỗng |
| `pwr_en on 0x2` | Bit 1 chọn FPGA, bit 13 yêu cầu ON | `02 20` |
| `pwr_en on 0x1000` | Bit 12 chọn PDU TRANS, bit 13 yêu cầu ON | `00 30` |
| `pwr_en off 0x400` | Bit 10 chọn EXP MOTOR, bit 13 bằng 0 | `00 04` |
| `pwr_en off 0x400 force` | Bit 10 chọn EXP MOTOR, bit 14 yêu cầu force OFF | `00 44` |

Ví dụ TM `02 F0` là word `0xF002`: FPGA và TRANS đang ON, ba bit hợp lệ của OBC/EXP/PDU đều bằng 1. Nếu bit hợp lệ của một board bằng 0, một rail có bit trạng thái bằng 0 trên board đó vẫn có thể là **chưa đọc được**. Dùng `pwr_stat enable` để kiểm tra từng rail. Với EXP, readback sau SET dùng trạng thái `requested` do MCU báo; muốn kiểm tra điện áp thực, dùng `pwr_stat monitor`.

SET phải chọn ít nhất một đường. Nhiều đường trong cùng TC nhận cùng một giá trị ON/OFF. Khi SET nhiều board và một board lỗi, các thay đổi đã thực hiện trên các board trước có thể vẫn còn hiệu lực. [Frame 01/03](../dal_obc_fsw/docs/icd1.2.md#cmd-01-03-frame)

<a id="cmd-01-04"></a>

## 01/04 · pwr_stat — đọc trạng thái và số đo nguồn

**TC luôn có 1 byte. TM dài tối đa 200 byte theo ICD; FSW hiện trả 22–184 byte.** Byte TC `b0` chọn loại báo cáo cho cả OBC, EXP và PDU. Đặc biệt, `pwr_stat all` gửi một byte `00`.

| b0 TC | Lệnh console | Bản ghi được trả | Độ dài payload TM |
|---|---|---|---|
| 00 | `pwr_stat all` | Toàn bộ 27 nguồn | 184 byte |
| 01 | `pwr_stat monitor` | 16 nguồn có chức năng đo điện áp | 118 byte |
| 02 | `pwr_stat enable` | 13 nguồn điều khiển được | 100 byte |
| 03 | `pwr_stat error` | Nguồn thiếu số đo hoặc trạng thái dự kiến | 22–184 byte |

### TM · header 6 byte + K bản ghi × 6 byte + trailer PDU 16 byte

| Byte payload | Kiểu | Ý nghĩa |
|---|---|---|
| b0 | U8 | Selector đã gửi, 0–3 |
| b1 | U8 | Phiên bản bố cục báo cáo, hiện là 2 |
| b2–3 | U16 LE | K, số bản ghi nguồn |
| b4–5 | U16 LE | Cờ thiếu dữ liệu trên **toàn bộ** nguồn: bit 0 thiếu điện áp, bit 1 thiếu dòng, bit 2 thiếu trạng thái điều khiển. Bit 15 luôn bằng 1 vì phần tổng hợp này chưa cung cấp toàn bộ latch lỗi phần cứng. Các bit khác bằng 0 |

Với bản ghi thứ `i` (đếm từ 0), đặt `R = 6 + 6 × i`. Nguồn được sắp theo board rồi theo index.

| Byte tương đối | Kiểu | Trường |
|---|---|---|
| R+0…1 | U16 LE | Descriptor: bit 0–3 = index nguồn trên board, bit 4–6 = board (3 OBC, 4 EXP, 5 PDU) |
| | | Bit 7 = biết trạng thái điều khiển, bit 8 = ON (đọc cùng bit 7), bit 9 = điện áp hợp lệ, bit 10 = dòng hợp lệ, bit 11 = dữ liệu mới, bit 12–15 dự phòng |
| R+2…3 | U16 LE | Điện áp mV; bằng 0 khi thiếu |
| R+4…5 | I16 LE | Dòng mA có dấu; bằng 0 khi thiếu |

**Bản đồ index trong descriptor** dùng số cục bộ của từng board. Ví dụ FPGA power là **index 9** trong báo cáo OBC của `pwr_stat`, còn `pwr_en` dùng **bit 1** để bật/tắt FPGA.

| Board | Index | Nguồn theo thứ tự tăng dần |
|---|---|---|
| OBC (3) | 0–7 | 5V_SAMA7, 5V_FPGA, 3V3, 5V_AI, PMIC_3V3, PMIC_DDR_1V35, PMIC_CORE_1V15, PMIC_CPU_1V15 |
| OBC (3) | 8–15 | AI, FPGA, USB1–4, MIPI1–2 (trạng thái công tắc) |
| EXP (4) | 0–3 | 12V_MOTOR, 12V_EXP, 5V_EXP, 5V_SLN_HD (số đo PAC1934) |
| EXP (4) | 4–6 | 12V_EXP, SLN_HD, MOTOR (trạng thái điều khiển) |
| PDU (5) | 0–3 | VOUT, TRANS, INPUT_12V, INPUT_5V. Hai nguồn đầu có dòng và trạng thái điều khiển; hai đầu vào chỉ có điện áp |

Ví dụ bản ghi `D0 0F C2 2E FA 00`: descriptor `0x0FD0` là PDU (5), index 0 (VOUT). Các bit 7–11 đều bật, tức VOUT đã xác nhận ON, dữ liệu mới, điện áp **11970 mV** và dòng **250 mA** đều hợp lệ. Nếu bit 9 hoặc 10 bằng 0, hiển thị N/A cho số đo tương ứng.

### TM · trailer PDU luôn có mặt

Đặt `T = 6 + 6 × K`. Tổng độ dài payload phải bằng `T + 16`. Khi `error` trả K = 0, trailer bắt đầu ngay tại b6.

| Byte tương đối | Kiểu | Trường |
|---|---|---|
| T+0…1 | U16 LE | Validity mask: bit 0 có status flags, 1 có mode, 2 có nhiệt độ, 3 biết trạng thái TRANS, 4 biết trạng thái VOUT, 5 có setpoint, 6 đọc được khối thanh ghi đo rail |
| T+2…3 | U16 LE | Status flags PDU (Modbus input register 20): bit 0 heartbeat LED, 1 TRANS ON, 2 lỗi eFuse TRANS, 3 lỗi eFuse MCU, 4 latch lỗi TRANS, 5 latch lỗi MCU, 6 sai lệch setpoint |
| T+4 | U8 | Mode: 0 NORMAL, 1 MANUAL, 2 WARNING, 3 ERROR |
| T+5 | U8 | TPS55287: 0 UNKNOWN, 1 UNPOWERED, 2 STARTING, 3 READY, 4 COMM_ERROR |
| T+6…7 | I16 LE | Nhiệt độ board, đơn vị 0,1 °C, có dấu |
| T+8…11 | U32 LE | Tuổi mẫu PDU, ms; `FF FF FF FF` khi chưa có mẫu |
| T+12…13 | U16 LE | Setpoint VOUT, mV; kiểm tra validity bit 5 |
| T+14…15 | U16 LE | Dự phòng, bằng 0 |

Ví dụ trailer `4F 00 00 00 00 01 FA 00 E8 03 00 00 FF FF 00 00`: TRANS có trạng thái hợp lệ và đang OFF, TPS = **UNPOWERED**, nhiệt độ board **25,0 °C**, tuổi mẫu **1000 ms**. VOUT enable và setpoint chưa xác định (validity bit 4 và 5 bằng 0). Đây là trạng thái dự kiến khi TRANS tắt. Để chẩn đoán latch của riêng PDU, đọc **T+2…3** khi validity bit 0 bật; chẳng hạn `20 00` ở trường đó là latch lỗi MCU. [Frame 01/04](../dal_obc_fsw/docs/icd1.2.md#cmd-01-04-frame)

<a id="cmd-01-05"></a>

## 01/05 · sen_cfg — cấu hình BME và IMU trên EXP

**TC GET 0 byte · TC SET 8 byte · TM thành công 8 byte.** Với `sen_cfg get`, đặt LENGTH = 0 và gửi thẳng CRC sau LENGTH. FSW đọc cấu hình của **cả hai** cảm biến qua UART EXP. Với SET, `b0` chọn đúng một cảm biến và `b1` chọn thao tác. ICD quy định độ dài; cách gán byte và mã tham số dưới đây là của DAL.

### TC SET · chọn một hàng và gửi đủ tám byte

| b0 · cảm biến | b1 · thao tác | b2 | b3 | b4 | b5 | b6–7 |
|---|---|---|---|---|---|---|
| 01 BME688 | 00 cấu hình | Oversampling nhiệt độ | Oversampling áp suất | Oversampling độ ẩm | Mã bộ lọc | 00 00 |
| 02 IMU | 00 gia tốc kế | Mã tốc độ lấy mẫu | Mã thang gia tốc | 00 | 00 | 00 00 |
| 02 IMU | 01 con quay | Mã tốc độ lấy mẫu | Mã thang vận tốc góc | 00 | 00 | 00 00 |
| 02 IMU | 02 phát hiện rơi tự do | Mã ngưỡng 0–7 | Mã thời lượng 0–63 | 00 | 00 | 00 00 |
| 02 IMU | 03 phát hiện đánh thức | Mã ngưỡng 0–63 | Mã thời lượng 0–3 | 00 | 00 | 00 00 |

| Tham số | Giá trị tương ứng với mã theo thứ tự tăng dần |
|---|---|
| Oversampling BME | Mã 1–5 → 1×, 2×, 4×, 8×, 16×. SET yêu cầu cả ba kênh dùng mã 1–5; khi đọc lại, mã 0 biểu thị bỏ qua kênh |
| Bộ lọc BME | Mã 0–7 → hệ số 0 (tắt), 1, 3, 7, 15, 31, 63, 127 |
| Tốc độ lấy mẫu IMU | Mã 0–7 → tắt, 12,5 Hz, 26 Hz, 52 Hz, 104 Hz, 208 Hz, 416 Hz, 833 Hz |
| Thang gia tốc | Mã 0–3 → ±2 g, ±16 g, ±4 g, ±8 g |
| Thang vận tốc góc | Mã 0–4 → ±125, ±250, ±500, ±1000, ±2000 °/s |

Ví dụ `sen_cfg set imu accel 104hz 4g` gửi `02 00 04 02 00 00 00 00`. FSW đợi EXP hoàn tất thao tác rồi đọc lại. SET thành công khi dữ liệu đọc lại của cảm biến đã chọn hợp lệ và các tham số vừa đặt khớp với yêu cầu.

### TM của GET và SET · cấu hình đọc lại của hai cảm biến

| Byte TM | Các trường theo số bit (bit 0 thấp nhất) |
|---|---|
| b0 | 0–2 mã oversampling nhiệt độ BME; 3–5 mã oversampling áp suất; 6 cấu hình BME hợp lệ; 7 dự phòng |
| b1 | 0–2 mã oversampling độ ẩm BME; 3–5 mã bộ lọc; 6–7 dự phòng |
| b2 | 0–2 tốc độ lấy mẫu gia tốc; 3–4 thang gia tốc; 5–7 tốc độ lấy mẫu con quay |
| b3 | 0–2 thang vận tốc góc; 3–7 dự phòng |
| b4 | 0–5 thời lượng rơi tự do; 6–7 thời lượng đánh thức |
| b5 | 0–5 ngưỡng đánh thức; 6–7 dự phòng |
| b6 | 0–2 ngưỡng rơi tự do; 3–4 dự phòng; 5 cấu hình IMU hợp lệ; 6–7 dự phòng |
| b7 | Dự phòng, bằng 00 |

Ví dụ TM `00 00 14 00 00 00 20 00` có bit 5 của b6 bằng 1. Gia tốc kế có mã tốc độ 4 (104 Hz) và mã thang 2 (±4 g). Bit 6 của b0 bằng 0 nên phần cấu hình BME chưa có dữ liệu đọc lại hợp lệ. Hai cờ hợp lệ độc lập. [Frame 01/05](../dal_obc_fsw/docs/icd1.2.md#cmd-01-05-frame)

<a id="cmd-01-06"></a>

## 01/06 · sen_stat — đọc số đo cảm biến

**TC 1 byte · TM tối đa 200 byte theo PDF.** TC luôn chứa `b0`, kể cả khi yêu cầu tất cả số đo. FSW lấy dữ liệu từ các bản ghi gần nhất trên OBC, EXP và PDU. Bảng dưới cho biết chính xác độ dài TM hiện tại và thứ tự giải mã.

| b0 TC | Lệnh console | Độ dài TM | Các giá trị I16 theo thứ tự, sau mask của nhóm |
|---|---|---:|---|
| 00 | `sen_stat all` | 58 byte | Ghép bốn nhóm bên dưới. Mask nhiệt độ bắt đầu tại b0, BME tại b24, IMU tại b32, flow tại b48 |
| 01 | `sen_stat temperature` | 24 byte | Nhiệt độ board OBC, OBC NTC1–4, board PDU, board EXP, EXP NTC1–4. Mỗi đơn vị bằng 0,01 °C |
| 02 | `sen_stat bme` | 8 byte | EXP BME: nhiệt độ (0,01 °C), áp suất (10 Pa), độ ẩm (0,01 %RH) |
| 03 | `sen_stat imu` | 16 byte | EXP IMU: nhiệt độ (0,01 °C), gia tốc X/Y/Z (mg), vận tốc góc X/Y/Z (°/s) |
| 04 | `sen_stat flow` | 10 byte | EXP: lưu lượng SLF1 (µL/min), nhiệt độ SLF1 (0,01 °C), lưu lượng SLF2, nhiệt độ SLF2, cùng đơn vị tương ứng |

**Cách đọc một nhóm.** Hai byte đầu nhóm là mask hợp lệ U16 LE. Đánh số các giá trị trong hàng từ `i = 0`. Bit `i` bằng 1 cho biết giá trị tại offset `2 + 2 × i` tính từ đầu nhóm hợp lệ. Mỗi giá trị chiếm hai byte I16 LE. Khi mẫu thiếu, quá hạn hoặc ngoài miền biểu diễn, FSW xóa bit tương ứng và ghi `00 80` (−32768). Với báo cáo `all`, bắt đầu đếm bit lại từ 0 ở mỗi mask.

Ví dụ `sen_stat bme` gửi TC `02`. TM minh họa `07 00 C4 09 10 27 94 11` có mask `0x0007` (đủ ba giá trị), nhiệt độ 2500 × 0,01 = **25,00 °C**, áp suất 10000 × 10 = **100000 Pa**, độ ẩm 4500 × 0,01 = **45,00 %RH**. [Frame 01/06](../dal_obc_fsw/docs/icd1.2.md#cmd-01-06-frame)

<a id="cmd-01-10"></a>

## 01/10 · uvc_cfg — cấu hình một camera

**TC GET có 0 byte, TC SET có 32 byte, TM thành công có 32 byte.** GET gửi payload rỗng và trả cấu hình USB camera 1. SET dành bốn byte đầu để chọn đối tượng, rồi dành 28 byte tiếp theo cho cấu hình của đối tượng đó.

| Byte TC SET | Ý nghĩa | USB trên OBC | MIPI trên OBC | IR trên EXP |
|---|---|---|---|---|
| b0 | Loại camera | 1 = USB | 2 = MIPI | 3 = IR |
| b1 | Camera hoặc board | Camera 1–4 | Board 1–2 | Camera 0–1 |
| b2 | Sensor trên board | 0 | Sensor 0–3 | 0 |
| b3 | Thao tác cấu hình | 1 = áp dụng cấu hình | 1 = chọn tuyến | 1 = áp dụng cấu hình |

### USB · b4–b31

`b4–b5` chứa mask U16. Bật bit tương ứng với mỗi trường muốn cập nhật. TM trả cấu hình USB hiệu lực theo cùng bố cục.

| Byte | Bit trong mask | Kiểu | Trường |
|---|---:|---|---|
| b6 | 0 | U8 | Format. Gửi 1 cho MJPG khi chọn trường này, còn lại gửi 0 |
| b7 | | U8 | Dự phòng, gửi 0 |
| b8–9 | 1 | U16 | Chiều rộng, pixel |
| b10–11 | 2 | U16 | Chiều cao, pixel |
| b12–13 / b14–15 | 3 | U16 / U16 | Tử số / mẫu số của FPS |
| b16 | 4 | U8 | Exposure mode, 0 tự động, 1 thủ công |
| b17–20 | 5 | U32 | Thời gian phơi sáng, đơn vị 100 µs |
| b21–22 | 6 | U16 | Gain |
| b23 | 7 | U8 | Autofocus, 0 tắt, 1 bật |
| b24–25 | 8 | U16 | Focus |
| b26 | 9 | U8 | Cân bằng trắng tự động, 0 tắt, 1 bật |
| b27–28 | 10 | U16 | Nhiệt độ màu cân bằng trắng, K |
| b29–30 | 11 | I16 | Brightness, có dấu |
| b31 | 12 | U8 | Duty LED khi chụp, 0–100% |

Ví dụ đặt riêng duty LED của USB camera 2 thành 40%. Header là `01 02 00 01`, mask là `00 10` (bit 12), `b6–b30` bằng 0 và `b31 = 28` hex.

### MIPI · b4–b31

`b4–b7` là request ID U32 khác 0. `b8–b31` gồm 24 byte dự phòng bằng 0. TM lặp lại 32 byte khi FSW nhận yêu cầu chọn tuyến. Đọc `uvc_stat` để biết khi nào tác vụ hoàn tất.

Trong DALTUI, chọn board và sensor, bật **Power (selected)** rồi nhấn **Capture PNG**. Lệnh chụp `01/11` tự chọn tuyến. Chỉ dùng cấu hình chọn tuyến riêng qua console khi cần, ví dụ `uvc_cfg mipi 2 3 route 1000`.

### IR · b4–b31

| Byte | Kiểu | Trường |
|---|---|---|
| b4 | U8 | Model, 1 = MLX90640, 2 = MLX90642 |
| b5 | U8 | Địa chỉ I²C 7-bit, 0x08–0x77. Địa chỉ 51 thập phân là 0x33 |
| b6 | U8 | Kiểu pixel, 1 = int16, 2 = float32 |
| b7 | U8 | Refresh rate, 2, 4, 8 hoặc 16 Hz |
| b8–9 | U16 | Emissivity × 1000, từ 100 đến 1000 |
| b10–31 | 22 byte | Dự phòng, gửi 0 |

Ví dụ `uvc_cfg ir 0 set mlx90640 51 float32 8 950` có 10 byte đầu `03 00 00 01 01 33 02 08 B6 03`, tiếp theo là 22 byte `00`. Hai byte `B6 03` biểu diễn 950, tương ứng emissivity 0,950. FSW trả lại payload sau khi EXP xác nhận cấu hình. Khởi tạo lại camera trước khi chụp. [Bảng frame 01/10](../dal_obc_fsw/docs/icd1.2.md#cmd-01-10-frame)

<a id="cmd-01-11"></a>

## 01/11 · uvc_ctl — điều khiển và chụp ảnh

**TC có 8 byte, TM thành công có 4 byte.** Mỗi TC chọn một đối tượng và một thao tác. Dùng một request ID mới cho mỗi thao tác mới.

| Byte TC | Ý nghĩa | USB trên OBC | MIPI trên OBC | IR trên EXP |
|---|---|---|---|---|
| b0 | Loại camera | 1 | 2 | 3 |
| b1 | Camera hoặc board | Camera 1–4 | Board 1–2 | Camera 0–1 |
| b2 | Sensor trên board | 0 | Sensor 0–3 | 0 |
| b3 | Hành động | 1 = chụp JPEG | 1 = chọn tuyến và chụp RAW + PNG | 1 = chụp, 2 = khởi tạo, 3 = bật I²C buffer, 4 = tắt I²C buffer |
| b4–7 | Request ID | U32 khác 0 | U32 khác 0 | U32 khác 0 |

| Ví dụ lệnh console | b0–b3 | b4–b7 |
|---|---|---|
| `uvc_ctl usb 2 capture 1001` | `01 02 00 01` | `E9 03 00 00` |
| `uvc_ctl mipi 2 3 capture 1002` | `02 02 03 01` | `EA 03 00 00` |
| `uvc_ctl ir 0 buffer_on 1003` | `03 00 00 03` | `EB 03 00 00` |
| `uvc_ctl ir 0 init 1004` | `03 00 00 02` | `EC 03 00 00` |
| `uvc_ctl ir 0 capture 1005` | `03 00 00 01` | `ED 03 00 00` |

**TM ACK** chứa uptime FSW tính bằng giây, U32 LE tại `b0–b3`. Ví dụ `2A 00 00 00` nghĩa là FSW nhận lệnh ở uptime 42 giây. Với IR, sau lệnh `init`, đọc `01/12` và chờ camera đạt trạng thái 6 rồi mới gửi `capture`. Sau lệnh chụp, tiếp tục đọc trạng thái để biết ảnh đã tới đâu. [Bảng frame 01/11](../dal_obc_fsw/docs/icd1.2.md#cmd-01-11-frame)

<a id="cmd-01-12"></a>

## 01/12 · uvc_stat — đọc trạng thái của cả ba nhóm camera

**TC có 0 byte, TM thành công có 6 byte.** Gửi `uvc_stat` một lần để lấy cả bốn trạng thái USB, tác vụ MIPI gần nhất và hai trạng thái IR. Việc chọn camera trên giao diện không thay đổi bố cục TM.

| Byte TM | Đối tượng | Cách đọc |
|---|---|---|
| b0 | USB 1 và 2 | 4 bit thấp cho USB 1, 4 bit cao cho USB 2 |
| b1 | USB 3 và 4 | 4 bit thấp cho USB 3, 4 bit cao cho USB 4 |
| b2–3 | Tác vụ MIPI gần nhất | Ghép U16 LE bằng `b2 + 256 × b3` |
| b4 | IR camera 0 | Trạng thái tác vụ và I²C buffer |
| b5 | IR camera 1 | Cùng định dạng với b4 |

### USB · mã 4 bit của từng camera

| Mã | Trạng thái |
|---:|---|
| 0 | Chưa rõ |
| 1 | Đã xếp hàng |
| 2 | Đang chụp |
| 3 | Đã lưu |
| 4 | Lỗi khi chụp hoặc điều khiển LED |
| 5 | Thiếu file đầu ra |

### MIPI · bitmap của b2–b3

| Bit trong U16 | Ý nghĩa |
|---|---|
| 0–3 | Dự phòng, bằng 0 |
| 4–5 | 0 = idle, 1 = running, 2 = done, 3 = failed |
| 6 | 0 = chọn tuyến, 1 = chụp |
| 7 | 0 = board 1, 1 = board 2 |
| 8–9 | Sensor 0–3 |
| 10–15 | 6 bit thấp của request ID, bằng `request_id % 64` |

### IR · bitmap riêng cho b4 và b5

Bit 0–2 chứa mã tác vụ bên dưới. Bit 3–5 dự phòng. Bit 7 bằng 1 khi FSW biết trạng thái buffer. Khi đó bit 6 bằng 1 nghĩa là buffer bật, bằng 0 nghĩa là buffer tắt. Khi bit 7 bằng 0, trạng thái buffer chưa xác định.

| Mã ở bit 0–2 | Trạng thái |
|---:|---|
| 0 | Idle / chưa có tác vụ |
| 1 | Đang chụp |
| 2 | Đã chụp trên EXP |
| 3 | Đã lưu file trên OBC |
| 4 | Tác vụ lỗi |
| 5 | Đang khởi tạo |
| 6 | Đã khởi tạo |
| 7 | FSW chưa xác nhận được kết quả |

**Ví dụ đọc cả TM** với payload `23 00 E0 AB C2 00`:

- `23 00` — USB 1 đã lưu, USB 2 đang chụp, USB 3 và 4 chưa rõ.
- `E0 AB` — word MIPI `0xABE0`: tác vụ chụp đã xong trên board 2, sensor 3, tag 42. Tag này khớp với request ID 1002 trong ví dụ `01/11`, vì `1002 % 64 = 42`.
- `C2` — IR 0 đã chụp trên EXP và buffer đang bật. Nếu byte này chuyển thành `C3`, collector đã xác nhận ảnh tương ứng được lưu trên OBC.
- `00` — IR 1 chưa có tác vụ và FSW chưa biết trạng thái buffer.

Để xác nhận mức 3, FSW cần đối chiếu đúng camera, boot ID và object ID với file collector đã lưu. Nếu lúc nhận lệnh chưa có boot ID mới từ bảng 6 của EXP, FSW vẫn có thể báo mức 2. Có thể tra file ảnh trên OBC qua **Data transfer → SCI1**. [Bảng frame 01/12](../dal_obc_fsw/docs/icd1.2.md#cmd-01-12-frame)

<a id="cmd-01-13"></a>

## 01/13 · thm_cfg — cấu hình đầu ra nhiệt, cấu hình profile IR và đọc mẫu PI

**TC 0 hoặc 32 byte · TM thành công 32 byte.** GET rỗng đọc cấu hình sáu đầu ra. GET theo profile, đọc mẫu PI và SET đều gửi đủ 32 byte. Trên dây và trong console, Heater có index 1–4, IR LED 1–2. Nhãn phần cứng IR0 trong DALTUI tương ứng index ICD 1, IR1 tương ứng index ICD 2.

| Lệnh ICD dùng cho IR Temp | Thao tác trong DALTUI |
|---|---|
| [01/13 thm_cfg](#cmd-01-13) | Đọc hoặc ghi cấu hình profile, đọc nhiệt độ đo tại điểm feedback |
| [01/14 thm_ctl](#cmd-01-14) | Start hoặc Stop profile đã chọn |
| [01/15 thm_stat](#cmd-01-15) | Đọc trạng thái, nguyên nhân và duty đang áp dụng cho hai cặp IR |

Profile điều khiển nhiệt IR dùng `03 index` để đọc (30 byte còn lại bằng 0), `A3 index` để ghi. Index 1/2 ứng với camera và LED 0/1. Bản ghi 32 byte chứa điểm phản hồi, nhiệt độ đích, ngưỡng quá nhiệt, timeout, giới hạn duty, tốc độ tăng duty và hệ số PI. [Bảng offset](../dal_obc_fsw/docs/icd1.2.md#cmd-01-13-payload).

### TC SET · đối tượng → index → tham số hoặc bộ cấu hình

| b0 (hex) | b1 | b2 trở đi |
|---|---|---|
| `01` Heater, một tham số | 1–4 | b2 mã tham số, b3–6 giá trị U32 LE, b7–31 bằng 0 |
| `02` IR LED, một tham số | 1–2 | Cùng bố cục trên |
| `A1` Heater, toàn bộ | 1–4 | b2 max duty U8, b3 slew U8, b4–7 max on time U32 LE (ms), b8–31 bằng 0 |
| `A2` IR LED, toàn bộ | 1–2 | b2 max duty U8, b3 duty U8, b4–7 PWM U32 LE (Hz), b8–9 on time U16 LE (ms), b10–31 bằng 0 |

| b2 khi ghi một tham số | Đối tượng | Giá trị b3–6 |
|---|---|---|
| 01 | Cả hai | `max_duty` 0–100%. Với IR, giá trị phải ≥ duty đặt trước |
| 02 | Heater | `slew` 0–100 điểm phần trăm/giây, 0 tắt ramp |
| 03 | Heater | `max_on_ms` 10–600000 ms, bước 10 ms |
| 04 | IR LED | `duty` 0–100%, ≤ max duty |
| 05 | IR LED | `pwm_hz` 100–100000 Hz |
| 06 | IR LED | `on_ms` 0–5000 ms, 0 = liên tục. Thời gian mới áp dụng từ lần ON kế tiếp |

| Ví dụ console | TC SET (hex, điền 00 tới đủ 32 byte) |
|---|---|
| `thm_cfg heater 1 set max_duty 80 slew 10 max_on_ms 1000` | `A1 01 50 0A E8 03 00 00` |
| `thm_cfg heater 1 set max_on_ms 1000` | `01 01 03 E8 03 00 00` |
| `thm_cfg ir 2 set max_duty 100 duty 25 pwm_hz 1000 on_ms 1000` | `A2 02 64 19 E8 03 00 00 E8 03` |
| `thm_cfg ir 2 set on_ms 1000` | `02 02 06 E8 03 00 00` |

EXP kiểm tra toàn bộ bộ giá trị trước khi áp dụng A1/A2. Ví dụ khi đổi max/duty từ 25/20 lên 80/60, EXP kiểm tra 60 ≤ 80 rồi áp dụng trong một lần. Nếu giá trị không hợp lệ, cấu hình cũ được giữ nguyên.

### TM của GET và SET · cấu hình của sáu kênh

TM của GET rỗng và SET cho heater/IR LED bắt đầu bằng `02 3F`. Ở chiều TM, b0 = 02 là phiên bản bản tin tổng hợp và b1 = 3F là mask sáu bản ghi. Trong bản tin tổng hợp này, vị trí từng kênh được cố định theo bảng dưới.

| Byte TM | Kênh theo index ICD | Các trường theo thứ tự |
|---|---|---|
| b2–5, b6–9, b10–13, b14–17 | Heater 1, 2, 3, 4 | Mỗi kênh 4 byte: max duty U8 (%), slew U8 (điểm %/giây), max on U16 LE (đơn vị 10 ms) |
| b18–24 | IR LED 1 | b18 max duty U8 (%), b19 duty đặt trước U8 (%), b20–22 PWM U24 LE (Hz), b23–24 on time U16 LE (ms) |
| b25–31 | IR LED 2 | b25 max duty U8 (%), b26 duty đặt trước U8 (%), b27–29 PWM U24 LE (Hz), b30–31 on time U16 LE (ms) |

Ví dụ, max on heater 1000 ms gửi bằng U32 `E8 03 00 00` trong TC nhưng trả về bằng U16 `64 00` trong TM (100 × 10 ms). [Frame 01/13](../dal_obc_fsw/docs/icd1.2.md#cmd-01-13-frame)

### Profile IR · cấu hình và nhiệt độ tại điểm feedback

| Lệnh console | Payload TC (hex, đủ 32 byte) | TM thành công |
|---|---|---|
| `thm_cfg profile 1 get` | `03 01 00` + 29 byte 00 | Cấu hình đã áp dụng, bắt đầu bằng `03 01 00` |
| `thm_cfg profile 1 set 16 12 4000 6000 30000 25 5 1 0.01` | `A3 01 00 00 10 0C 01 01 A0 0F 70 17 FF 7F 00 00 30 75 19 05 00 00 80 3F 0A D7 23 3C 00 00 00 00` | Cấu hình EXP xác nhận, bắt đầu bằng `03 01 00` |
| `thm_cfg profile 1 sample` | `03 01 01` + 29 byte 00 | Mẫu nhiệt độ PI, bắt đầu bằng `03 01 01` |

Với profile 2, đổi b1 thành `02`. Khi SET, b3 phải bằng `01` để chọn camera 1. Các số nhiệt độ trong lệnh SET dùng 0,01 °C, nên `4000` tương ứng 40,00 °C.

| Byte | TC SET cấu hình và TM cấu hình |
|---|---|
| b0–2 | b0 = A3 khi SET, 03 trong TM. b1 = profile 1–2. b2 = 00 |
| b3–7 | b3 camera (0 hoặc 1), b4 x (0–31), b5 y (0–23), b6 chiều rộng = 1, b7 chiều cao = 1 |
| b8–11 | b8–9 nhiệt độ đích, b10–11 ngưỡng quá nhiệt của khung hình. Mỗi trường là I16 LE, đơn vị 0,01 °C |
| b12–15 | DALTUI gửi b12–13 = `FF 7F` (I16 LE 32767), b14–15 = `00 00`. Chu kỳ lấy mẫu do camera monitor cung cấp |
| b16–19 | b16–17 timeout feedback (U16 LE, ms), b18 duty tối đa (%), b19 tốc độ tăng duty (điểm phần trăm/giây) |
| b20–31 | b20–23 Kp, b24–27 Ki, b28–31 Kd = 0. Mỗi hệ số là F32 IEEE 754 little-endian |

| Byte TM của `sample` | Ý nghĩa |
|---|---|
| b0–2 | `03 index 01`, lặp lại đúng profile và thao tác đọc mẫu |
| b3 | Phase của PI, dùng mã 0–4 trong [bảng trạng thái](#cmd-01-15) |
| b4 | 1 = mẫu hợp lệ, 0 = chưa có mẫu hợp lệ |
| b5–6 | b5 = x, b6 = y của điểm feedback |
| b7–10 | Nhiệt độ đo tại điểm đó, I32 LE có dấu, đơn vị 0,01 °C |
| b11–31 | 21 byte 00 |

FSW lấy mẫu từ cache CSP của bảng EXP 12, layout 2. Hai profile chia sẻ cùng mã boot và số thứ tự công bố của bảng. Mỗi profile có số thứ tự mẫu camera và thời điểm lấy mẫu riêng. Nếu chưa nhận được profile hoặc bản tin telemetry ngừng cập nhật quá 3 giây, lệnh đọc mẫu trả ERR 03. Chu kỳ camera có thể dài hơn 3 giây: EXP vẫn công bố lại bảng với mẫu gần nhất trong thời gian đó.

Ví dụ TM `03 02 01 03 01 10 0C 2E FB FF FF` + 21 byte 00 cho biết profile 2 đang chạy, có mẫu hợp lệ tại (16, 12), nhiệt độ **−12,34 °C**. Khi profile đang hoạt động và b4 = 0, DALTUI hiển thị `Waiting for sample`.

<a id="cmd-01-14"></a>

## 01/14 · thm_ctl — bật, tắt hoặc điều khiển đầu ra nhiệt

**TC 8 byte · TM thành công 4 byte.** Một TC điều khiển một kênh trên EXP. Với profile IR, b0=03, b1=1/2, b2=1 để Start hoặc 0 để Stop, b3–7 bằng 0.

| Byte TC | Kiểu | Nội dung |
|---|---|---|
| b0 | U8 | Đối tượng: 1 = heater, 2 = IR LED, 3 = profile IR |
| b1 | U8 | Index: heater 1–4, IR LED hoặc profile IR 1–2 |
| b2 | U8 | Hành động theo bảng dưới |
| b3 | U8 | Duty logic, đơn vị % |
| b4–7 | U32 | Thời gian, đơn vị ms |

| b2 | Hành động | b3 | b4–7 |
|---|---|---|---|
| 0 / 1 | Profile IR (b0 = 03): dừng / bắt đầu PI | 0 | 0 |
| 0 | Tắt heater hoặc IR LED | 0 | 0 |
| 1 | Đặt duty thủ công cho heater | 1–100 | 1–600000 ms, chịu giới hạn đã cấu hình trên EXP |
| 1 | Đặt duty thủ công cho IR LED | 1–100 | 0 |
| 2 | IR LED: yêu cầu điều khiển phản hồi từ camera (`feedback_start`) | 0 | 0 |
| 3 | IR LED: bật với duty và thời gian đã cấu hình (`on`) | 0 | 0 |

| Lệnh console | Payload TC đủ 8 byte |
|---|---|
| `thm_ctl heater 1 set 40 1000` | `01 01 01 28 E8 03 00 00` |
| `thm_ctl profile 1 start` | `03 01 01 00 00 00 00 00` |
| `thm_ctl profile 2 stop` | `03 02 00 00 00 00 00 00` |
| `thm_ctl heater 1 off` | `01 01 00 00 00 00 00 00` |
| `thm_ctl ir 2 on` | `02 02 03 00 00 00 00 00` |
| `thm_ctl ir 2 set 25` | `02 02 01 19 00 00 00 00` |
| `thm_ctl ir 2 feedback_start` | `02 02 02 00 00 00 00 00` |
| `thm_ctl ir 2 off` | `02 02 00 00 00 00 00 00` |

Với ví dụ IR LED 2 ở `01/13`, lệnh `on` có bốn byte thời gian bằng 0 vì EXP lấy **1000 ms từ cấu hình đã lưu**. Mỗi lần bật lại dùng thời gian đó. **TM ACK** chứa uptime FSW bằng giây trong `b0–b3` (U32 LE). Ví dụ `2A 00 00 00` ứng với uptime 42 giây khi lệnh được chấp nhận. Đọc `01/15` để xem duty đang áp dụng. [Frame 01/14](../dal_obc_fsw/docs/icd1.2.md#cmd-01-14-frame)

<a id="cmd-01-15"></a>

## 01/15 · thm_stat — đọc sáu đầu ra và hai profile IR

**TC 0 byte · TM thành công 8 byte.** Gửi `thm_stat` với payload rỗng. Mỗi kênh có một byte trạng thái riêng, vị trí cố định.

| Byte TM | b0 | b1 | b2 | b3 | b4 | b5 | b6 | b7 |
|---|---|---|---|---|---|---|---|---|
| Nội dung | Heater 1 | Heater 2 | Heater 3 | Heater 4 | IR LED 1 | IR LED 2 | Profile IR 1 | Profile IR 2 |

DALTUI đọc trạng thái của cả hai profile IR bằng một lệnh `thm_stat`. Giải mã riêng từng byte b6, b7. Kiểm tra `FF` trước khi tách bit: giá trị này báo FSW chưa đọc được trạng thái của profile tương ứng.

| Bit trong b6 hoặc b7 | Ý nghĩa |
|---|---|
| 0–2 | Phase: 0 Idle, 1 Starting, 2 Waiting for sample, 3 Running, 4 Fault |
| 3–6 | Reason: 0 None, 1 Config, 2 Owner, 3 Camera, 4 Stale feedback, 5 Overtemp, 6 Rise limit, 7 IR service, 8 Monitor off, 9 EXP power, 10 I2C buffer, 11 camera busy, 12 camera initialization, 13 monitor setup |
| 7 | 1 = profile đã cấu hình, 0 = chưa cấu hình |

Start xác nhận khi EXP nhận yêu cầu. EXP tự bật 12V_EXP, mở buffer của camera tương ứng, init nếu cần và chờ mẫu mới tại điểm feedback trước khi cấp duty. Ở phase Starting, reason 9–12 cho biết bước đang chờ. Ở phase Fault, reason cho biết bước thất bại. Stop hủy profile trong cả giai đoạn chuẩn bị.

Ví dụ TM `00 00 00 00 00 99 C4 83`: IR LED 2 đang bật ở 25%. Profile 1 báo **Fault / Monitor off** (`C4`), profile 2 báo **Running / None** (`83`). Cả hai profile đã được cấu hình. Để đọc nhiệt độ thực đo tại điểm feedback, dùng [01/13 thm_cfg profile N sample](#cmd-01-13).

Trong mỗi byte từ b0 đến b5, **bit 7** là cờ đang hoạt động, **bit 0–6** là duty logic đang áp dụng (0–100%). Giải mã bằng `running = (byte & 0x80) != 0` và `duty = byte & 0x7F`. Giá trị `80` hex hợp lệ với IR LED: đầu ra đang bật ở duty logic 0%. Với heater, FSW yêu cầu duty lớn hơn 0 khi bit 7 bật.

Ví dụ TM **`A8 00 00 00 00 99 00 00`**: b0 = `A8` nên heater 1 đang chạy ở 40%; b5 = `99` nên IR LED 2 đang chạy ở 25%. Heater 2–4 và IR LED 1 đều tắt. Nếu IR LED 2 tự tắt sau 1 giây, ở lần đọc sau b5 sẽ là `00`; duty đặt trước của IR LED 2 vẫn đọc qua `thm_cfg get`. [Frame 01/15](../dal_obc_fsw/docs/icd1.2.md#cmd-01-15-frame)

<a id="cmd-01-16"></a>

## 01/16 · fld_cfg — cấu hình van, bơm và cảm biến lưu lượng trên EXP

**TC GET 0 byte · TC SET 32 byte · TM thành công 32 byte.** PDF quy định độ dài. DAL dùng ba bố cục TM tùy yêu cầu vừa gửi: trang JSON khi GET, bản sao TC khi đặt cấu hình thành công, và trạng thái yêu cầu khi dò driver hoặc hỏi kết quả.

**GET.** Console `fld_cfg get` gửi payload rỗng. Trong TM, b0–1 là tổng độ dài JSON (U16 LE), b2–3 là offset (U16 LE, hiện bằng 0), b4–31 là tối đa 28 byte đầu của JSON cấu hình EXP, đệm 00 nếu ngắn. Khi tổng độ dài vượt 28, giao diện 01/16 hiện chỉ cung cấp phần đầu này.

### TC SET · b0 thiết bị, b1 kênh, b2 thao tác

Kênh trên dây bắt đầu từ 1. Các byte chưa dùng gửi 00. Tham số số nguyên đơn nằm tại b3–6 (U32 LE). Khi đặt cả tuyến van, b0 = A5 và sau b1 là dữ liệu cấu hình cả tuyến.

| b0 | b1 | b2 | Tham số |
|---|---|---|---|
| 01 van | 1 cụm van | 1 ánh xạ | b3–6 = bốn chỉ số đầu ra U35 cho V1–V4, mỗi byte một giá trị riêng từ 1 đến 4 |
| 01 van | 1 | 2 độ dài xung | 1–100 ms |
| 02 U11 | 1 | 1 loại driver | 0 Lowdriver, 1 Highdriver |
| 02 U11 / 03 U15 | 1 | 2 dò driver | Không có tham số |
| 04 flow | 1 hoặc 2 | 1 chọn đầu vào | Chọn kênh ghi ở b1 |
| 04 flow | 1 | 2 chu kỳ log chung | Số ms, lớn hơn 0 |
| 04 flow | 1–2 | 3 đặt calibration | b3 = 0 water, 1 IPA; b4–31 = 0 |
| 04 flow | 1–2 | 4 đọc status, 5 đọc mẫu cache, 6 đọc product ID | b3–31 = 0 |
| A5 toàn bộ tuyến van | 1 standby, 2 test, 3 replace, 4 circulation, 5 ground | Chỉ số cấu hình | b2 = 1 cho standby; 1/2 cho case A/B; 1–4 cho ground protein_a/protein_b/precip_respol/precip_rsvb. b3 = mask mở cả bốn van, bit 0–3 = V1–V4 |
| 06 profile | 1 global, 2 test, 3 replace, 4 circulation | Mã trường bên dưới | Một giá trị U32 LE |
| 07 khởi động | 1 | 1 resume | 0 tắt, 1 bật |
| 08 hàng đợi bơm chung | 1 | 1 đọc kết quả | Request ID khác 0 |

| b2 thiết bị 06 (hex) | Tham số | Profile | Giá trị b3–6 trên dây |
|---|---|---|---|
| 01 | duration | test, replace | ms |
| 02 | minflow | test, replace, circulation | 1 đơn vị = 0,001 µL/min |
| 03 | flow_action | test, replace, circulation | 0 bỏ qua, 1 cảnh báo, 2 dừng |
| 04 / 05 | pump_freq / pump_volt | test, replace, circulation | Hz / Vpp |
| 06 | volume | test, replace, circulation | 1 đơn vị = 0,001 µL |
| 07 / 08 / 09 | pump_on / pump_off / cycles | circulation | ms bật / ms tắt / số chu kỳ (0 = liên tục) |
| 0A / 0B / 0C | pump_off_settle / run_mode / max_pump_on | global | ms chờ sau khi tắt / 0 theo thời gian hoặc 1 theo thể tích / ms bật tối đa |

Ví dụ `fld_cfg valve pulse 50` gửi b0–6 = `01 01 02 32 00 00 00`, sau đó 25 byte 00. `fld_cfg route test b 1 0 1 0` gửi `A5 02 02 05` + 28 byte 00. Khi EXP chấp nhận, TM trả lại đúng 32 byte TC.

### TM cho Flow sensor (b0 = 04)

b0–2 lặp lại đối tượng, kênh, thao tác. Các byte còn lại sau trường cuối bằng 0. Ví dụ `fld_cfg flow 1 mode ipa` gửi `04 02 03 01` rồi 28 byte 00. Console dùng kênh 0/1, trên dây dùng 01/02.

| b2 | Các trường TM theo offset (số nhiều byte dùng LE) |
|---|---|
| 03 hoặc 04 | b3 trạng thái enable/health (như b13/b14 của fld_stat); b4 state (0 disabled, 1 initializing, 2 ready, 3 backoff, 4 suspended); b5 mode thực; b6 mode mong muốn (0 water, 1 IPA); b7 configured; b8 mã lỗi EXP; b9–12 product ID U32; b13–16 sequence U32; b17–20 bộ đếm lỗi U32 |
| 05 | b3–6 flow (F32, µL/min có dấu); b7–10 temperature (F32, °C); b11–12 flags U16 (bit 0 air, 1 high flow, 5 smoothing); b13–16 sequence U32; b17–20 tuổi mẫu (ms) U32; b21 medium (0 unknown, 1 air detected, 2 no air detected) |
| 06 | b3–6 product ID U32. EXP phải có identity đã đọc thành công. |

**Read status + data** gửi 04 rồi 05. **Read cached sample** chỉ gửi 05. Để lấy mẫu mới, dùng **Acquire sample**. Khi EXP báo cache không hợp lệ, FSW trả ERR thay vì thay số đo bằng 0.

### TM dò driver và đọc kết quả

b0–2 lặp lại thiết bị, kênh, thao tác; b3 = 00; b4–7 = request ID U32 LE; b8 = trạng thái; b9–12 = mã kết quả driver U32 LE; b13–31 = 00.

Mã b8 theo hex: 00 QUEUED, 01 ACCEPTED, 02 DONE, 03 REFUSED, 04 IO_ERROR, 05 POWER_LOST, 06 CANCELLED, 07 BUSY, 08 INTERLOCKED, 09 NOT_READY, 0A INVALID, 0B UNKNOWN. Ví dụ `fld_cfg pump detect u15` gửi b0–3 = `03 01 02 00`, còn lại bằng 0. Nếu TM báo QUEUED với ID 7, gửi `fld_cfg pump result 7`: b0–7 = `08 01 01 07 00 00 00 00`, còn lại bằng 0. EXP cũng có thể trả DONE ngay khi dò. [Frame 01/16](../dal_obc_fsw/docs/icd1.2.md#cmd-01-16-frame)

<a id="cmd-01-17"></a>

## 01/17 · fld_ctl — điều khiển van, bơm và cảm biến lưu lượng

**TC 8 byte · TM ACK 4 byte.** b0 chọn thiết bị, b1 chọn kênh, b2 chọn thao tác.

| b0 | b1 | b2 | b3 | b4–7 (U32 LE) |
|---|---|---|---|---|
| 01 cụm van | 1 | 1 đặt các van | Mask mở V1–V4 ở bit 0–3 | 0 |
| 04 flow sensor | 1–2 | 0 disable, 1 enable, 2 initialize, 3 acquire sample | 0 | 0 |
| 02 U11 hoặc 03 U15 | 1 | 0 tắt, 1 bật | 0 | 0 |
| 02 U11 hoặc 03 U15 | 1 | 2 tần số chung | 0 | U11: 8–1992 Hz; U15: 50–800 Hz |
| 02 U11 hoặc 03 U15 | U11: 1; U15: 1–4 | 3 điện áp | 0 | U11: 0–150 Vpp; U15: 0–250 Vpp |

Ví dụ `fld_ctl valve mask 3` gửi `01 01 01 03 00 00 00 00`, yêu cầu mở V1, V2 và đóng V3, V4. `fld_ctl pump u11 frequency 200` gửi `02 01 02 00 C8 00 00 00`. TM b0–3 là uptime OBC tính bằng giây (U32 LE). FSW có thể gửi ACK khi EXP mới xếp hàng yêu cầu; để kiểm tra trạng thái đầu ra, đọc `fld_stat`. [Frame 01/17](../dal_obc_fsw/docs/icd1.2.md#cmd-01-17-frame)

<a id="cmd-01-18"></a>

## 01/18 · fld_stat — đọc trạng thái van, bơm và cảm biến lưu lượng

**TC 0 byte · TM 16 byte.** Console `fld_stat` gửi payload rỗng và nhận toàn bộ trạng thái V1–V4, U11 và U15 trong một TM. TC không có b0 hoặc kênh. Hai byte đầu phải đọc cùng nhau để phân biệt van đóng với van chưa rõ trạng thái.

| Byte TM | Kiểu | Ý nghĩa |
|---|---|---|
| b0 | Mask U8 | Bit 0–3 là trạng thái đã ra lệnh cho V1–V4: 1 mở, 0 đóng. Chỉ diễn giải khi bit tương ứng ở b1 bằng 1 |
| b1 | Mask U8 | Bit 0–3 cho biết trạng thái lệnh của van tương ứng đã biết. Hai mask không đo vị trí cơ khí thực tế |
| b2 | Flags U8 | Bit 0 nguồn đang bật; 1 U11 đã init; 2 U11 đang enable; 3 U15 đã init; 4 U15 đang enable; 5 van đang bận; 6 driver van sẵn sàng; 7 bơm đang bận |
| b3 | U8 | Loại U11: 0 chưa cấu hình, 1 Lowdriver, 2 Highdriver. Chú ý mã này khác giá trị SET của `fld_cfg` thiết bị 02 |
| b4–5 / b6 | U16 LE / U8 | Tần số U11 (Hz) / điện áp U11 (Vpp) |
| b7–8 | U16 LE | Tần số dùng chung của U15 (Hz) |
| b9–12 | 4 × U8 | Điện áp U15 (Vpp), lần lượt cho kênh 0–3 |
| b13 / b14 | 1 byte/kênh | Flow 0 / Flow 1. Bit 7 = có trạng thái, bit 0 = desired enable, bit 1 = applied enable, bit 2 = mẫu hợp lệ, bits 3–5 = health (0 uninitialized, 1 initializing, 2 valid, 3 stale, 4 error, 5 disabled). Byte 00 = chưa có dữ liệu. |
| b15 | U8 | Dự phòng, bằng 00 |

Ví dụ TM `03 07 47 01 C8 00 64 00 00 00 00 00 00 00 00 00`: V1, V2 được lệnh mở, V3 được lệnh đóng, V4 chưa biết (bit 3 của b1 bằng 0). Nguồn bật, driver van sẵn sàng, U11 Lowdriver đã init và đang enable với 200 Hz, 100 Vpp. [Frame 01/18](../dal_obc_fsw/docs/icd1.2.md#cmd-01-18-frame)

<a id="cmd-01-19"></a>

## 01/19 · rba_cfg — cấu hình và đọc mode

GET gửi TC rỗng, đọc cả M0 và M1. SET dài 32 byte, đặt một tham số rồi chờ EXP hoàn tất và đọc lại. Cả hai trả TM 32 byte.

| Byte TC SET | Ý nghĩa |
|---|---|
| b0 | 01 = motor; 02 = Burn wire |
| b1 | 01 = M0, 02 = M1 |
| b2 | 01 tốc độ tối đa (1–1000 bước/s), 02 duty (1–80%), 03 PWM (80/100/200/2000 Hz), 04 mode |
| b3–4 | Giá trị U16 LE. Với SET mode: 0 = MANUAL, 1 = OPERATION |
| b5–31 | 00 |

Với b0 = 02, b1 = 01/02 chọn Wire 0/1, b2 = 01 chọn burn time, b3–4 là thời gian 50–30000 ms (U16 LE), b5–31 bằng 0. Mặc định 5000 ms. Console `rba_cfg set 1 burn_time_ms 5000` gửi `02 02 01 88 13` rồi 27 byte 00.

Ví dụ `rba_cfg set 1 mode 1` gửi `01 02 04 01 00` + 27 byte 00. Motor phải ở trạng thái cho phép đổi mode. `rba_cfg get` đọc lại mode và ánh xạ limit thực trên EXP.

| Byte TM | Nội dung |
|---|---|
| b0–5 / b6–11 | M0 / M1: max speed, duty, PWM, ba U16 LE |
| b12–15 / b16–19 | M0 / M1: mode đã xác nhận (01 MANUAL, 02 OPERATION), HOME, MIN, MAX, mỗi trường một byte |
| b20–25 / b26–31 | Wire 0 / Wire 1. Ba U16 LE lần lượt là burn time (ms), số lần kích (bão hòa ở 65535), peak delta (mA). Thời gian 0 khi chưa đọc được cấu hình. |

Mỗi byte limit dùng 00 cho chưa gán; mã 1/2/3/4 tương ứng PMU0/PMU1/PML0/PML1. Bit 7 bằng 1 cho active HIGH. [Frame 01/19](../dal_obc_fsw/docs/icd1.2.md#cmd-01-19-frame)

<a id="cmd-01-1a"></a>

## 01/1A · rba_ctl — điều khiển motor và driver

TC 8 byte theo thứ tự b0 đối tượng, b1 kênh từ 1, b2 thao tác, b3 tốc độ, b4–7 đối số I32 LE. Tốc độ 0 dùng cấu hình trên EXP; tốc độ tường minh từ 1–200 bước/s. Với thao tác không dùng tốc độ hoặc đối số, gửi 0 cho trường đó.

| b0 / b1 | b2 (hex) | Thao tác và đối số |
|---|---|---|
| 01 / 1–2 (M0–M1) | 02 / 03 | Move tương đối (số bước có dấu) / goto vị trí tuyệt đối |
| 01 / 1–2 | 04 | Jog, +1 CW hoặc −1 CCW |
| 01 / 1–2 | 05 / 06 / 09 | Home / stop và nhả giữ / stop và giữ tại vị trí dừng |
| 01 / 1–2 | 0A | Move with limits. FSW kiểm tra OPERATION và MIN/MAX đã gán khác nhau trên EXP trước khi gửi số bước có dấu |
| A1 / 01 (cả M0 và M1) | 01 | Khởi tạo DRV8910 dùng chung |
| A1 / 01 | 06 | Dừng cả hai motor |
| A1 / 01 | 07 | Vô hiệu hóa DRV8910 dùng chung |
| A1 / 01 | 08 | Clear faults trên DRV8910 dùng chung. b3–7 = 0. Console: `rba_ctl clear_faults`. FSW chỉ ACK sau khi EXP xác nhận DONE. |
| 02 / 01–02 | 01 | Arm Wire 0/1, hiệu lực 5 giây |
| 02 / 01–02 | 02 | Bật dây đã arm, EXP tự tắt theo burn time. Kênh phải khớp. |
| A2 / 01 | 06 | Abort: tắt cả hai ngõ ra và hủy arm |

Với A1, b1 = 01 là chỉ số cụm motor. Ví dụ dừng riêng M0 gửi `01 01 06 00 00 00 00 00`; dừng cả cụm gửi `A1 01 06 00 00 00 00 00`. Mã 02 chọn từng burn wire và A2 chọn cả cụm burn wire.

Ví dụ `rba_ctl move_limits 1 -250 80` gửi `01 02 0A 50 06 FF FF FF`. TM ACK trả uptime U32 LE (4 byte) khi yêu cầu được chấp nhận. Theo dõi chuyển động qua `rba_stat`. [Frame 01/1A](../dal_obc_fsw/docs/icd1.2.md#cmd-01-1a-frame)

<a id="cmd-01-1b"></a>

## 01/1B · rba_stat — trạng thái driver và cả hai motor

TC rỗng. Nếu b3 bit 7 = 1, trạng thái burn hợp lệ: nibble cao của b1/b2 là kết quả Wire 0/1 (0 unknown, 1 completed, 2 confirmed, 3 open at start, 4 overcurrent, 5 timeout, 6 sensor fault, 7 aborted). b3 bits 4–5 lần lượt mã hóa IDLE/ARMED/FIRING/POST_MONITOR (0–3); bit 6 chọn Wire 0/1 khi đang hoạt động. TM 16 byte gồm b0 cờ driver, b1 mask limit active, b2 mask limit hợp lệ, b3 cờ motor, b4–5 trạng thái M0/M1, b6–9 và b10–13 vị trí M0/M1 (I32 LE), b14–15 tốc độ từng motor (bước/s). Trạng thái 0 dừng, 1 di chuyển, 2 jog, 3 homing, 4 giữ, 5 lỗi. [Bảng bit và frame 01/1B](../dal_obc_fsw/docs/icd1.2.md#cmd-01-1b-payload)

<a id="cmd-02-00"></a>

## 02/00 · exp_stat — đọc trạng thái Dosing và PC trên EXP

**TC 0 byte → TM 1 byte.** Console: `exp_stat` hoặc `exp_stat get`. TC rỗng đọc cả hai đối tượng. Trong ba lệnh nhóm EXP, các độ dài TC/TM theo PDF ICD v1.2; cách chia trường bên trong payload dưới đây là quy ước đang chạy trong DAL. b0 là byte payload đầu tiên (offset 5 của frame).

| Bit trong TM b0 | Ý nghĩa khi giải mã |
|---|---|
| 0–2 | Trạng thái = `b0 & 07` (hex). 0 Standby, 1 Test, 2 Replace, 3 Circulation, 4 Stopping, 5 Error, 6 Onground. Giá trị 7 = chưa có trạng thái PC hợp lệ. |
| 3 | 1 = thí nghiệm đã activate, 0 = chưa activate. |
| 4 | 1 = có mã lỗi gần nhất khác 0. Byte này chỉ mang cờ lỗi. |
| 5–7 | Dosing = `b0 >> 5`: 0 rảnh/dừng, 1 đang B1, 2 đang B2, 3 đang B3, 4 hoàn tất, 5 lỗi, 6 đang bận chưa xác định bước, 7 chưa đọc được. |

Bit 0–4 thuộc PC. Mã trạng thái PC 7 báo chưa đọc được PC; khi đó bỏ qua bit 3–4. Nếu cả hai đối tượng đều không đọc được, FSW trả ERR. Ví dụ TM `49` (hex) = PC đang Test, đã activate, Dosing đang chạy B2. Đọc cờ PC chi tiết bằng `exp_cfg pc status`, hoặc trạng thái từng bước bằng `exp_cfg dosing status`. [Frame 02/00](../dal_obc_fsw/docs/icd1.2.md#cmd-02-00-frame)

<a id="cmd-02-01"></a>

## 02/01 · exp_cfg — đọc hoặc ghi cấu hình thí nghiệm

**TC GET 0 byte hoặc SET 32 byte → TM 32 byte.** Phân biệt GET và SET bằng LENGTH. Với GET, gửi `exp_cfg get` cùng payload rỗng. **Với TC có payload, b0 chọn đối tượng: 01 = Dosing, 02 = PC (Protein Crystallization), 03 và 04 dành cho mở rộng.** Mỗi đối tượng hiện có một quy trình trên EXP. b1 = 01 là chỉ số instance của đối tượng. b2 chọn chức năng bên trong quy trình; các byte sau phụ thuộc vào b0/b1/b2. Giá trị nhiều byte dùng little-endian, byte dự phòng gửi 00.

### Dosing · b0 = 01

| b2 | Console | TC b3–31 | TM 32 byte |
|---|---|---|---|
| 01 | `exp_cfg dosing set <V1> <V2> <P1> <P2> <flow> <Hz> <Vpp> <Vprime> <Vdrop> <delivery_ms> <timeout_ms> <delay_ms>` | Cấu hình theo bảng dưới | Bản sao cấu hình EXP đã chấp nhận |
| 02 | `exp_cfg dosing get` | 29 byte 00 | Cấu hình đọc từ EXP theo cùng bảng, b0/b1/b2 = 01/01/02 |
| 03 | `exp_cfg dosing status` | 29 byte 00 | Trạng thái chi tiết đọc từ EXP, b0/b1/b2 = 01/01/03 |

| Byte cấu hình | Trường | Giá trị |
|---|---|---|
| b3, b4 | V1, V2 | Hai kênh van khác nhau, mỗi kênh 1–4 |
| b5, b6 | P1, P2 | Hai ngõ bơm khác nhau, 0 = U11, 1–4 = kênh U15 |
| b7 | Flow sensor | 1 hoặc 2 |
| b8–9 / b10 | Tần số / biên độ bơm | U16 Hz / U8 Vpp |
| b11–14 / b15–18 | Vprime / Vdrop | Hai U32, đơn vị µL |
| b19–22 / b23–26 / b27–30 | Delivery time / timeout mỗi bước / delay giữa hai bước | Ba U32, đơn vị ms. Delivery phải dương và nhỏ hơn timeout. |
| b31 | Dự phòng | 00 |

Ví dụ cấu hình Vprime = 100 µL, Vdrop = 23 µL, delivery = 1 s, timeout = 3 s và delay = 10 ms:

```sh
dal_flight_console exp_cfg dosing set 1 2 0 1 1 200 100 100 23 1000 3000 10
```

TC 32 byte trên RS-422: `01 01 01 01 02 00 01 01 C8 00 64 64 00 00 00 17 00 00 00 E8 03 00 00 B8 0B 00 00 0A 00 00 00 00`. Ba byte đầu `01 01 01` chọn Dosing, instance 1, ghi cấu hình. Để đọc lại, gửi `01 01 02` rồi 29 byte 00.

**TM status Dosing (01/01/03)** dùng b3 = pha, b4 = lỗi, b5 = flags (bit 0 busy, 1 flow valid, 2 configured, 3 measuring, 4 detection valid). b6 = bước hiện tại, b7 = bước tiếp theo, b8 = medium (0 unknown, 1 air, 2 no air). b9–11 lần lượt là B1/B2/B3 (0 waiting, 1 running, 2 done, 3 error, 4 stopped). b12 dự phòng. b13–16 = run ID U32, b17–20 = elapsed ms U32, b21–24 = volume µL F32, b25–28 = lưu lượng µL/min F32, b29–30 = flow flags U16, b31 dự phòng.

Pha b3 là chỉ số từ 0 theo thứ tự IDLE, PREPARING, WAIT_FLOW, OPEN_1, OPEN_2, START_PUMP, RUNNING, STOP_PUMP, SETTLE, CLOSE_1, CLOSE_2, DONE, STOPPED, FAULT, STEP_DELAY. Lỗi b4 là chỉ số từ 0 theo thứ tự NONE, BUSY, POWER, FLOW, IO, TIMEOUT, MAX_RUN.

### PC · b0 = 02

Bảng sau dùng cú pháp console PC rút gọn. Ví dụ `exp_cfg valve pulse 50` và `exp_cfg pc valve pulse 50` cùng gửi `02 01 02 00 00 32 00 00 00` rồi 23 byte 00.

| SET b2 | Lệnh console sau `exp_cfg` | Các byte còn lại của TC |
|---|---|---|
| 01 | `valve map <v1> <v2> <v3> <v4>` | b3, b4, b5, b6 lần lượt là kênh vật lý của V1–V4; bốn số 0–3, mỗi số xuất hiện một lần. |
| 02 | `valve pulse <ms>` | b5–8 = độ dài xung van, U32, 1–100 ms. |
| 03 | `flow channel <0/1>` | b5–8 = kênh flow dùng cho thí nghiệm, U32, 0 hoặc 1. |
| 04 | `flow interval <ms>` | b5–8 = chu kỳ ghi log flow, U32 ms, lớn hơn 0. |
| 05 | `route <kind> [case/preset] <v1> <v2> <v3> <v4>` | b3 = 0 standby, 1 test, 2 replace, 3 circulation, 4 ground. b4 = 0 cho standby; với test/replace/circulation: 0=A, 1=B; với ground: 0–3 theo bảng preset của exp_ctl. b5 là mask van mở, bit 0–3 ứng với V1–V4 (1 mở, 0 đóng). |
| 06 | `profile <target> <field> <value>` | b3 chọn profile: 0 global, 1 test, 2 replace, 3 circulation. b4 chọn trường theo bảng sau. b5–8 = U32, riêng tên profile dùng chuỗi. |
| 07 | `resume <0/1>` | b5–8 = U32: 0 tắt, 1 bật khôi phục khi khởi động. |
| 0A | `datalog off` / `datalog on` | b5–8 = U32: 0 tắt, 1 bật ghi log thí nghiệm. |
| 0B | `defaults` | b3–31 = 0. Nạp cấu hình profile mặc định. |
| 0C | `status` | b3–31 = 0. TM b0–2 = 02 01 0C, b3 = byte trạng thái PC gốc, b4–31 = 0. b3 giữ bit 0–4 như exp_stat; bit 5 case B, bit 6 pha bật bơm tuần hoàn, bit 7 đang chờ ổn định sau tắt bơm. |

FSW từ chối nhóm `08` và `09` trên `02/01`. Khi cấu hình tuyến, mask mô tả vị trí van cần dùng khi chạy tuyến đó; để yêu cầu chạy, dùng `exp_ctl`.

### exp_cfg SET nhóm 06 · trường profile

| b4 (hex) | Trường | Profile dùng được | Giá trị trên dây |
|---|---|---|---|
| 01 | duration | test, replace | Thời gian chạy, ms |
| 02 | minflow | test, replace, circulation | Ngưỡng lưu lượng, 1 đơn vị = 0,001 µL/min |
| 03 | flow_action | test, replace, circulation | 0 none, 1 warn, 2 stop |
| 04 / 05 | pump_freq / pump_volt | test, replace, circulation | Tần số (Hz) / điện áp (Vpp) |
| 06 | volume | test, replace, circulation | Thể tích đích, 1 đơn vị = 0,001 µL; trong circulation tính theo chu kỳ |
| 07 / 08 | pump_on / pump_off | circulation | Thời gian bật / tắt bơm, ms |
| 09 | cycles | circulation | Số chu kỳ; 0 = liên tục |
| 0A | pump_off_settle | global | Thời gian chờ ổn định sau khi tắt bơm, ms |
| 0B | run_mode | global | 0 theo thời gian, 1 theo thể tích |
| 0C | max_pump_on | global | Thời gian bật bơm tối đa khi chạy theo thể tích, ms |
| 0D / 0E | flow_check / flow_delay | test, replace, circulation | 0 tắt hoặc 1 bật kiểm tra flow / thời gian chờ kiểm tra, ms |
| 0F | fail_samples | test, replace | Số mẫu lỗi liên tiếp, 1–100 |
| 10 | pump_enable | test, replace, circulation | 0 tắt, 1 bật bơm trong profile |
| 11 | name | global | Từ b5: 1–23 ký tự ASCII trong khoảng 0x21–0x7E, kết thúc bằng 00. Phần còn lại điền 00. |

Ví dụ `exp_cfg profile test minflow 12.500`: TC bắt đầu `02 01 06 01 02 D4 30 00 00`, sau đó 23 byte 00. `D4 30 00 00` là số nguyên 12500 theo LE, tương ứng 12,500 µL/min.

### exp_cfg · giải mã TM theo yêu cầu vừa gửi

| Yêu cầu | TM b0–1 | TM b2–3 | TM b4–31 |
|---|---|---|---|
| GET | Tổng số byte của JSON cấu hình, U16 LE | Offset bắt đầu, U16 LE, hiện bằng 0 | Tối đa 28 byte đầu của JSON, đệm 00 nếu ngắn hơn. Khi tổng lớn hơn 28, giao diện ICD hiện chỉ cung cấp đoạn đầu; gửi GET lại sẽ đọc lại offset 0. |
| Ghi PC thành công | b0 = 02, b1 = 01 | b2 = nhóm vừa ghi; b3 sao từ TC | Bản sao b4–31 của TC. Toàn bộ TM là bản ghi FSW vừa gửi và được EXP chấp nhận. |

[Frame 02/01](../dal_obc_fsw/docs/icd1.2.md#cmd-02-01-frame)

<a id="cmd-02-02"></a>

## 02/02 · exp_ctl — yêu cầu chạy thao tác thí nghiệm

**TC 8 byte → TM ACK 4 byte.** b0 chọn đối tượng, b1 = 01 chọn instance, b2 chọn hành động, b3 chọn bước/case/preset, b4–7 phải bằng 00. Mã đối tượng 03 và 04 còn dành riêng.

| Dosing (b0=01) | b2 | b3 | Ví dụ console |
|---|---|---|---|
| Chạy | 01 | 00 cả chuỗi, 01 B1 primer, 02 B2 dose, 03 B3 delivery | `exp_ctl dosing start 2` → `01 01 01 02 00 00 00 00` |
| Dừng | 02 | 00 | `exp_ctl dosing stop` → `01 01 02 00 00 00 00 00` |

**PC (b0=02)** dùng các thao tác sau; từ khóa `pc` sau `exp_ctl` có thể bỏ qua trên console.

| TC b2 (hex) | Lệnh console sau `exp_ctl pc` | TC b3 |
|---|---|---|
| 01 / 02 | `activate` / `deactivate` | 00 |
| 03 | `test [both/a/b]` | 00 cả hai, 01 A, 02 B; mặc định cả hai |
| 04 | `replace [both/a/b]` | Như test |
| 05 | `circulation [both/a/b]` | Như test |
| 06 | `ground <preset>` | 00 protein_a, 01 protein_b, 02 precip_respol, 03 precip_rsvb |
| 07 / 08 / 09 | `standby` / `stop` / `reset_error` | 00 |

Ví dụ `exp_ctl test b` gửi `02 01 03 02 00 00 00 00`. Chú ý **case B** dùng `b3=02` khi **chạy** bằng exp_ctl, còn khi **cấu hình tuyến** bằng exp_cfg thì dùng `b4=01`.

TM thành công chứa uptime OBC tính bằng giây (b0–3, U32 LE). Ví dụ `78 00 00 00` = 120 giây. ACK xác nhận EXP đã chấp nhận yêu cầu; dùng `exp_stat` để theo dõi trạng thái thực thi. [Frame 02/02](../dal_obc_fsw/docs/icd1.2.md#cmd-02-02-frame)

<a id="cmd-03-00"></a>

## 03/00 · dat_lst — đếm file theo bộ lọc nhãn

**TC 1 byte · TM 12 byte.** Đây là bước đầu để tải file. FSW lập danh sách tại thời điểm quét, hủy lựa chọn file trước đó và trả số file của từng loại. Chỉ số file được tính riêng trong mỗi loại, bắt đầu từ 0. Để lấy tên và kích thước của một file, dùng chỉ số đó với `dat_sel`.

| Chiều | Byte | Kiểu | Ý nghĩa |
|---|---|---|---|
| TC | b0 | U8 | Bộ lọc nhãn bắt buộc: FF = tất cả; 00 = chỉ file chưa gắn nhãn; 01–FE = chỉ file mang đúng nhãn đó |
| TM | b0–3 | U32 LE | Số file HK (housekeeping) thỏa bộ lọc |
| TM | b4–7 | U32 LE | Số file SCI1 (hình ảnh) thỏa bộ lọc |
| TM | b8–11 | U32 LE | Số file SCI2 (log LWL và PC) thỏa bộ lọc |

Ví dụ `dat_lst 255` gửi `FF`. TM `02 00 00 00 03 00 00 00 01 00 00 00` cho biết có 2 file HK, 3 file SCI1 và 1 file SCI2. Ba ảnh có chỉ số 0, 1, 2 trong danh sách này. [Frame 03/00](../dal_obc_fsw/docs/icd1.2.md#cmd-03-00-frame)

<a id="cmd-03-01"></a>

## 03/01 · dat_sel — chọn file và đọc thông tin

**TC 7 byte · TM 41 byte.** Chọn một file từ danh sách gần nhất và đặt số byte muốn đọc mỗi lần gọi `dat_get`. Trường kích thước khối chiếm **2 byte trong TC và 4 byte trong TM**, đúng theo PDF.

| Trường | Byte TC | Byte TM | Kiểu và ý nghĩa |
|---|---|---|---|
| Loại file | b0 | b0 | U8: 00 = HK, 01 = SCI1, 02 = SCI2 |
| Chỉ số file | b1–4 | b1–4 | U32 LE, từ 0 đến số file của loại đó trừ 1 |
| Kích thước khối | b5–6 | b5–8 | U16 LE trong TC, U32 LE trong TM; từ 1 đến 32768 byte |
| Tên file | — | b9–28 | STR(20), chỉ tên file. Tên ngắn được đệm 00; đọc đến byte 00 đầu tiên hoặc hết 20 byte |
| Kích thước file | — | b29–32 | U32 LE, tổng số byte |
| CRC-32 của file | — | b33–36 | U32 LE, CRC-32/ISO-HDLC tính trên toàn bộ nội dung file |
| Số khối | — | b37–40 | U32 LE, kích thước file chia cho kích thước khối, làm tròn lên. File rỗng có 0 khối |

Ví dụ `dat_sel sci1 0 1024` gửi `01 00 00 00 00 00 04` để chọn ảnh đầu tiên. Nếu ảnh dài 2500 byte, TM có b5–8 = `00 04 00 00` (1024), b29–32 = `C4 09 00 00` (2500) và b37–40 = `03 00 00 00` (3 khối). [Frame 03/01](../dal_obc_fsw/docs/icd1.2.md#cmd-03-01-frame)

<a id="cmd-03-02"></a>

## 03/02 · dat_get — đọc một khối của file đang chọn

| Chiều | LENGTH | Byte | Nội dung |
|---|---:|---|---|
| TC | 4 | b0–3 | U32 LE, chỉ số **khối** trong file đang chọn, bắt đầu từ 0 |
| TM | N | b0 đến b(N−1) | Đúng N byte nội dung file, bắt đầu tại vị trí `chỉ số khối × kích thước khối`. TM không kèm tên file hay chỉ số khối |

Với file 2500 byte và khối 1024 byte ở ví dụ trên, đọc lần lượt `dat_get 0`, `dat_get 1`, `dat_get 2`. Lệnh cuối gửi `02 00 00 00` và nhận 452 byte từ vị trí 2048. Ghép ba payload theo thứ tự, kiểm tra độ dài và CRC-32 với TM của `dat_sel`. File rỗng thì bỏ qua bước đọc khối. [Frame 03/02](../dal_obc_fsw/docs/icd1.2.md#cmd-03-02-frame)

<a id="cmd-03-03"></a>

## 03/03 · dat_des — bỏ chọn file

| Chiều | LENGTH | Payload |
|---|---:|---|
| TC · `dat_des` | 0 | Rỗng |
| TM ACK | 4 | b0–3: U32 LE, uptime OBC tính bằng giây |

FSW xóa trạng thái chọn file. File vẫn nằm trên OBC và có thể chọn file khác từ cùng danh sách bằng `dat_sel`. Ví dụ ACK `10 0E 00 00` biểu thị uptime 3600 giây. [Frame 03/03](../dal_obc_fsw/docs/icd1.2.md#cmd-03-03-frame)

<a id="cmd-03-04"></a>

## 03/04 · dat_del — xóa file theo loại và chỉ số

**TC 5 byte · TM 12 byte.** FSW xóa file trên OBC dựa vào loại và chỉ số trong danh sách hiện tại. Có thể gọi sau `dat_lst` mà không cần `dat_sel`.

| Chiều | Byte | Kiểu | Ý nghĩa |
|---|---|---|---|
| TC | b0 | U8 | 00 = HK, 01 = SCI1, 02 = SCI2 |
| TC | b1–4 | U32 LE | Chỉ số file cần xóa trong loại đã chọn |
| TM | b0–3 / b4–7 / b8–11 | Ba U32 LE | Số file HK / SCI1 / SCI2 còn lại trong danh sách |

Ví dụ theo danh sách 2 HK, 3 SCI1, 1 SCI2 ở trên, `dat_del sci1 1` gửi `01 01 00 00 00`. Sau khi xóa ảnh thứ hai, TM là `02 00 00 00 02 00 00 00 01 00 00 00`. Ảnh cũ ở chỉ số 2 chuyển về chỉ số 1; FSW cũng hủy lựa chọn file hiện tại. FSW từ chối xóa file CSV housekeeping đang hoạt động. [Frame 03/04](../dal_obc_fsw/docs/icd1.2.md#cmd-03-04-frame)

<a id="cmd-03-05"></a>

## 03/05 · dat_mrk — gắn hoặc bỏ nhãn của file đang chọn

| Chiều | LENGTH | Payload |
|---|---:|---|
| TC | 1 | b0: U8, 00 = bỏ nhãn; 01–FE = đặt nhãn tương ứng. FF dành riêng cho bộ lọc của `dat_lst` |
| TM ACK | 4 | b0–3: U32 LE, uptime OBC tính bằng giây |

Ví dụ sau khi tải file và kiểm tra CRC-32, gửi `dat_mrk 1` (payload `01`) **trước** `dat_des` để gắn nhãn 1 cho đúng file đang chọn. Lần sau, `dat_lst 1` đếm các file mang nhãn đó, còn `dat_lst 0` đếm các file chưa gắn nhãn. [Frame 03/05](../dal_obc_fsw/docs/icd1.2.md#cmd-03-05-frame)
