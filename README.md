# THIẾT KẾ HỆ THỐNG HIỂN THỊ DỮ LIỆU UART LÊN MÀN HÌNH VGA TRÊN KIT FPGA ARTY A7-35T

## 1. Giới thiệu đề tài

Đề tài thực hiện thiết kế hệ thống tiếp nhận dữ liệu từ máy tính thông qua giao tiếp UART, xử lý dữ liệu trên FPGA và hiển thị các ký tự lên màn hình VGA.

Hệ thống được thiết kế bằng ngôn ngữ VHDL trên phần mềm Vivado 2025.1, sử dụng kit FPGA Arty A7-35T kết hợp với module Pmod VGA.

Thiết kế được chia thành các khối chức năng riêng biệt, bao gồm khối tiếp nhận dữ liệu UART, bộ đệm FIFO, khối điều khiển hiển thị, bộ nhớ ký tự, bộ nhớ font và khối tạo tín hiệu VGA.

## 2. Chức năng của hệ thống

- Tiếp nhận và xử lý dữ liệu từ máy tính thông qua giao tiếp UART.
- Giải mã và hiển thị các ký tự ASCII.
- Lưu đệm dữ liệu UART bằng bộ đệm FIFO.
- Lưu trữ dữ liệu hiển thị trong bộ nhớ Text RAM.
- Tạo tín hiệu đồng bộ và tín hiệu màu RGB cho màn hình VGA.
- Hiển thị văn bản với độ phân giải 640 × 480 pixel.
- Hỗ trợ hiển thị 80 cột và 30 hàng ký tự.
- Hỗ trợ 16 màu hiển thị.
- Điều khiển vị trí con trỏ, xuống dòng, xóa ký tự và cuộn màn hình.
- Hỗ trợ một số lệnh điều khiển ANSI.
- Mô phỏng và kiểm tra hoạt động của hệ thống bằng testbench.

## 3. Phần cứng và công cụ sử dụng

| Thành phần | Thông tin |
|---|---|
| Kit FPGA | Digilent Arty A7-35T |
| Chip FPGA | XC7A35TICSG324-1L |
| Module hiển thị | Pmod VGA |
| Phần mềm thiết kế | Vivado 2025.1 |
| Ngôn ngữ thiết kế | VHDL |
| Công cụ mô phỏng | Vivado XSim |
| Clock hệ thống | 100 MHz |
| Pixel clock | 25,2 MHz |
| Độ phân giải VGA | 640 × 480 pixel |
| Tần số làm tươi | 60 Hz |
| Kích thước ký tự | 8 × 16 pixel |
| Không gian hiển thị | 80 × 30 ký tự |
| Tốc độ UART | 115200 bps |

## 4. Mã nguồn và tài liệu

- [File project Vivado](./UART_VGA.xpr)
- [Mã nguồn thiết kế VHDL](./UART_VGA.srcs/sources_1/new)
- [File ràng buộc phần cứng XDC](./UART_VGA.srcs/constrs_1/new)
- [Mã nguồn testbench](./UART_VGA.srcs/sim_1/new)
- [Báo cáo đề tài (PDF)](./Bao_cao_UART_VGA_Arty_A7.pdf)

## 5. Các module thiết kế

Hệ thống được tổ chức theo phương pháp thiết kế phân cấp, trong đó mỗi module VHDL đảm nhiệm một chức năng riêng. Các module được kết nối với nhau để thực hiện quá trình tiếp nhận, xử lý, lưu trữ và hiển thị dữ liệu.

### 5.1. Các module VHDL

| Module | Chức năng |
|---|---|
| `uart_vga_top.vhd` | Module kết nối các khối chức năng với các tín hiệu vào/ra của kit FPGA. |
| `terminal_core.vhd` | Tích hợp các khối tiếp nhận, xử lý, lưu trữ và hiển thị dữ liệu trong hệ thống. |
| `uart_rx.vhd` | Tiếp nhận và giải mã dữ liệu nối tiếp UART thành dữ liệu song song 8 bit. |
| `byte_fifo.vhd` | Lưu đệm dữ liệu nhận được từ UART trước khi chuyển đến khối xử lý ký tự. |
| `terminal_ctrl.vhd` | Xử lý ký tự ASCII, điều khiển vị trí con trỏ, màu sắc, xuống dòng, xóa ký tự và cuộn màn hình. |
| `text_ram.vhd` | Lưu trữ các ký tự và thuộc tính màu sắc tại từng vị trí hiển thị. |
| `font_pkg.vhd` | Khai báo dữ liệu font ký tự ASCII kích thước 8 × 16 pixel. |
| `font_rom.vhd` | Truy xuất dữ liệu điểm ảnh tương ứng với mã ký tự và hàng điểm ảnh cần hiển thị. |
| `text_renderer.vhd` | Kết hợp dữ liệu ký tự, dữ liệu font và tọa độ điểm ảnh để tạo tín hiệu màu RGB. |
| `vga_timing.vhd` | Tạo tín hiệu đồng bộ ngang, đồng bộ dọc và xác định tọa độ điểm ảnh VGA. |
| `clock_25m2.vhd` | Tạo pixel clock 25,2 MHz từ nguồn clock hệ thống 100 MHz. |
| `debounce_button.vhd` | Xử lý chống dội tín hiệu nút nhấn trên kit FPGA. |
| `terminal_pkg.vhd` | Khai báo các hằng số, kiểu dữ liệu và hàm dùng chung cho các module trong hệ thống. |

