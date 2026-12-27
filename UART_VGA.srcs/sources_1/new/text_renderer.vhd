library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.terminal_pkg.all;

entity text_renderer is
    port(
        clk, rst : in std_logic;

        x, y : in pixel_t;
        active, hsync_in, vsync_in : in std_logic;

        screen_ready : in std_logic;
        origin_row : in row_t;

        cursor_col : in column_t;
        cursor_row : in row_t;
        cursor_on, test_mode : in std_logic;

        text_addr : out addr_t;
        text_data : in cell_t;

        red, green, blue : out color_t := (others => '0');
        hsync, vsync : out std_logic := '1';

        pixel_x, pixel_y : out pixel_t := (others => '0');
        pixel_active : out std_logic := '0'
    );
end entity;

architecture rtl of text_renderer is
    signal x1, y1, x2, y2 : pixel_t := (others => '0');

    signal de1, de2, cur1, cur2, test1, test2 :
        std_logic := '0';

    signal hs1, hs2, vs1, vs2 : std_logic := '1';

    signal bars1, bars2 : rgb_t := (others => '0');

    signal fg2 : color_t := x"7";
    signal bg2 : color_t := x"0";

    signal font_addr : unsigned(10 downto 0) :=
        (others => '0');

    signal glyph_row : byte_t;
begin
    process(all)
        variable physical : natural range 0 to 93;
    begin
        text_addr <= (others => '0');

        if active = '1' then
            physical := origin_row+to_integer(y(8 downto 4));

            if physical >= 30 then
                physical := physical-30;
            end if;

            text_addr <= to_unsigned(
                physical*80+to_integer(x(9 downto 3)),
                12
            );
        end if;
    end process;

    font_addr <=
        unsigned(text_data(6 downto 0)) & y1(3 downto 0)
        when screen_ready = '1'
        else (others => '0');

    u_font : entity work.font_rom
        port map(
            clk  => clk,
            addr => font_addr,
            data => glyph_row
        );

    process(clk)
        variable rgb : rgb_t;
        variable ink : boolean;
    begin
        if rising_edge(clk) then
            if rst = '1' then
                x1 <= (others => '0');
                y1 <= (others => '0');
                x2 <= (others => '0');
                y2 <= (others => '0');

                de1 <= '0';
                de2 <= '0';

                hs1 <= '1';
                hs2 <= '1';
                vs1 <= '1';
                vs2 <= '1';

                cur1 <= '0';
                cur2 <= '0';
                test1 <= '0';
                test2 <= '0';

                bars1 <= (others => '0');
                bars2 <= (others => '0');

                fg2 <= x"7";
                bg2 <= x"0";

                red <= x"0";
                green <= x"0";
                blue <= x"0";

                hsync <= '1';
                vsync <= '1';

                pixel_x <= (others => '0');
                pixel_y <= (others => '0');
                pixel_active <= '0';
            else
                -- Stage 1: text RAM read and metadata.
                x1 <= x;
                y1 <= y;

                de1 <= active and screen_ready;
                hs1 <= hsync_in;
                vs1 <= vsync_in;
                test1 <= test_mode;

                cur1 <= sl(
                    cursor_on = '1' and
                    to_integer(x(9 downto 3)) = cursor_col and
                    to_integer(y(9 downto 4)) = cursor_row and
                    to_integer(y(3 downto 0)) >= 14
                );

                if x < 213 then
                    bars1 <= x"F00";
                elsif x < 426 then
                    bars1 <= x"0F0";
                else
                    bars1 <= x"00F";
                end if;

                -- Stage 2: font ROM read and cell colors.
                x2 <= x1;
                y2 <= y1;

                de2 <= de1;
                hs2 <= hs1;
                vs2 <= vs1;

                cur2 <= cur1;
                test2 <= test1;
                bars2 <= bars1;

                fg2 <= text_data(11 downto 8);
                bg2 <= text_data(15 downto 12);

                -- Stage 3: registered RGB and sync.
                hsync <= hs2;
                vsync <= vs2;

                pixel_x <= x2;
                pixel_y <= y2;
                pixel_active <= de2;

                rgb := x"000";

                if de2 = '1' then
                    if test2 = '1' then
                        rgb := bars2;
                    else
                        ink :=
                            glyph_row(
                                7-to_integer(x2(2 downto 0))
                            ) = '1' or cur2 = '1';

                        if ink then
                            rgb := palette(fg2);
                        else
                            rgb := palette(bg2);
                        end if;
                    end if;
                end if;

                red <= rgb(11 downto 8);
                green <= rgb(7 downto 4);
                blue <= rgb(3 downto 0);
            end if;
        end if;
    end process;
end architecture;