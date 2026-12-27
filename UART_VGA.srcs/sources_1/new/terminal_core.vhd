library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.terminal_pkg.all;

entity terminal_core is
    generic(
        CLKS_PER_BIT : positive := 219;
        BLINK_HALF_CYCLES : positive := 12600000
    );
    port(
        clk, rst, clear_req : in std_logic;
        uart_rx, test_mode, cursor_hide : in std_logic;

        vga_r, vga_g, vga_b : out color_t;
        vga_hs, vga_vs : out std_logic;

        rx_toggle : out std_logic;
        ready : out std_logic;
        error_sticky : out std_logic;

        received_bytes : out unsigned(31 downto 0);

        pixel_x, pixel_y : out pixel_t;
        pixel_active : out std_logic;

        debug_wr_en : out std_logic;
        debug_wr_addr : out addr_t;
        debug_wr_data : out cell_t;

        debug_col : out column_t;
        debug_row, debug_origin : out row_t;
        debug_cursor_on : out std_logic
    );
end entity;

architecture rtl of terminal_core is
    signal rx_data, fifo_data : byte_t;

    signal rx_valid, rx_error : std_logic;

    signal fifo_valid, fifo_ready, fifo_in_ready, fifo_overflow :
        std_logic;

    signal wr_en, ctrl_busy, cursor_enabled, screen_ready_i :
        std_logic;

    signal wr_addr, rd_addr : addr_t;
    signal wr_data, rd_data : cell_t;

    signal cursor_col : column_t;
    signal cursor_row, origin_row : row_t;

    signal foreground, background : color_t;

    signal x, y : pixel_t;
    signal active, hs, vs : std_logic;

    signal blink_count :
        natural range 0 to BLINK_HALF_CYCLES-1 := 0;

    signal blink_on, cursor_on : std_logic := '1';
    signal rx_toggle_i, error_i : std_logic := '0';

    signal received_i : unsigned(31 downto 0) :=
        (others => '0');
begin
    u_rx : entity work.uart_rx
        generic map(
            CLKS_PER_BIT => CLKS_PER_BIT
        )
        port map(
            clk => clk,
            rst => rst,
            rx_async => uart_rx,
            data => rx_data,
            valid => rx_valid,
            framing_error => rx_error
        );

    u_fifo : entity work.byte_fifo
        generic map(
            ADDR_BITS => 6
        )
        port map(
            clk => clk,
            rst => rst,

            in_data => rx_data,
            in_valid => rx_valid,
            in_ready => fifo_in_ready,

            out_data => fifo_data,
            out_valid => fifo_valid,
            out_ready => fifo_ready,

            overflow => fifo_overflow
        );

    u_ctrl : entity work.terminal_ctrl
        port map(
            clk => clk,
            rst => rst,
            clear_req => clear_req,

            in_data => fifo_data,
            in_valid => fifo_valid,
            in_ready => fifo_ready,

            wr_en => wr_en,
            wr_addr => wr_addr,
            wr_data => wr_data,

            cursor_col => cursor_col,
            cursor_row => cursor_row,
            origin_row => origin_row,

            foreground => foreground,
            background => background,

            cursor_enabled => cursor_enabled,
            screen_ready => screen_ready_i,
            busy => ctrl_busy
        );

    u_text : entity work.text_ram
        port map(
            clk => clk,

            wr_en => wr_en,
            wr_addr => wr_addr,
            wr_data => wr_data,

            rd_addr => rd_addr,
            rd_data => rd_data
        );

    u_timing : entity work.vga_timing
        port map(
            clk => clk,
            rst => rst,
            x => x,
            y => y,
            active => active,
            hsync => hs,
            vsync => vs
        );

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                blink_count <= 0;
                blink_on <= '1';
            elsif blink_count = BLINK_HALF_CYCLES-1 then
                blink_count <= 0;
                blink_on <= not blink_on;
            else
                blink_count <= blink_count+1;
            end if;
        end if;
    end process;

    cursor_on <= cursor_enabled and not cursor_hide and blink_on;

    u_render : entity work.text_renderer
        port map(
            clk => clk,
            rst => rst,

            x => x,
            y => y,

            active => active,
            hsync_in => hs,
            vsync_in => vs,

            screen_ready => screen_ready_i,
            origin_row => origin_row,

            cursor_col => cursor_col,
            cursor_row => cursor_row,
            cursor_on => cursor_on,
            test_mode => test_mode,

            text_addr => rd_addr,
            text_data => rd_data,

            red => vga_r,
            green => vga_g,
            blue => vga_b,

            hsync => vga_hs,
            vsync => vga_vs,

            pixel_x => pixel_x,
            pixel_y => pixel_y,
            pixel_active => pixel_active
        );

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                rx_toggle_i <= '0';
                error_i <= '0';
                received_i <= (others => '0');
            else
                if clear_req = '1' then
                    error_i <= '0';
                end if;

                if rx_valid = '1' then
                    rx_toggle_i <= not rx_toggle_i;
                    received_i <= received_i+1;
                end if;

                if rx_error = '1' or fifo_overflow = '1' then
                    error_i <= '1';
                end if;
            end if;
        end if;
    end process;

    ready <= screen_ready_i;
    rx_toggle <= rx_toggle_i;
    error_sticky <= error_i;
    received_bytes <= received_i;

    debug_wr_en <= wr_en;
    debug_wr_addr <= wr_addr;
    debug_wr_data <= wr_data;

    debug_col <= cursor_col;
    debug_row <= cursor_row;
    debug_origin <= origin_row;
    debug_cursor_on <= cursor_on;
end architecture;