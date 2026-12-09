# ICD v1.2 · Số byte và cấu trúc payload TC/TM

Bảng bao gồm 42 địa chỉ của ICD v1.2. Cột 2 lấy LENGTH từ bảng TC và TM chi tiết trong PDF. Cột 3 ghi các trường theo thứ tự truyền, gồm cả những cách chia trường do DAL định nghĩa khi PDF chỉ quy định một mảng byte. Nhấn vào tên lệnh để xem offset, bit và frame tương ứng. [PDF gốc](icd/BEE-DAL_ICDr1p2_EE-TMTC.pdf) · [Bảng chức năng FSW](icd_v1p2_fsw_functions.md)

**Cách đọc.** Đơn vị là byte (B). Ví dụ, `0 / 8 → 4` nghĩa là TC GET rỗng hoặc TC SET dài 8 B, TM thành công dài 4 B. Offset b0 là byte đầu payload (byte 5 của frame). Mỗi frame có thêm 7 B gồm START 1 B, TYPE/ACK 1 B, ADDR/CODE 1 B, LENGTH 2 B và CRC16 2 B. Ví dụ payload 32 B cho frame 39 B.

**Kiểu dữ liệu.** U/I là số nguyên không dấu/có dấu. U8/I8 = 1 B, U16/I16 = 2 B, U24 = 3 B, U32/I32/F32 = 4 B. Các trường nhiều byte dùng little-endian. **ACK4** là uptime hệ thống tính bằng giây, U32. **ERR 03** là mã lỗi ở header, LENGTH = 0. Với lệnh chưa triển khai, cột 2 vẫn ghi kích thước TM thành công mà PDF quy định.

<a id="uvc-ctl-bytes"></a>

## Ví dụ đọc payload · uvc_ctl (01/11)

Đọc từ trái sang phải. **b0 chọn loại thiết bị**, **b1 chọn camera hoặc board**, **b2 chọn sensor trên board**, **b3 chọn hành động**. Các ví dụ dùng request ID 1001 (U32 LE). Mỗi ô là một byte hex.

| Yêu cầu | b0 loại | b1 camera/board | b2 sensor | b3 action | b4 | b5 | b6 | b7 |
|---|---|---|---|---|---|---|---|---|
| USB camera 2 chụp JPEG | 01 | 02 | 00 | 01 | E9 | 03 | 00 | 00 |
| MIPI board 2, chọn sensor 3 rồi chụp RAW + PNG | 02 | 02 | 03 | 01 | E9 | 03 | 00 | 00 |
| EXP IR camera 0 chụp ảnh nhiệt | 03 | 00 | 00 | 01 | E9 | 03 | 00 | 00 |

Cả ba frame có header `A5 01 11 08 00`, tiếp theo là 8 byte ở bảng trên rồi CRC16. Khi muốn chỉ chọn tuyến MIPI, dùng cấu hình 01/10. ACK của 01/11 là uptime 4 byte. Dùng 01/12 để theo dõi kết quả.

## TYPE 0x00 · Kiểm tra liên lạc

