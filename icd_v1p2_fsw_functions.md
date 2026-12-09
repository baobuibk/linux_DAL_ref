# Chức năng thực tế của từng lệnh ICD v1.2 trong DAL OBC FSW

Đối chiếu ngày 25/11/2026 với bảng 8 của [PDF ICD v1.2](icd/BEE-DAL_ICDr1p2_EE-TMTC.pdf), [dispatcher của FSW](../dal_obc_fsw/src/services/bee_dal_tmtc_service.c) và [bộ dịch lệnh console](../dal_obc_fsw/src/services/flight_console_service.c). Bảng bao gồm cả lệnh có trong FSW nhưng DALTUI chỉ dùng một phần. Địa chỉ viết theo hệ hex, dạng TYPE/ADDR. Trong 42 lệnh, 32 có xử lý trong FSW, gồm một lệnh telemetry còn thiếu dữ liệu. Mười địa chỉ còn lại trả `ERR 03` cho yêu cầu đúng độ dài. Các mô tả dựa trên mã nguồn. Những chức năng đã được người vận hành xác nhận trên board có ghi kết quả ngay trong bảng.

## 00 và 01 · Hệ thống, nguồn, cảm biến, camera và cơ cấu chấp hành

| TYPE/ADDR | Lệnh | Đối tượng | Chức năng hiện tại và dữ liệu trả về |
|---|---|---|---|
| 00/00 | `ping` | OBC | Kiểm tra đường lệnh tới FSW. Trả số giây uptime của OBC. |
| 01/00 | `sys_info` | OBC, EXP, PDU | Đọc nhận dạng, trạng thái online, phiên bản phần cứng/phần mềm và build ID khi có. Tùy chọn `self_test` chạy kiểm tra ngoại vi ba board; `self_test status` đọc tiến độ và tên CSV trong nhóm HK. |
| 01/01 | `sys_rtc_cfg` | Đồng hồ OBC | GET đọc Unix epoch. SET chỉnh giờ hệ thống Linux và thử đồng bộ RTC phần cứng. TC mở rộng 8 byte chọn RTC, reboot OBC, reset EXP, reset ứng dụng PDU hoặc vào bootloader PDU. TM trả epoch OBC. |
| 01/02 | `pwr_adj_cfg` | PDU, TPS55287 | GET đọc điện áp đích VOUT, điện áp/dòng đo và cờ hợp lệ. SET đặt VOUT từ 800 đến 20.000 mV. PDU có thể bật TRANS để cấp nguồn cho TPS55287. Dùng `pwr_en` để bật/tắt đầu ra VOUT. |
| 01/03 | `pwr_en` | 13 đường nguồn OBC, EXP, PDU | Bật/tắt một hoặc nhiều đường nguồn và đọc trạng thái. **OBC:** AI, FPGA, USB1–4, MIPI1–2. **EXP:** 12V_EXP (nguồn chung cho heater/IR), SLN_HD, MOTOR. **PDU:** VOUT, TRANS. Một SET áp dụng cùng trạng thái cho các đường đã chọn. Cho phép force OFF khi chỉ chọn rail EXP. Xem ví dụ và bit mask bên dưới. |
| 01/04 | `pwr_stat` | Giám sát nguồn của ba board | Chọn báo cáo `all`, `monitor`, `enable` hoặc `error`. **OBC:** 5V_SAMA7, 5V_FPGA, 3V3, 5V_AI, PMIC_3V3, PMIC_DDR_1V35, PMIC_CORE_1V15, PMIC_CPU_1V15 và trạng thái tám công tắc nguồn. **EXP:** PAC1934 cho 12V_MOTOR, 12V_EXP, 5V_EXP, 5V_SLN_HD và ba tín hiệu enable. **PDU:** VOUT, TRANS, INPUT_12V, INPUT_5V cùng trạng thái PDU/TPS, nhiệt độ, độ mới và độ hợp lệ. Báo cáo error lọc lỗi đọc dữ liệu; kiểm tra cờ fault PDU riêng. |
| 01/05 | `sen_cfg` | BME và IMU trên EXP | GET đọc cấu hình cả hai cảm biến. Mỗi SET chọn một nhóm: BME đặt oversampling nhiệt độ, áp suất, độ ẩm và bộ lọc; IMU đặt tốc độ lấy mẫu/thang đo của accelerometer hoặc gyroscope, hoặc ngưỡng/thời gian free-fall và wake-up. |
| 01/06 | `sen_stat` | OBC, PDU, EXP | `temperature` đọc nhiệt độ board OBC + NTC1–4 OBC, nhiệt độ PDU, nhiệt độ board EXP + NTC1–4 EXP. `bme` đọc nhiệt độ, áp suất, độ ẩm EXP. `imu` đọc nhiệt độ, gia tốc XYZ và vận tốc góc XYZ. `flow` đọc lưu lượng và nhiệt độ của cả hai flow sensor EXP. `all` gộp bốn nhóm. Mỗi nhóm có mask hợp lệ. |
| 01/10 | `uvc_cfg` | USB, MIPI, EXP IR | GET rỗng trả USB 1. SET cấu hình USB, chọn tuyến MIPI hoặc đặt model, địa chỉ, format, Hz và emissivity cho EXP IR. |
| 01/11 | `uvc_ctl` | USB, MIPI, EXP IR | Chụp JPEG USB, chọn tuyến rồi chụp RAW/PNG MIPI, hoặc chụp ảnh nhiệt EXP. IR còn có init và bật/tắt buffer. ACK trả uptime. |
| 01/12 | `uvc_stat` | USB, MIPI, EXP IR | Bản tin 6 byte gồm trạng thái USB (2 B), MIPI (2 B), IR0 và IR1 (1 B mỗi camera). Phân biệt ảnh đã chụp trên EXP và đã lưu trên OBC. Bản MIPI trước khi đổi layout đã PASS trên OBC; layout mới cần thử lại trên board. |
| 01/13 | `thm_cfg` | Heater 1–4, IR LED 1–2 trên EXP | GET đọc cấu hình. SET từng trường hoặc ghi toàn bộ một kênh (A1/A2). Với từng heater, SET duty tối đa, tốc độ thay đổi duty và thời gian ON tối đa. Với từng IR LED, SET riêng duty tối đa, duty đặt trước (0–100%), PWM (100–100.000 Hz) hoặc thời gian ON (0–5000 ms, 0 cho sáng liên tục). Duty có thể cập nhật khi đang sáng. Schema 1 cũ còn hỗ trợ giới hạn thời gian tại duty tối đa và khoảng nghỉ tối thiểu. |
| 01/14 | `thm_ctl` | Heater 1–4, IR LED 1–2 trên EXP | Heater: chạy kênh đã chọn với duty và thời lượng, hoặc OFF. IR LED: ON theo cấu hình lưu ở EXP, OFF, chạy duty chỉ định hoặc yêu cầu khởi động chế độ camera feedback của driver IR. Điều khiển PI theo profile IR dùng `thm_ctl`. ACK trả uptime. |
| 01/15 | `thm_stat` | Heater 1–4, IR LED 1–2 trên EXP | Đọc cờ đang chạy và duty logic thực tế của cả sáu kênh. IR đang ON có thể có duty logic 0% do đây là mức drive thấp nhất. Dùng OFF để tắt PWM. |
| 01/16 | `fld_cfg` | Van, flow, bơm và cấu hình fluidic của EXP | Ánh xạ bốn van, đặt độ rộng xung van, chọn flow 0/1 và chu kỳ log, đặt water/IPA, đọc status, sample cache hoặc product ID từng sensor, cấu hình đường van cho từng chế độ, chỉnh profile và resume. Riêng nhóm này cho chọn loại driver bơm U11 (Lowdriver/Highdriver), detect U11/U15 và hỏi kết quả theo request ID. GET trả phần đầu JSON cấu hình. Các trường profile được liệt kê dưới bảng. |
| 01/17 | `fld_ctl` | Bốn van, bơm U11 và U15 trên EXP | Flow sensor 0/1: enable/disable, init, acquire sample. Gửi mask đóng/mở bốn van. U11: bật/tắt, đặt tần số 8–1992 Hz và điện áp 0–150 Vpp. U15: bật/tắt, đặt tần số chung 50–800 Hz và điện áp 0–250 Vpp riêng cho ngõ ra 0–3 (kênh 1–4 trên dây). Đây là thao tác tay; trình tự dosing B1/B2/B3 chưa có lệnh ICD riêng. |
| 01/18 | `fld_stat` | Driver van và bơm trên EXP | Đọc mask lệnh van và mask hợp lệ, trạng thái rail, driver van ready/busy, bơm busy, cờ init/enable U11 và U15, loại U11, tần số và Vpp từng ngõ ra. Mask van phản ánh lệnh đã gửi; b13/14 trả về trạng thái enable, valid và health của Flow 0/1. |
| 01/19 | `rba_cfg` | Motor 0–1 trên EXP | GET đọc cả hai motor. SET một trường trên một motor rồi đọc lại: tốc độ tối đa 1–1000 bước/s, drive duty 1–80%, PWM 80/100/200/2000 Hz, hoặc mode MANUAL/OPERATION. GET trả cả mode và ánh xạ HOME/MIN/MAX. Burn wire: cấu hình và đọc burn time từng dây. |
| 01/1A | `rba_ctl` | Driver và hai motor EXP | Init/disable driver, xóa lỗi DRV8910 bằng clear_faults; move tương đối theo số bước, move_limits có kiểm tra mode OPERATION và MIN/MAX, goto vị trí tuyệt đối, jog CW/CCW, home; stop một motor hoặc cả hai, hoặc stop_hold một motor để giữ tại chỗ. Tốc độ tùy chọn trên lệnh chuyển động tối đa 200 bước/s. Burn wire: arm/fire một dây, abort cả cụm. |
| 01/1B | `rba_stat` | Driver, motor 0–1 và bốn đầu vào limit | Đọc driver init/asleep/fault/diagnostic, cờ giữ quyền burn wire, nguồn và mask valid/active của limit, trạng thái motor, vị trí bước, reference valid, chiều và tốc độ thực tế. Burn wire: trạng thái, dây đang hoạt động và kết quả từng dây. |
| 01/20 | `lev_calib` | LEV | Chưa triển khai đọc/ghi dữ liệu hiệu chuẩn. |
| 01/21 | `lev_cfg` | LEV | Chưa triển khai đọc/ghi cấu hình. |
| 01/22 | `lev_ctl` | LEV | Chưa triển khai điều khiển. |
| 01/23 | `lev_stat` | LEV | Chưa triển khai đọc trạng thái. |

