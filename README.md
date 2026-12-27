# THIẾT KẾ HỆ THỐNG HIỂN THỊ DỮ LIỆU UART LÊN MÀN HÌNH VGA TRÊN KIT FPGA ARTY A7-35T

## 1. Giới thiệu đề tài

Đề tài thực hiện thiết kế hệ thống tiếp nhận dữ liệu từ máy tính thông qua giao tiếp UART, xử lý dữ liệu trên FPGA và hiển thị các ký tự lên màn hình VGA.

Hệ thống được thiết kế bằng ngôn ngữ VHDL trên phần mềm Vivado 2025.1, sử dụng kit FPGA Arty A7-35T kết hợp với module Pmod VGA.

## 2. Chức năng của hệ thống

- Tiếp nhận và xử lý dữ liệu từ máy tính thông qua giao tiếp UART.
- Giải mã và hiển thị các ký tự ASCII.
- Lưu trữ dữ liệu hiển thị trong bộ nhớ Text RAM.
- Tạo tín hiệu đồng bộ và tín hiệu màu RGB cho màn hình VGA.
- Hiển thị văn bản với độ phân giải 640 × 480 pixel.
- Hỗ trợ hiển thị 80 cột và 30 hàng ký tự.
- Điều khiển vị trí con trỏ, màu sắc, xuống dòng, xóa ký tự và cuộn màn hình.
- Hỗ trợ một số lệnh điều khiển ANSI.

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

## 4. Mã nguồn và tài liệu

- [Project Vivado](./UART_VGA.xpr)
- [Mã nguồn VHDL](./UART_VGA.srcs/sources_1/new)
- [File ràng buộc chân FPGA (XDC)](./UART_VGA.srcs/constrs_1/new)
- [Testbench mô phỏng](./UART_VGA.srcs/sim_1/new)
- [Báo cáo đề tài (PDF)](./Bao_cao_UART_VGA_Arty_A7.pdf)

## 5. Hướng dẫn sử dụng

### Mở project và mô phỏng

1. Tải repository về máy tính.
2. Mở file `UART_VGA.xpr` bằng Vivado 2025.1.
3. Kiểm tra module thiết kế cấp cao nhất là `uart_vga_top`.
4. Chọn `tb_uart` làm Simulation Top.
5. Thực hiện Run Behavioral Simulation để kiểm tra hoạt động của hệ thống.

### Tổng hợp và triển khai trên FPGA

1. Thực hiện Run Synthesis.
2. Thực hiện Run Implementation.
3. Thực hiện Generate Bitstream.
4. Kết nối kit Arty A7-35T với máy tính.
5. Sử dụng Hardware Manager để nạp chương trình xuống FPGA.
6. Kết nối module Pmod VGA vào hai cổng JB và JC trên kit.
7. Kết nối màn hình VGA và sử dụng phần mềm Serial Terminal để truyền dữ liệu từ máy tính.

### Cấu hình giao tiếp UART

| Thông số | Giá trị |
|---|---|
| Baud rate | 115200 bps |
| Data bits | 8 |
| Parity | None |
| Stop bits | 1 |
| Flow control | None |

## 6. Báo cáo đề tài

Nội dung chi tiết về cơ sở lý thuyết, kiến trúc hệ thống, nguyên lý hoạt động, thiết kế các module, kết quả mô phỏng và thực nghiệm được trình bày trong báo cáo đề tài.

**[Xem báo cáo đầy đủ tại đây (PDF)](./Bao_cao_UART_VGA_Arty_A7.pdf)**

## 7. Tài nguyên và tài liệu tham khảo

- [AMD Vivado Design Suite](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vivado.html)
- [Digilent Arty A7 Reference Manual](https://digilent.com/reference/programmable-logic/arty-a7/reference-manual)
- [Digilent Pmod VGA Reference Manual](https://digilent.com/reference/pmod/pmodvga/reference-manual)
- [Digilent XDC Constraints](https://github.com/Digilent/digilent-xdc)

Dữ liệu font ký tự ASCII 8 × 16 được xây dựng dựa trên DejaVu Sans Mono.

Giấy phép sử dụng font: [DejaVu Font License](./licenses/DEJAVU_FONT_LICENSE.txt).

## 8. Thông tin sinh viên

- **Sinh viên thực hiện:** Nguyễn Hữu Khánh
- **Mã sinh viên:** DT070126
- **Giảng viên hướng dẫn:** ThS. Nguyễn Thanh Ngọc
- **Đơn vị:** Học viện Kỹ thuật Mật mã
