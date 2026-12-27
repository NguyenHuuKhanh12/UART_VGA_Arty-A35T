library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.terminal_pkg.all;

entity vga_timing is
    port(
        clk, rst : in std_logic;

        x, y : out pixel_t;

        active : out std_logic;
        hsync  : out std_logic;
        vsync  : out std_logic
    );
end entity;

architecture rtl of vga_timing is
    signal h : natural range 0 to 799 := 0;
    signal v : natural range 0 to 524 := 0;
begin
    x <= to_unsigned(h, 10);
    y <= to_unsigned(v, 10);

    active <= sl(h < 640 and v < 480);

    hsync <= not sl(h >= 656 and h < 752);
    vsync <= not sl(v >= 490 and v < 492);

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                h <= 0;
                v <= 0;
            elsif h = 799 then
                h <= 0;

                if v = 524 then
                    v <= 0;
                else
                    v <= v+1;
                end if;
            else
                h <= h+1;
            end if;
        end if;
    end process;
end architecture;