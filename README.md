# THIẾT KẾ HỆ THỐNG HIỂN THỊ DỮ LIỆU UART LÊN MÀN HÌNH VGA TRÊN KIT FPGA ARTY A7-35T

## 1. Giới thiệu đề tài

Đề tài thực hiện thiết kế hệ thống tiếp nhận dữ liệu từ máy tính thông qua giao tiếp UART, xử lý dữ liệu trên FPGA và hiển thị các ký tự lên màn hình VGA.

Hệ thống được thiết kế bằng ngôn ngữ VHDL trên phần mềm Vivado 2025.1, sử dụng kit FPGA Digilent Arty A7-35T kết hợp với module Pmod VGA.

Toàn bộ quá trình tiếp nhận, xử lý, lưu trữ và hiển thị dữ liệu được thực hiện bằng các khối logic phần cứng trên FPGA mà không sử dụng bộ xử lý mềm.

## 2. Kiến trúc tổng thể của hệ thống

<p align="center">
  <img src="./docs/system_architecture.webp" width="750" alt="UART VGA System Architecture">
</p>

<p align="center">
  <i>Sơ đồ kiến trúc tổng quan hệ thống UART – VGA</i>
</p>

Hệ thống được chia thành ba nhóm chức năng chính:

- **Board Interface:** Quản lý giao tiếp phần cứng, xung nhịp, nút nhấn và các tín hiệu vào/ra trên kit FPGA.
- **UART Terminal:** Tiếp nhận dữ liệu UART, lưu đệm, xử lý ký tự và cập nhật bộ nhớ hiển thị.
- **VGA Rendering:** Truy xuất dữ liệu ký tự, dữ liệu font và tạo tín hiệu hiển thị VGA.

## 3. Chức năng của hệ thống

- Tiếp nhận dữ liệu từ máy tính thông qua giao tiếp USB-UART.
- Giải mã và hiển thị ký tự ASCII.
- Lưu đệm dữ liệu UART bằng FIFO.
- Lưu trữ ký tự và thuộc tính màu sắc trong Text RAM.
- Hiển thị văn bản với độ phân giải 640 × 480 pixel.
- Hỗ trợ không gian hiển thị 80 cột × 30 hàng ký tự.
- Hỗ trợ 16 màu chữ và 16 màu nền.
- Điều khiển vị trí và trạng thái con trỏ.
- Hỗ trợ xuống dòng, xóa ký tự và tự động cuộn màn hình.
- Hỗ trợ một số chuỗi điều khiển ANSI.
- Hỗ trợ chế độ kiểm tra hiển thị bằng sọc màu.
- Mô phỏng và kiểm tra hoạt động bằng testbench.

## 4. Thông số kỹ thuật

| Thông số | Giá trị |
|---|---|
| Kit FPGA | Digilent Arty A7-35T |
| Chip FPGA | XC7A35TICSG324-1L |
| Module hiển thị | Pmod VGA |
| Phần mềm thiết kế | Vivado 2025.1 |
| Ngôn ngữ thiết kế | VHDL-2008 |
| Công cụ mô phỏng | Vivado XSim |
| Clock hệ thống | 100 MHz |
| Pixel clock | 25,2 MHz |
| Tốc độ UART | 115200 baud |
| Định dạng UART | 8N1 |
| Độ phân giải VGA | 640 × 480 pixel |
| Tần số làm tươi | 60 Hz |
| Kích thước ký tự | 8 × 16 pixel |
| Không gian hiển thị | 80 × 30 ký tự |
| Số ô ký tự | 2400 |
| Bảng màu hiển thị | 16 màu |
| Tín hiệu màu VGA | RGB 12 bit |

## 5. Mã nguồn và tài liệu

- [Project Vivado](./UART_VGA.xpr)
- [Mã nguồn VHDL](./UART_VGA.srcs/sources_1/new)
- [File ràng buộc phần cứng XDC](./UART_VGA.srcs/constrs_1/new)
- [Testbench mô phỏng](./UART_VGA.srcs/sim_1/new)
- [Báo cáo đề tài (PDF)](./Bao_cao_UART_VGA_Arty_A7.pdf)

## 6. Các module thiết kế

Hệ thống được tổ chức theo phương pháp thiết kế phân cấp (Hierarchical Design). Mỗi module đảm nhiệm một chức năng cụ thể và được kết nối với các module khác để tạo thành hệ thống hoàn chỉnh.

