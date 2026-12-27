# Thiết kế hệ thống hiển thị dữ liệu UART lên màn hình VGA trên kit FPGA Arty A7-35T

## Giới thiệu

Đề tài thực hiện thiết kế hệ thống tiếp nhận dữ liệu từ máy tính thông qua giao tiếp UART, xử lý dữ liệu trên FPGA và hiển thị nội dung lên màn hình VGA.

Hệ thống được thiết kế bằng ngôn ngữ VHDL trên phần mềm Vivado 2025.1, sử dụng kit FPGA Arty A7-35T kết hợp với module Pmod VGA.

## Chức năng chính

- Tiếp nhận và xử lý dữ liệu UART.
- Giải mã và hiển thị ký tự ASCII.
- Lưu trữ nội dung hiển thị trong bộ nhớ Text RAM.
- Tạo tín hiệu đồng bộ và tín hiệu màu VGA.
- Điều khiển con trỏ, màu sắc và nội dung hiển thị.
- Mô phỏng và kiểm tra hoạt động của hệ thống bằng testbench.

## Phần cứng và công cụ sử dụng

- Kit FPGA Digilent Arty A7-35T.
- Module Pmod VGA.
- Màn hình VGA.
- Phần mềm Vivado 2025.1.
- Ngôn ngữ thiết kế VHDL.
- Công cụ mô phỏng Vivado XSim.

## Nội dung repository

- `UART_VGA.xpr`: File project Vivado.
- `UART_VGA.srcs/`: Mã nguồn VHDL, file XDC và testbench.
- Báo cáo PDF: Trình bày cơ sở lý thuyết, thiết kế hệ thống, quá trình mô phỏng và thực nghiệm.

## Hướng dẫn sử dụng

1. Tải hoặc clone repository về máy tính.
2. Mở file `UART_VGA.xpr` bằng Vivado 2025.1.
3. Chạy Behavioral Simulation để kiểm tra hoạt động của hệ thống.
4. Thực hiện Synthesis, Implementation và Generate Bitstream.
5. Nạp chương trình xuống kit FPGA Arty A7-35T.
6. Kết nối Pmod VGA và sử dụng Serial Terminal để truyền dữ liệu từ máy tính.

## Báo cáo đề tài

Thông tin chi tiết về kiến trúc hệ thống, nguyên lý hoạt động, thiết kế các module và kết quả thực hiện được trình bày trong file báo cáo PDF đính kèm trong repository.

## Thông tin sinh viên

- Sinh viên thực hiện: Nguyễn Hữu Khánh
- Mã sinh viên: DT070126
- Giảng viên hướng dẫn: ThS. Nguyễn Thanh Ngọc
- Học viện Kỹ thuật Mật mã

