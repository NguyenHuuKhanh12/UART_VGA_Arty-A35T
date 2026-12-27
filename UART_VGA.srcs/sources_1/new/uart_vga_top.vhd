library ieee;
use ieee.std_logic_1164.all;
use work.terminal_pkg.all;

entity uart_vga_top is
    generic(
        SIMULATION : boolean := false
    );
    port(
        clk100, uart_rx : in std_logic;

        btn, sw : in std_logic_vector(1 downto 0);

        uart_tx : out std_logic;

        vga_r, vga_g, vga_b : out color_t;
        vga_hs, vga_vs : out std_logic;

        led : out std_logic_vector(3 downto 0)
    );
end entity;

architecture rtl of uart_vga_top is
    signal clk_pixel, locked, rst, clear_pressed : std_logic;

    signal reset_pipe : std_logic_vector(2 downto 0) := "111";

    signal sw_meta, sw_sync :
        std_logic_vector(1 downto 0) := "00";

    attribute ASYNC_REG : string;
    attribute ASYNC_REG of reset_pipe, sw_meta, sw_sync :
        signal is "TRUE";
begin
    u_clock : entity work.clock_25m2
        generic map(
            SIMULATION => SIMULATION
        )
        port map(
            clk100 => clk100,
            reset => btn(1),
            clk_pixel => clk_pixel,
            locked => locked
        );

    -- Asynchronous assertion, synchronous release.
    process(clk_pixel, locked)
    begin
        if locked = '0' then
            reset_pipe <= "111";
        elsif rising_edge(clk_pixel) then
            reset_pipe <= reset_pipe(1 downto 0) & '0';
        end if;
    end process;

    rst <= reset_pipe(2);

    process(clk_pixel)
    begin
        if rising_edge(clk_pixel) then
            if rst = '1' then
                sw_meta <= "00";
                sw_sync <= "00";
            else
                sw_meta <= sw;
                sw_sync <= sw_meta;
            end if;
        end if;
    end process;

    u_clear : entity work.debounce_button
        port map(
            clk => clk_pixel,
            rst => rst,
            button_async => btn(0),
            pressed => clear_pressed
        );

    u_core : entity work.terminal_core
        port map(
            clk => clk_pixel,
            rst => rst,
            clear_req => clear_pressed,

            uart_rx => uart_rx,
            test_mode => sw_sync(0),
            cursor_hide => sw_sync(1),

            vga_r => vga_r,
            vga_g => vga_g,
            vga_b => vga_b,

            vga_hs => vga_hs,
            vga_vs => vga_vs,

            rx_toggle => led(0),
            ready => led(1),
            error_sticky => led(2),

            received_bytes => open,

            pixel_x => open,
            pixel_y => open,
            pixel_active => open,

            debug_wr_en => open,
            debug_wr_addr => open,
            debug_wr_data => open,

            debug_col => open,
            debug_row => open,
            debug_origin => open,
            debug_cursor_on => open
        );

    led(3) <= locked;

    -- UART transmitter is unused and stays idle.
    uart_tx <= '1';
end architecture;