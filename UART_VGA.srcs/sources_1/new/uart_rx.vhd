library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.terminal_pkg.all;

entity uart_rx is
    generic(
        CLKS_PER_BIT : positive := 219
    );
    port(
        clk, rst, rx_async : in std_logic;
        data : out byte_t := (others => '0');
        valid, framing_error : out std_logic := '0'
    );
end entity;

architecture rtl of uart_rx is
    type state_t is (
        IDLE,
        START_BIT,
        DATA_BITS,
        STOP_BIT,
        WAIT_HIGH
    );

    signal state : state_t := IDLE;
    signal ticks : natural range 0 to CLKS_PER_BIT-1 := 0;
    signal bit_index : natural range 0 to 7 := 0;
    signal shift : byte_t := (others => '0');

    signal rx_meta, rx_sync : std_logic := '1';

    attribute ASYNC_REG : string;
    attribute ASYNC_REG of rx_meta, rx_sync : signal is "TRUE";
begin
    assert CLKS_PER_BIT >= 4
        report "CLKS_PER_BIT must be at least 4"
        severity failure;

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                rx_meta <= '1';
                rx_sync <= '1';
            else
                rx_meta <= rx_async;
                rx_sync <= rx_meta;
            end if;
        end if;
    end process;

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state <= IDLE;
                ticks <= 0;
                bit_index <= 0;
                shift <= (others => '0');
                data <= (others => '0');
                valid <= '0';
                framing_error <= '0';
            else
                valid <= '0';
                framing_error <= '0';

                case state is
                    when IDLE =>
                        ticks <= 0;

                        if rx_sync = '0' then
                            state <= START_BIT;
                        end if;

                    when START_BIT =>
                        if ticks = (CLKS_PER_BIT-1)/2 then
                            ticks <= 0;

                            if rx_sync = '0' then
                                bit_index <= 0;
                                state <= DATA_BITS;
                            else
                                state <= IDLE;
                            end if;
                        else
                            ticks <= ticks+1;
                        end if;

                    when DATA_BITS =>
                        if ticks = CLKS_PER_BIT-1 then
                            ticks <= 0;
                            shift(bit_index) <= rx_sync;

                            if bit_index = 7 then
                                state <= STOP_BIT;
                            else
                                bit_index <= bit_index+1;
                            end if;
                        else
                            ticks <= ticks+1;
                        end if;

                    when STOP_BIT =>
                        if ticks = CLKS_PER_BIT-1 then
                            ticks <= 0;

                            if rx_sync = '1' then
                                data <= shift;
                                valid <= '1';
                                state <= IDLE;
                            else
                                framing_error <= '1';
                                state <= WAIT_HIGH;
                            end if;
                        else
                            ticks <= ticks+1;
                        end if;

                    when WAIT_HIGH =>
                        if rx_sync = '1' then
                            state <= IDLE;
                        end if;
                end case;
            end if;
        end if;
    end process;
end architecture;