library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.terminal_pkg.all;
use work.font_pkg.all;

entity font_rom is
    port(
        clk  : in std_logic;
        addr : in unsigned(10 downto 0);
        data : out byte_t
    );
end entity;

architecture rtl of font_rom is
    signal rom : font_array_t(0 to 2047) := FONT_DATA;

    attribute rom_style : string;
    attribute rom_style of rom : signal is "block";
begin
    process(clk)
    begin
        if rising_edge(clk) then
            data <= rom(to_integer(addr));
        end if;
    end process;
end architecture;