### 6.1. Các khối thiết kế VHDL

| Module | Chức năng |
|---|---|
| `uart_vga_top.vhd` | Module cấp cao nhất, kết nối các khối chức năng với phần cứng FPGA. |
| `terminal_core.vhd` | Tích hợp các khối tiếp nhận, xử lý, lưu trữ và hiển thị dữ liệu. |
| `uart_rx.vhd` | Tiếp nhận dữ liệu UART và chuyển đổi dữ liệu nối tiếp thành byte 8 bit. |
| `byte_fifo.vhd` | Lưu đệm dữ liệu UART trước khi chuyển đến khối điều khiển terminal. |
| `terminal_ctrl.vhd` | Xử lý ký tự ASCII, lệnh ANSI, màu sắc, vị trí con trỏ và cuộn màn hình. |
| `text_ram.vhd` | Lưu trữ mã ký tự và thuộc tính màu chữ, màu nền. |
| `font_pkg.vhd` | Khai báo dữ liệu bitmap của font ký tự ASCII 8 × 16 pixel. |
| `font_rom.vhd` | Truy xuất dữ liệu bitmap tương ứng với mã ký tự và hàng điểm ảnh. |
| `text_renderer.vhd` | Kết hợp dữ liệu ký tự, font và tọa độ điểm ảnh để tạo tín hiệu màu RGB. |
| `vga_timing.vhd` | Tạo tín hiệu HSYNC, VSYNC, tọa độ điểm ảnh và xác định vùng hiển thị. |
| `clock_25m2.vhd` | Sử dụng MMCM để tạo pixel clock 25,2 MHz từ clock hệ thống 100 MHz. |
| `debounce_button.vhd` | Chống dội nút nhấn xóa màn hình BTN0. |
| `terminal_pkg.vhd` | Khai báo các kiểu dữ liệu, hàm tạo ô ký tự và bảng màu dùng chung. |

### 6.2. Module mô phỏng

| File | Chức năng |
|---|---|
| `tb_uart.vhd` | Tạo dữ liệu kiểm thử UART, kiểm tra tín hiệu đồng bộ VGA, màu sắc, xử lý ký tự, cuộn màn hình và chụp khung hình mô phỏng. |

### 6.3. File ràng buộc phần cứng

| File | Chức năng |
|---|---|
| `Arty_A7_35T_Pmod_VGA_JB_JC.xdc` | Khai báo vị trí chân FPGA, tiêu chuẩn điện áp I/O và các ràng buộc định thời của thiết kế. |

## 7. Nguyên lý hoạt động

Quá trình xử lý dữ liệu của hệ thống được thực hiện theo các bước sau:

1. Máy tính truyền dữ liệu nối tiếp tới FPGA thông qua giao tiếp USB-UART.
2. Khối UART Receiver tiếp nhận và giải mã dữ liệu thành các byte 8 bit.
3. Bộ đệm Byte FIFO lưu tạm thời dữ liệu trước khi xử lý.
4. Khối Terminal Controller đọc dữ liệu từ FIFO, xử lý ký tự và các lệnh điều khiển.
5. Mã ký tự cùng thuộc tính màu sắc được ghi vào Text RAM.
6. Khối VGA Timing tạo tọa độ điểm ảnh và tín hiệu đồng bộ.
7. Khối Text Renderer đọc dữ liệu từ Text RAM và truy xuất bitmap ký tự thông qua Font ROM.
8. Tín hiệu RGB, HSYNC và VSYNC được đưa đến module Pmod VGA để hiển thị trên màn hình.

Quá trình tiếp nhận dữ liệu UART và quá trình quét hiển thị VGA được thực hiện song song trên FPGA.

## 8. Chức năng nút nhấn, công tắc và LED

| Thành phần | Chức năng |
|---|---|
| BTN0 | Xóa nội dung màn hình. |
| BTN1 | Reset hệ thống. |
| SW0 | Bật chế độ kiểm tra hiển thị sọc màu. |
| SW1 | Ẩn con trỏ trên màn hình. |
| LED0 | Đảo trạng thái khi tiếp nhận byte UART. |
| LED1 | Báo trạng thái hệ thống sẵn sàng. |
| LED2 | Báo trạng thái lỗi UART hoặc FIFO. |
| LED3 | Báo trạng thái LOCKED của MMCM. |

## 9. Hướng dẫn sử dụng