### Chọn đúng lệnh khi thao tác nguồn

| Thao tác | Ví dụ đối số cho `dal_flight_console` | Tác động |
|---|---|---|
| Bật FPGA trên OBC | `pwr_en OBC FPGA_power on` | Bật rail FPGA. |
| Cấp nguồn chung cho heater trên EXP | `pwr_en EXP EXP12V on` | Bật rail 12V_EXP dùng chung. |
| Cho heater 2 gia nhiệt ở 20% trong 1 giây | `thm_ctl heater 2 set 20 1000` | Điều khiển riêng kênh heater 2, tùy giới hạn đã đặt và quyền điều khiển kênh. |
| Bật TRANS trên PDU | `pwr_en PDU TRANS on` | Bật TRANS. Đặt điện áp đích VOUT dùng `pwr_adj_cfg`. |

Mask toàn cục của `pwr_en` theo thứ tự bit tăng dần: 0–7 = AI, FPGA, USB1, USB2, USB3, USB4, MIPI1, MIPI2; 8–10 = EXP12V, SLN_HD, MOTOR; 11–12 = VOUT, TRANS. TM có thêm ba bit hợp lệ cho OBC, EXP và PDU. [Xử lý các đường nguồn](../dal_obc_fsw/src/services/power_en.c)

## 02 · Điều khiển thí nghiệm và profile nhiệt