### 5.2. Module mô phỏng

| File | Chức năng |
|---|---|
| `tb_uart.vhd` | Tạo dữ liệu kiểm thử UART và kiểm tra hoạt động của hệ thống thông qua mô phỏng. |

### 5.3. File ràng buộc phần cứng

| File | Chức năng |
|---|---|
| `Arty_A7_35T_Pmod_VGA_JB_JC.xdc` | Khai báo vị trí chân FPGA, tiêu chuẩn điện áp I/O và các ràng buộc clock phục vụ quá trình tổng hợp và triển khai thiết kế. |

## 6. Nguyên lý hoạt động

Dữ liệu từ máy tính được truyền đến FPGA thông qua giao tiếp UART. Khối UART RX tiếp nhận và giải mã dữ liệu, sau đó chuyển dữ liệu vào bộ đệm FIFO.

Khối Terminal Controller đọc dữ liệu từ FIFO, xử lý các ký tự và lệnh điều khiển, đồng thời cập nhật nội dung hiển thị trong Text RAM.

Khối VGA Timing tạo tín hiệu đồng bộ và xác định tọa độ điểm ảnh trên màn hình. Dựa trên tọa độ này, khối Text Renderer truy xuất dữ liệu ký tự từ Text RAM và dữ liệu điểm ảnh từ Font ROM để xác định màu sắc cần hiển thị.

Các tín hiệu RGB, HSYNC và VSYNC được đưa đến module Pmod VGA để hiển thị nội dung trên màn hình.

## 7. Hướng dẫn sử dụng

### 7.1. Mở project

1. Tải hoặc clone repository về máy tính.
2. Mở file `UART_VGA.xpr` bằng Vivado 2025.1.
3. Kiểm tra module thiết kế cấp cao nhất là `uart_vga_top`.

### 7.2. Mô phỏng hệ thống

1. Chọn `tb_uart` làm Simulation Top.
2. Chọn Run Simulation → Run Behavioral Simulation.
3. Quan sát các tín hiệu và kết quả mô phỏng để kiểm tra hoạt động của hệ thống.

### 7.3. Tổng hợp và triển khai trên FPGA

1. Thực hiện Run Synthesis.
2. Thực hiện Run Implementation.
3. Thực hiện Generate Bitstream.
4. Kết nối kit FPGA Arty A7-35T với máy tính.
5. Mở Hardware Manager.
6. Chọn Program Device để nạp chương trình xuống FPGA.

### 7.4. Kết nối phần cứng

1. Kết nối module Pmod VGA vào hai cổng JB và JC trên kit Arty A7-35T.
2. Kết nối màn hình VGA với module Pmod VGA.
3. Kết nối kit FPGA với máy tính thông qua cổng USB.
4. Mở phần mềm Serial Terminal và lựa chọn cổng COM tương ứng.
5. Cấu hình giao tiếp UART và truyền dữ liệu để hiển thị trên màn hình.

### 7.5. Cấu hình giao tiếp UART

| Thông số | Giá trị |
|---|---|
| Baud rate | 115200 bps |
| Data bits | 8 |
| Parity | None |
| Stop bits | 1 |
| Flow control | None |

## 8. Giới hạn của hệ thống

- Hệ thống tập trung vào chức năng tiếp nhận dữ liệu UART và hiển thị trên màn hình VGA, chưa triển khai chức năng phát dữ liệu UART.
- Hỗ trợ hiển thị ký tự ASCII, chưa hỗ trợ Unicode và tiếng Việt có dấu.
- Chỉ hỗ trợ một số lệnh điều khiển ANSI.
- Độ phân giải và kích thước ký tự được thiết lập theo cấu hình thiết kế hiện tại.

## 9. Báo cáo đề tài

Nội dung chi tiết về cơ sở lý thuyết, kiến trúc hệ thống, nguyên lý hoạt động, thiết kế các module, kết quả mô phỏng, triển khai và thực nghiệm được trình bày trong báo cáo đề tài.

**[Xem báo cáo đầy đủ tại đây (PDF)](./Bao_cao_UART_VGA_Arty_A7.pdf)**

## 10. Tài nguyên và tài liệu tham khảo

- [AMD Vivado Design Suite](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vivado.html)
- [Digilent Arty A7 Reference Manual](https://digilent.com/reference/programmable-logic/arty-a7/reference-manual)
- [Digilent Pmod VGA Reference Manual](https://digilent.com/reference/pmod/pmodvga/reference-manual)
- [Digilent XDC Constraints](https://github.com/Digilent/digilent-xdc)
- [DejaVu Fonts](https://github.com/dejavu-fonts/dejavu-fonts)

Dữ liệu font ký tự ASCII 8 × 16 được xây dựng dựa trên DejaVu Sans Mono.

Giấy phép sử dụng font: [DejaVu Font License](./licenses/DEJAVU_FONT_LICENSE.txt).

## 11. Thông tin sinh viên

- **Sinh viên thực hiện:** Nguyễn Hữu Khánh
- **Mã sinh viên:** DT070126
- **Giảng viên hướng dẫn:** ThS. Nguyễn Thanh Ngọc
- **Đơn vị:** Học viện Kỹ thuật Mật mã