### 9.1. Tải project

Clone repository về máy tính:

```bash
git clone https://github.com/NguyenHuuKhanh12/UART_VGA_Arty-A35T.git
```

Mở file `UART_VGA.xpr` bằng Vivado 2025.1.

### 9.2. Mô phỏng hệ thống

1. Mở project bằng Vivado.
2. Chọn `tb_uart` làm Simulation Top.
3. Chọn Run Simulation → Run Behavioral Simulation.
4. Chọn Run All để thực hiện toàn bộ kịch bản kiểm thử.
5. Quan sát dạng sóng tín hiệu và các kết quả mô phỏng.

Testbench có khả năng xuất các khung hình mô phỏng dưới định dạng PPM để kiểm tra nội dung hiển thị VGA.

### 9.3. Tổng hợp và triển khai

1. Kiểm tra `uart_vga_top` là Top Module.
2. Thực hiện Run Synthesis.
3. Thực hiện Run Implementation.
4. Thực hiện Generate Bitstream.
5. Kết nối kit FPGA với máy tính.
6. Mở Hardware Manager và chọn Program Device để nạp bitstream xuống FPGA.

### 9.4. Kết nối phần cứng

1. Kết nối module Pmod VGA vào hai cổng JB và JC trên kit Arty A7-35T khi chưa cấp nguồn.
2. Kết nối màn hình VGA với module Pmod VGA.
3. Kết nối kit FPGA với máy tính thông qua cổng USB.
4. Mở phần mềm Serial Terminal, chẳng hạn như RealTerm.
5. Lựa chọn cổng COM tương ứng và cấu hình giao tiếp UART.
6. Truyền dữ liệu từ máy tính và quan sát kết quả trên màn hình VGA.

### 9.5. Cấu hình giao tiếp UART

| Thông số | Giá trị |
|---|---|
| Baud rate | 115200 |
| Data bits | 8 |
| Parity | None |
| Stop bits | 1 |
| Flow control | None |

## 10. Giới hạn của hệ thống

- Hệ thống chỉ thực hiện tiếp nhận dữ liệu UART, chưa triển khai chức năng phát UART.
- Chưa hỗ trợ Unicode và tiếng Việt có dấu.
- Chỉ hỗ trợ một phần tập lệnh điều khiển ANSI.
- Hệ thống được thiết kế để hiển thị văn bản, không phải bộ điều khiển đồ họa đa năng.

## 11. Báo cáo đề tài

Báo cáo trình bày chi tiết quá trình nghiên cứu, thiết kế và triển khai hệ thống, bao gồm:

- Chương 1: Cơ sở lý thuyết.
- Chương 2: Phân tích yêu cầu và thiết kế kiến trúc hệ thống.
- Chương 3: Thiết kế chi tiết các khối.
- Chương 4: Mô phỏng, triển khai và đánh giá.

**[Xem báo cáo đề tài đầy đủ (PDF)](./Bao_cao_UART_VGA_Arty_A7.pdf)**

## 12. Tài nguyên và tài liệu tham khảo

- [AMD Vivado Design Suite](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vivado.html)
- [Digilent Arty A7 Reference Manual](https://digilent.com/reference/programmable-logic/arty-a7/reference-manual)
- [Digilent Pmod VGA Reference Manual](https://digilent.com/reference/pmod/pmodvga/reference-manual)
- [Digilent XDC Constraints](https://github.com/Digilent/digilent-xdc)
- [DejaVu Fonts](https://github.com/dejavu-fonts/dejavu-fonts)

Dữ liệu font ký tự ASCII 8 × 16 được xây dựng dựa trên DejaVu Sans Mono.

Giấy phép font: [DejaVu Font License](./licenses/DEJAVU_FONT_LICENSE.txt).

Nguồn hình minh họa kiến trúc tổng quan: GitDiagram.

## 13. Kết quả thực nghiệm

Video dưới đây minh họa quá trình kiểm thử hệ thống UART – VGA
trên kit FPGA Arty A7-35T.

- Truyền dữ liệu UART từ máy tính.
- Hiển thị ký tự và màu sắc trên màn hình VGA.
- Kiểm tra các chức năng điều khiển hiển thị.
- Kiểm tra hoạt động của nút nhấn và công tắc.



https://github.com/user-attachments/assets/0efeb1e9-82bd-4b6b-b85e-6b7886ad4c6a