| TYPE/ADDR | Lệnh | Đối tượng | Chức năng hiện tại và dữ liệu trả về |
|---|---|---|---|
| 02/00 | `exp_stat` | Dosing và PC trên EXP | Đọc đồng thời trạng thái bước Dosing và trạng thái, cờ activated, lỗi của PC. |
| 02/01 | `exp_cfg` | Dosing và PC trên EXP | Dosing: cấu hình, đọc lại tham số và trạng thái chi tiết. PC: đọc cờ chi tiết và cấu hình. GET trả tối đa 28 byte đầu của JSON kèm kích thước và offset. SET ánh xạ/xung van, kênh và chu kỳ flow, đường van, profile thí nghiệm và resume như nhóm fluidic. Bổ sung kiểm tra flow, độ trễ, số mẫu lỗi, enable bơm, tên profile, bật/tắt datalog và nạp lại mặc định. Chọn loại/detect bơm dùng `fld_cfg`. |
| 02/02 | `exp_ctl` | Dosing và PC trên EXP | Dosing: chạy B1/B2/B3, cả chuỗi, hoặc dừng. PC: activate/deactivate; chạy test, replace, circulation cho A, B hoặc cả hai; đặt preset đường ground; về standby, stop, reset lỗi. Các preset ground là protein_a, protein_b, precip_respol và precip_rsvb. |
| 02/03 | `thp_cfg` | — | Chưa triển khai (ERR 03). |
| 02/04 | `thp_en` | — | Chưa triển khai (ERR 03). |
| 02/05 | `mon_cfg` | Monitoring | Chưa triển khai cấu hình monitoring qua ICD. |
| 02/06 | `mon_en` | Monitoring | Chưa triển khai đọc/đặt trạng thái enable của monitoring qua ICD. |
| 02/07 | `rsv_op1` | Dự phòng | Chưa gán chức năng. |
| 02/08 | `rsv_op2` | Dự phòng | Chưa gán chức năng. |
| 02/09 | `rsv_op3` | Dự phòng | Chưa gán chức năng. |