| Địa chỉ và lệnh | TC → TM theo PDF (B) | Cấu trúc payload theo thứ tự byte |
|---|---|---|
| 00/00 [ping](../dal_obc_fsw/docs/icd1.2.md#cmd-00-00-payload) | 0 → 4 | **TC** rỗng.<br>**TM** `b0–b3` uptime U32 LE (ACK4). |

## TYPE 0x01 · Hệ thống, nguồn, cảm biến và cơ cấu chấp hành

| Địa chỉ và lệnh | TC → TM theo PDF (B) | Cấu trúc payload theo thứ tự byte |
|---|---|---|
| 01/00 [sys_info](../dal_obc_fsw/docs/icd1.2.md#cmd-01-00-payload) | 0 / 1 → 96 | **TC** GET rỗng hoặc self-test U8 = 1.<br>**TM** header 12 B (schema U8, số board U8, mask online U8, chẩn đoán U8, epoch U32, dự phòng 4 B) + 3 bản ghi × 28 B. Mỗi board gồm ID U8, online U8, phiên bản HW 3 B, phiên bản FW 3 B, build ID 20 B. ID 1 PDU, 2 EXP, 3 OBC.<br>**Offset TM** `b0` schema, `b1` số board, `b2` online_mask, `b3` diagnostic, `b4–b7` epoch, `b8–b11` dự phòng, `b12–b39` board PDU, `b40–b67` board EXP, `b68–b95` board OBC. |
| 01/01 [sys_rtc_cfg](../dal_obc_fsw/docs/icd1.2.md#cmd-01-01-payload) | 0 / 4 → 4 | **TC** GET rỗng hoặc SET Unix epoch UTC U32. DAL có thêm TC 8 byte chọn đối tượng/thao tác.<br>**TM** Unix epoch UTC U32. |
| 01/02 [pwr_adj_cfg](../dal_obc_fsw/docs/icd1.2.md#cmd-01-02-payload) | 0 / 8 → 8 | **TC GET** rỗng.<br>**TC SET** VOUT đích U16 (mV) + 6 B dự phòng.<br>**TM** 4 × U16 lần lượt là VOUT đích (mV), áp đo (mV), dòng đo (mA), cờ trạng thái/hợp lệ.<br>**Offset TC SET** `b0–b1` VOUT đích, `b2–b7` dự phòng.<br>**Offset TM** `b0–b1` setpoint, `b2–b3` áp đo, `b4–b5` dòng đo, `b6–b7` cờ. |
| 01/03 [pwr_en](../dal_obc_fsw/docs/icd1.2.md#cmd-01-03-payload) | 0 / 2 → 2 | **TC GET** rỗng.<br>**TC SET** 1 × U16. Bit 0–12 chọn rail, 13 ON/OFF, 14 force OFF cho EXP, 15 dự phòng.<br>**TM** 1 × U16. Bit 0–12 là trạng thái ON, bit 13/14/15 xác nhận dữ liệu hợp lệ của OBC/EXP/PDU. |
| 01/04 [pwr_stat](../dal_obc_fsw/docs/icd1.2.md#cmd-01-04-payload) | 1 → N ≤ 200 | **TC** selector U8 (0 tất cả, 1 đo nguồn, 2 enable, 3 lỗi).<br>**TM** header 6 B + K bản ghi × 6 B + trailer PDU 16 B. Header gồm selector U8, phiên bản U8, K U16, mask lỗi U16. Mỗi bản ghi gồm descriptor U16 (nguồn, board, cờ), áp U16 mV, dòng I16 mA. Trailer gồm mask hợp lệ U16, status flags U16, mode U8, TPS state U8, nhiệt độ I16, tuổi mẫu U32, VOUT đích U16, dự phòng 2 B. Hiện selector 0/1/2 trả lần lượt 184/118/100 B, selector 3 trả 22 + 6×K B.<br>**Offset TM** `b0` selector, `b1` phiên bản, `b2–b3` K, `b4–b5` mask lỗi. Mỗi bản ghi bắt đầu ở r = 6 + 6×i (i từ 0): r+0…1 descriptor, +2…3 áp, +4…5 dòng. Trailer bắt đầu ở t = 6 + 6×K: t+0…1 mask, +2…3 flags, +4 mode, +5 TPS, +6…7 nhiệt độ, +8…11 tuổi mẫu, +12…13 VOUT đích, +14…15 dự phòng. |
| 01/05 [sen_cfg](../dal_obc_fsw/docs/icd1.2.md#cmd-01-05-payload) | 0 / 8 → 8 | **TC GET** rỗng.<br>**TC SET** b0 chọn BME (1) hoặc IMU (2). BME dùng b1=0, b2–5 lần lượt là oversampling nhiệt độ/áp suất/độ ẩm và filter, b6–7=0. IMU dùng b1 chọn accel/gyro/free-fall/wake-up, b2–3 là ODR + scale hoặc ngưỡng + thời lượng, b4–7=0.<br>**TM** gồm 8 × U8 cho cả hai sensor. b0 oversampling nhiệt độ/áp suất + valid BME, b1 oversampling độ ẩm/filter, b2 accel ODR/scale + gyro ODR, b3 gyro scale, b4 hai thời lượng free-fall/wake-up, b5 ngưỡng wake-up, b6 ngưỡng free-fall + valid IMU, b7 dự phòng. |
| 01/06 [sen_stat](../dal_obc_fsw/docs/icd1.2.md#cmd-01-06-payload) | 1 → N ≤ 200 | **TC** selector U8.<br>**TM** mỗi nhóm bắt đầu bằng mask hợp lệ U16 rồi các giá trị I16. Nhóm 1 nhiệt độ = 2 + 11×2 = 24 B (OBC board + 4 NTC, PDU board, EXP board + 4 NTC). Nhóm 2 BME = 2 + 3×2 = 8 B (nhiệt độ, áp suất, độ ẩm). Nhóm 3 IMU = 2 + 7×2 = 16 B (nhiệt độ, accel XYZ, gyro XYZ). Nhóm 4 flow = 2 + 4×2 = 10 B (lưu lượng, nhiệt độ từng kênh). Selector 0 nối bốn nhóm theo thứ tự trên = 58 B.<br>**Offset TM all** `b0–b23` nhóm nhiệt độ, `b24–b31` nhóm BME, `b32–b47` nhóm IMU, `b48–b57` nhóm flow. |
| 01/10 [uvc_cfg](../dal_obc_fsw/docs/icd1.2.md#cmd-01-10-payload) | 0 / 32 → 32 | **TC GET** rỗng, trả USB 1. **TC SET/TM** b0 loại (1 USB, 2 MIPI, 3 IR), b1 camera/board, b2 sensor (USB/IR=0), b3=1. **USB** b4–5 mask, b6 format (1 MJPG), b7=0, b8–11 width/height (2×U16), b12–15 FPS tử/mẫu (2×U16), b16 exposure mode, b17–20 exposure time, b21–22 gain, b23 autofocus, b24–25 focus, b26 auto WB, b27–28 WB temperature, b29–30 brightness, b31 LED duty. **MIPI** b4–7 request ID chọn tuyến, b8–31=0. **IR** b4 model (1 MLX90640, 2 MLX90642), b5 địa chỉ I²C, b6 format (1 int16, 2 float32), b7 Hz, b8–9 emissivity ×1000, b10–31=0. TM USB trả cấu hình hiệu lực, MIPI/IR trả lại yêu cầu đã nhận. |
| 01/11 [uvc_ctl](../dal_obc_fsw/docs/icd1.2.md#cmd-01-11-payload) | 8 → 4 | **TC** b0 loại, b1 camera/board, b2 sensor MIPI hoặc 0, b3 action (1 chụp; riêng IR có 2 init, 3 bật buffer, 4 tắt buffer), b4–7 request ID U32 LE. **TM** b0–3 uptime U32 LE. [Ba ví dụ từng byte](#uvc-ctl-bytes). |
| 01/12 [uvc_stat](../dal_obc_fsw/docs/icd1.2.md#cmd-01-12-payload) | 0 → 6 | **TC** rỗng. **TM** b0–1 USB: mỗi camera một nibble (0 unknown, 1 queued, 2 capturing, 3 saved, 4 lỗi capture/LED, 5 thiếu file). b2–3 MIPI: bit 4–5 state, 6 capture/route, 7 board trừ 1, 8–9 sensor, 10–15 tag, 0–3 dự phòng. b4 IR0, b5 IR1: bit 0–2 phase (0 idle, 1 capturing, 2 đã chụp trên EXP, 3 đã lưu trên OBC, 4 lỗi, 5 initializing, 6 initialized, 7 chưa xác nhận); bit 6 buffer ON, bit 7 trạng thái buffer đã biết, bit 3–5 dự phòng. |
| 01/13 [thm_cfg](../dal_obc_fsw/docs/icd1.2.md#cmd-01-13-payload) | 0 / 32 → 32 | GET rỗng. SET b0=01/02 (một tham số) hoặc A1/A2 (toàn bộ), b1 là index từ 1. TM 02 3F và sáu bản ghi. [Từng byte](icd_v1p2_command_details.md#cmd-01-13). |
| 01/14 [thm_ctl](../dal_obc_fsw/docs/icd1.2.md#cmd-01-14-payload) | 8 → 4 | **TC** loại đầu ra U8 (1 heater, 2 IR), kênh U8 từ 1, thao tác U8, duty U8, thời lượng U32 ms.<br>**TM** `b0–b3` uptime U32 LE (ACK4).<br>**Offset TC** `b0` loại đầu ra, `b1` kênh, `b2` thao tác, `b3` duty, `b4–b7` thời lượng. |
| 01/15 [thm_stat](../dal_obc_fsw/docs/icd1.2.md#cmd-01-15-payload) | 0 → 8 | **TC** rỗng.<br>**TM** 4 × U8 heater 0–3 + 2 × U8 IR 0–1 + 2 B dự phòng. Mỗi byte kênh dùng bit 7 cho running và bit 0–6 cho duty %.<br>**Offset TM** `b0–b3` heater 0–3, `b4–b5` IR 0–1, `b6–b7` dự phòng. |
| 01/16 [fld_cfg](../dal_obc_fsw/docs/icd1.2.md#cmd-01-16-payload) | 0 / 32 → 32 | b0 thiết bị, b1 kênh, b2 thao tác; xem bảng chi tiết theo liên kết. |
| 01/17 [fld_ctl](../dal_obc_fsw/docs/icd1.2.md#cmd-01-17-payload) | 8 → 4 | b0 thiết bị, b1 kênh, b2 thao tác; xem bảng chi tiết theo liên kết. |
| 01/18 [fld_stat](../dal_obc_fsw/docs/icd1.2.md#cmd-01-18-payload) | 0 → 16 | **TC** rỗng.<br>**TM** mask lệnh van U8, mask van hợp lệ U8, cờ actuator U8, loại U11 U8, tần số U11 U16, Vpp U11 U8, tần số U15 U16, Vpp bốn kênh U15 (4 × U8), trạng thái 2 flow sensor và 1 B dự phòng.<br>**Offset TM** `b0` mask van, `b1` mask hợp lệ, `b2` cờ actuator, `b3` loại U11, `b4–b5` tần số U11, `b6` Vpp U11, `b7–b8` tần số U15, `b9–b12` Vpp kênh 0–3, `b13/b14` trạng thái Flow 0/1, `b15` dự phòng. |
| 01/19 [rba_cfg](../dal_obc_fsw/docs/icd1.2.md#cmd-01-19-payload) | 0 / 32 → 32 | SET: b0 đối tượng, b1 kênh, b2 trường, b3–4 giá trị, b5–31 dự phòng. TM: b0–11 max speed/duty/PWM, b12–19 mode/HOME/MIN/MAX của hai motor, b20–31 hai bản ghi wire (ms, attempts, peak mA) mỗi bản ghi 3 × U16 LE. |
| 01/1A [rba_ctl](../dal_obc_fsw/docs/icd1.2.md#cmd-01-1a-payload) | 8 → 4 | b0 = 01/A1 cho motor/cụm motor, 02/A2 cho wire/cụm wire, b1 = 01/02 cho M0/M1 hoặc 01 cho cả cụm, b2 thao tác, b3 tốc độ, b4–7 đối số. ACK uptime U32 LE. |
| 01/1B [rba_stat](../dal_obc_fsw/docs/icd1.2.md#cmd-01-1b-payload) | 0 → 16 | **TC** rỗng.<br>**TM** b0–5 lần lượt là cờ driver, mask limit active, mask limit valid, cờ motor, state motor 0, state motor 1 (6 × U8). b6–13 là vị trí motor 0/1 (2 × I32). b14–15 là tốc độ từng motor (2 × U8). Nibble cao b1/b2 chứa kết quả Wire 0/1; nibble cao b3 chứa phase, wire và bit hợp lệ. |
| 01/20 [lev_calib](../dal_obc_fsw/docs/icd1.2.md#cmd-01-20) | 0 / 130 → 130 | **TC** GET rỗng, SET 130 B.<br>**TM theo PDF** 130 B. Chưa có handler chia trường trong FSW; yêu cầu đúng độ dài hiện trả ERR 03. |
| 01/21 [lev_cfg](../dal_obc_fsw/docs/icd1.2.md#cmd-01-21) | 0 / 32 → 32 | **TC** GET rỗng, SET 32 B.<br>**TM theo PDF** 32 B. Chưa có handler chia trường trong FSW; yêu cầu đúng độ dài hiện trả ERR 03. |
| 01/22 [lev_ctl](../dal_obc_fsw/docs/icd1.2.md#cmd-01-22) | 8 → 4 | **TC** 8 B.<br>**TM theo PDF** ACK4. Chưa có handler chia trường trong FSW; yêu cầu đúng độ dài hiện trả ERR 03. |
| 01/23 [lev_stat](../dal_obc_fsw/docs/icd1.2.md#cmd-01-23) | 0 → 16 | **TC** rỗng.<br>**TM theo PDF** 8 × U16 trạng thái LEV. Chưa có handler chia trường trong FSW; yêu cầu đúng độ dài hiện trả ERR 03. |

## TYPE 0x02 · Điều khiển thí nghiệm

| Địa chỉ và lệnh | TC → TM theo PDF (B) | Cấu trúc payload theo thứ tự byte |
|---|---|---|
| 02/00 [exp_stat](../dal_obc_fsw/docs/icd1.2.md#cmd-02-00-payload) | 0 → 1 | **TC** rỗng.<br>**TM** trạng thái U8. Bit 0–2 state PC, 3 activated, 4 lỗi PC, 5–7 trạng thái Dosing. |
| 02/01 [exp_cfg](../dal_obc_fsw/docs/icd1.2.md#cmd-02-01-payload) | 0 / 32 → 32 | **TC có payload** b1=1 instance; b0=1 Dosing (b2=1 ghi config, 2 đọc config, 3 đọc status); b0=2 PC, b2 nhóm, b3 route/profile, b4 case/field, b5–8 giá trị U32, b9–31 dự phòng. Valve map dùng b3–6 (4 × U8), route dùng mask U8 ở b5. Với trường tên profile, b5–27 chứa tối đa 23 ký tự ASCII, b28–31 bằng 0.<br>**TM** SET trả bản sao 32 B đã chấp nhận. GET trả tổng độ dài JSON U16 + offset U16 + vùng JSON 28 B có đệm zero.<br>**Offset TM khi GET** `b0–b1` tổng độ dài, `b2–b3` offset, `b4–b31` dữ liệu JSON. |
| 02/02 [exp_ctl](../dal_obc_fsw/docs/icd1.2.md#cmd-02-02-payload) | 8 → 4 | **TC** đối tượng U8 + instance U8 + thao tác U8 + selector U8 + dự phòng 4 B.<br>**TM** `b0–3` uptime U32 LE (ACK4).<br>**Offset TC** `b0` Dosing/PC, `b1` instance, `b2` thao tác, `b3` bước/case/preset, `b4–7` dự phòng. |
| 02/03 [thp_cfg](../dal_obc_fsw/docs/icd1.2.md#cmd-02-03-payload) | 0 / 32 → 32 | Chưa triển khai (ERR 03). |
| 02/04 [thp_en](../dal_obc_fsw/docs/icd1.2.md#cmd-02-04-payload) | 0 / 1 → 1 | Chưa triển khai (ERR 03). |
| 02/05 [mon_cfg](../dal_obc_fsw/docs/icd1.2.md#cmd-02-05) | 0 / 32 → 32 | **TC** GET rỗng, SET 32 B.<br>**TM theo PDF** 32 B. Chưa có handler chia trường trong FSW; yêu cầu đúng độ dài hiện trả ERR 03. |
| 02/06 [mon_en](../dal_obc_fsw/docs/icd1.2.md#cmd-02-06) | 0 / 1 → 1 | **TC** GET rỗng, SET 1 B.<br>**TM theo PDF** 1 B. Chưa có handler chia trường trong FSW; yêu cầu đúng độ dài hiện trả ERR 03. |
| 02/07 [rsv_op1](../dal_obc_fsw/docs/icd1.2.md#cmd-02-07) | 32 → 4 | **TC** 32 B.<br>**TM theo PDF** ACK4. Chưa có handler chia trường trong FSW; yêu cầu đúng độ dài hiện trả ERR 03. |
| 02/08 [rsv_op2](../dal_obc_fsw/docs/icd1.2.md#cmd-02-08) | 32 → 32 | **TC** 32 B.<br>**TM theo PDF** 32 B. Chưa có handler chia trường trong FSW; yêu cầu đúng độ dài hiện trả ERR 03. |
| 02/09 [rsv_op3](../dal_obc_fsw/docs/icd1.2.md#cmd-02-09) | 0 / 32 → 32 | **TC** GET rỗng, SET 32 B.<br>**TM theo PDF** 32 B. Chưa có handler chia trường trong FSW; yêu cầu đúng độ dài hiện trả ERR 03. |

## TYPE 0x03 · Truyền file

| Địa chỉ và lệnh | TC → TM theo PDF (B) | Cấu trúc payload theo thứ tự byte |
|---|---|---|
| 03/00 [dat_lst](../dal_obc_fsw/docs/icd1.2.md#cmd-03-00-payload) | 1 → 12 | **TC** mark filter U8 (255 = tất cả).<br>**TM** số file HK U32 + SCI1 U32 + SCI2 U32.<br>**Offset TM** `b0–b3` số file HK, `b4–b7` số file SCI1, `b8–b11` số file SCI2. |
| 03/01 [dat_sel](../dal_obc_fsw/docs/icd1.2.md#cmd-03-01-payload) | 7 → 41 | **TC** loại file U8 + index U32 + chunk size yêu cầu U16.<br>**TM** loại U8 + index U32 + chunk size đã chọn **U32** + tên file 20 B + kích thước file U32 + CRC32 file U32 + số chunk U32. Tổng 1 + 4 + 4 + 20 + 4 + 4 + 4 = 41 B.<br>**Offset TC** `b0` loại, `b1–b4` index, `b5–b6` chunk size.<br>**Offset TM** `b0` loại, `b1–b4` index, `b5–b8` chunk size, `b9–b28` tên file, `b29–b32` file size, `b33–b36` CRC32, `b37–b40` số chunk. |
| 03/02 [dat_get](../dal_obc_fsw/docs/icd1.2.md#cmd-03-02-payload) | 4 → N | **TC** chỉ số chunk U32 (bắt đầu từ 0).<br>**TM** N byte nội dung file. N tối đa bằng chunk size đã chọn (tối đa 32768 B); chunk cuối có thể ngắn hơn. |
| 03/03 [dat_des](../dal_obc_fsw/docs/icd1.2.md#cmd-03-03-payload) | 0 → 4 | **TC** rỗng.<br>**TM** `b0–b3` uptime U32 LE (ACK4). |
| 03/04 [dat_del](../dal_obc_fsw/docs/icd1.2.md#cmd-03-04-payload) | 5 → 12 | **TC** loại file U8 + index U32.<br>**TM** số file còn lại theo loại HK, SCI1, SCI2 (3 × U32).<br>**Offset TC** `b0` loại, `b1–b4` index.<br>**Offset TM** `b0–b3` số file HK, `b4–b7` số file SCI1, `b8–b11` số file SCI2. |
| 03/05 [dat_mrk](../dal_obc_fsw/docs/icd1.2.md#cmd-03-05-payload) | 1 → 4 | **TC** mark mới U8.<br>**TM** `b0–b3` uptime U32 LE (ACK4). |

## TYPE 0x04 · Telemetry

| Địa chỉ và lệnh | TC → TM theo PDF (B) | Cấu trúc payload theo thứ tự byte |
|---|---|---|
| 04/00 [tm_get](../dal_obc_fsw/docs/icd1.2.md#cmd-04-00-payload) | 0 → 57 | **TC** rỗng.<br>**TM** epoch U32, system status I8, boot count U32, nhiệt độ PDU/EXP/OBC (3 × I16), NTC0–3 EXP (4 × I16), MLX trung bình I16, BME nhiệt độ I16/áp suất U16/độ ẩm U16, IMU nhiệt độ + accel XYZ + gyro XYZ (7 × I16), SLF1 và SLF2 mỗi kênh nhiệt độ + lưu lượng (2 × I16/kênh), RBA status U16, TA status U16. Tổng 57 B; MLX trung bình hiện trả mã thiếu dữ liệu 0x8000.<br>**Offset TM** `b0–b3` epoch, `b4` system status, `b5–b8` boot count, `b9–b10` nhiệt độ PDU, `b11–b12` nhiệt độ EXP, `b13–b14` nhiệt độ OBC, `b15–b22` NTC0–3, `b23–b24` MLX trung bình, `b25–b26` BME nhiệt độ, `b27–b28` BME áp suất, `b29–b30` BME độ ẩm, `b31–b44` IMU, `b45–b48` SLF1, `b49–b52` SLF2, `b53–b54` RBA status, `b55–b56` TA status. |
| 04/01 [tm_cfg](../dal_obc_fsw/docs/icd1.2.md#cmd-04-01) | 0 / 8 → 8 | **TC** GET rỗng, SET 8 B.<br>**TM theo PDF** 8 B. Chưa có handler chia trường trong FSW; yêu cầu đúng độ dài hiện trả ERR 03. |

Bảng tổng hợp trong PDF ghi ACK cho thp_en và mon_en, nhưng bảng TM chi tiết của cả hai ghi LENGTH = 1. Bảng trên dùng 1 B cho hai địa chỉ này. Địa chỉ dự phòng 02/07 hiện chưa có trường reboot hoặc board đích trong FSW. [Định nghĩa payload DAL](../dal_obc_fsw/docs/icd-v1p2-payload-contracts.md) · [Dispatcher FSW](../dal_obc_fsw/src/services/bee_dal_tmtc_service.c)
