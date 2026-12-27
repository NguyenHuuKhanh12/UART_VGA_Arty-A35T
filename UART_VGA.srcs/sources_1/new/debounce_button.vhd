library ieee;
use ieee.std_logic_1164.all;

entity debounce_button is
    generic(
        STABLE_CYCLES : positive := 252000
    );
    port(
        clk, rst, button_async : in std_logic;
        pressed : out std_logic := '0'
    );
end entity;

architecture rtl of debounce_button is
    signal button_meta, button_sync, stable :
        std_logic := '0';

    signal count :
        natural range 0 to STABLE_CYCLES-1 := 0;

    attribute ASYNC_REG : string;
    attribute ASYNC_REG of button_meta, button_sync :
        signal is "TRUE";
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                button_meta <= '0';
                button_sync <= '0';
            else
                button_meta <= button_async;
                button_sync <= button_meta;
            end if;
        end if;
    end process;

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                stable <= '0';
                count <= 0;
                pressed <= '0';
            else
                pressed <= '0';

                if button_sync = stable then
                    count <= 0;
                elsif count = STABLE_CYCLES-1 then
                    count <= 0;
                    stable <= button_sync;

                    if button_sync = '1' then
                        pressed <= '1';
                    end if;
                else
                    count <= count+1;
                end if;
            end if;
        end if;
    end process;
end architecture;