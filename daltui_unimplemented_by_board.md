# DALTUI · Chức năng còn thiếu theo board

Đối chiếu mã nguồn ngày 25/11/2026 cho hai chế độ **Console** và **RS-422**. **Chưa nối** nghĩa là thao tác trên giao diện chưa gửi được lệnh ICD v1.2 tương ứng tới FSW. **Một phần** nghĩa là đã có lệnh nhưng còn thiếu dữ liệu, thao tác hoặc điều kiện xác nhận để hoàn tất chức năng. Các ô chọn và ô EDIT chỉ sửa bản nháp được ghi cùng nút gửi cấu hình. Đây là kiểm tra mã nguồn; kết quả thử trên board được ghi riêng khi có xác nhận.

## OBC

| Vị trí trên DALTUI | Mức hỗ trợ | Phần còn thiếu |
|---|---|---|
| Overview → Refresh HK snapshot | Một phần | Đã đọc nhiệt độ, nguồn và telemetry qua `sen_stat`, `pwr_stat`, `tm_get`. Chưa lấy được toàn bộ snapshot HK của OBC, gồm dữ liệu BME688 tại OBC như điện trở gas. |
| Camera → USB/MIPI capture status | Một phần | Có trạng thái chụp. TM `uvc_stat` chưa cung cấp tên file, kích thước hay tra cứu kết quả theo ID đầy đủ. MIPI trả kết quả gần nhất và 6 bit thấp của ID. Dùng **Data transfer → SCI1** để tra file. |
| CFG → Flight software serial ports | Chưa nối | Trang này chỉ hướng dẫn kiểm tra cấu hình trên OBC. Chưa đọc/sửa cấu hình các cổng của service hoặc restart service từ DALTUI. Các thiết lập kết nối cục bộ của DALTUI dùng được. |

**MIPI CAM đã PASS trên OBC với payload trước ngày 26/11** theo xác nhận của người vận hành cho `uvc_ctl` (chọn tuyến/chụp) và `uvc_stat` (theo dõi kết quả). [Bảng chức năng ICD đã xác nhận](icd_v1p2_fsw_functions.md)

## EXP

| Subtab / khối | Mức hỗ trợ | Phần còn thiếu |
|---|---|---|
| Overview → Switched rails | Một phần | Bật/tắt rail thường qua `pwr_en` đã có. Khi EXP từ chối tắt vì rail đang có chủ sử dụng, DALTUI thiếu dữ liệu chủ sở hữu để hoàn tất luồng xác nhận tắt cưỡng bức. FSW có bit force cho rail EXP. |
| Pump U11 / Pump U15 → Driver setup | Chưa nối | Nút **Initialize** riêng của mỗi driver. Detect, đặt tần số, điện áp, bật/tắt và đọc trạng thái đã có ánh xạ. |
| Motors → Motor select / mode, Limit mapping, Limit polarity | Chưa nối | **Set mode**, **Read mode**, **Map limits**, **Read mapping**, **Set active levels**. Thiếu xác nhận mapping khiến **Move with limits** và **HOME** có thể bị chặn trước khi gửi. Max speed, duty và PWM đã dùng `rba_cfg`. |
| Crystallization → PC profile / PC operation | Một phần | **Read MCU profile** chưa nối. **Read detailed status** đọc `exp_stat` và cờ PC qua `exp_cfg pc status`. GET cấu hình mới trả trang JSON đầu tiên. Các lệnh cấu hình và chạy thí nghiệm đã có ánh xạ. |
| Crystallization → Manual pump U11 | Chưa nối | **Initialize U11** gặp cùng giới hạn với nút Initialize tại Pump U11. |
| Heaters → Heater profile | Một phần | **Read profile** đọc được heater 0. Chưa GET riêng profile heater 1–3 qua ICD hiện tại. Đã có SET theo kênh và đọc trạng thái chạy. |
| IR Camera → Config | Một phần | Apply config, bật/tắt I²C buffer và Initialize đã nối. Chưa hỗ trợ lập trình lại địa chỉ vật lý và đọc toàn bộ thông tin chẩn đoán. |
| IR Camera → Image transfer | Một phần | Capture và trạng thái captured on EXP / saved on OBC đã nối. Chưa truyền tên file, kích thước hoặc tiến độ từng chunk trong uvc_stat. Tra file qua SCI1. |
| IR Camera → Temperature control / status | Một phần | **Set config**, **Start**, **Stop** cho PI theo điểm đã có. Chưa có dữ liệu đầy đủ về nhiệt độ phản hồi tại điểm, cực trị và tọa độ, hoặc điều khiển monitor độc lập. Trường nhiệt độ trung bình toàn ảnh MLX trong `tm_get` còn báo unavailable. |

Các thao tác đặt duty, duty max, PWM, thời gian sáng, bật/tắt và đọc trạng thái trong subtab **IR LEDs** đã có ánh xạ qua `thm_cfg`, `thm_ctl`, `thm_stat`. [Danh mục chức năng và giới hạn payload](../dal_obc_fsw/docs/dal-extensions.md)

## PDU

| Khối trong Overview | Mức hỗ trợ | Phần còn thiếu |
|---|---|---|
| Faults | Chưa nối | **Clear latched faults**. DALTUI đọc được trạng thái nguồn qua `pwr_stat`; nút xóa lỗi chưa có lệnh gửi tương ứng. |

**Reboot OBC**, **Reset EXP** và **Reset PDU** dùng [sys_rtc_cfg mở rộng](icd_v1p2_command_details.md#cmd-01-01). Reset ứng dụng PDU cần firmware xử lý khóa Modbus 0xA501.

## Nguồn đối chiếu

- [Các subtab, tên nút và trường chỉnh sửa](../daltui/src/controls.rs), [Dosing](../daltui/src/dose.rs), [Flow sensors](../daltui/src/flow.rs).
- [Điều kiện cho phép gửi và ánh xạ từng nút trong chế độ live](../daltui/src/live.rs), [đóng gói và lọc lệnh ICD](../daltui/src/proto.rs), [trang cấu hình cổng](../daltui/src/ui/cfg.rs).
- [Bộ xử lý lệnh trong FSW](../dal_obc_fsw/src/services/bee_dal_tmtc_service.c), [cấu trúc TC/TM và giới hạn dữ liệu trả về](../dal_obc_fsw/docs/icd-v1p2-payload-contracts.md).