**Chi tiết profile dùng chung của `fld_cfg` và `exp_cfg`.** Theo phạm vi global/test/replace/circulation, FSW cho đặt duration, minflow, hành động khi flow thấp (none/warn/stop), tần số/điện áp bơm và thể tích. Circulation có thời gian bơm ON/OFF và số chu kỳ. Global có thời gian settling sau tắt bơm, chế độ chạy theo thời gian/thể tích và thời gian bơm ON tối đa. Các đường van cấu hình được cho standby, test/replace/circulation A/B và bốn preset ground.

## 03 và 04 · File dữ liệu trên OBC và telemetry

| TYPE/ADDR | Lệnh | Đối tượng | Chức năng hiện tại và dữ liệu trả về |
|---|---|---|---|
| 03/00 | `dat_lst` | Kho file OBC | Đếm file theo ba loại HK (housekeeping), SCI1 (ảnh), SCI2 (log LWL/PC). Lọc theo mark: 0 = chưa đánh dấu, 1–254 = mark tương ứng, 255 = tất cả. Một lần list mới hủy lựa chọn file cũ. |
| 03/01 | `dat_sel` | Một file trên OBC | Chọn theo loại và index, ấn định kích thước chunk (1–32768 byte). Trả metadata để tải và kiểm tra file, gồm tên, kích thước, CRC32 và số chunk. |
| 03/02 | `dat_get` | File đã chọn | Đọc chunk theo chỉ số bắt đầu từ 0. Client ghép các phần và so CRC32 với metadata trước khi chấp nhận file. |
| 03/03 | `dat_des` | Phiên chọn file | Giải phóng lựa chọn hiện tại sau khi tải hoặc khi muốn kết thúc thao tác. File nguồn vẫn còn trên OBC. |
| 03/04 | `dat_del` | Kho file OBC | Xóa file theo loại và index. FSW bảo vệ CSV đang ghi của ngày hiện tại. Trả số file còn lại theo ba loại. |
| 03/05 | `dat_mrk` | File đã chọn | Gán mark 1–254 hoặc xóa mark bằng 0. Sau đó dùng `dat_lst` để lọc lại. |
| 04/00 | `tm_get` | Telemetry tổng hợp OBC, PDU, EXP | Đọc snapshot 57 byte gồm epoch, trạng thái dữ liệu, boot count, nhiệt độ ba board, bốn NTC EXP, BME/IMU EXP, lưu lượng/nhiệt độ hai flow sensor và trạng thái motor/ngõ nhiệt. Trường nhiệt độ trung bình toàn ảnh MLX còn báo unavailable. Lệnh đọc cache và không kích hoạt chụp ảnh. |
| 04/01 | `tm_cfg` | Telemetry | Chưa triển khai đọc/ghi cấu hình telemetry. |

### Nguồn đối chiếu

- [Bảng địa chỉ và định nghĩa payload từng lệnh](../dal_obc_fsw/docs/icd1.2.md)
- [Cách DALTUI chọn lệnh cho từng thao tác](../daltui/src/live.rs)
- [Đo nguồn và trạng thái PDU](../dal_obc_fsw/src/services/power_stat.c)
- [Mã hóa gói telemetry 57 byte](../dal_obc_fsw/src/services/tm_payload.c)
- [Checklist kiểm thử giao tiếp](../dal_obc_fsw/docs/icd-v1p2-communication-checklist.md)
