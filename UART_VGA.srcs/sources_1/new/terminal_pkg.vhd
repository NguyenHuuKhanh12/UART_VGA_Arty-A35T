library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package terminal_pkg is
    subtype byte_t is std_logic_vector(7 downto 0);
    subtype cell_t is std_logic_vector(15 downto 0);
    subtype color_t is std_logic_vector(3 downto 0);
    subtype rgb_t is std_logic_vector(11 downto 0);
    subtype addr_t is unsigned(11 downto 0);
    subtype pixel_t is unsigned(9 downto 0);

    subtype column_t is natural range 0 to 127;
    subtype row_t is natural range 0 to 63;

    type font_array_t is array(natural range <>) of byte_t;

    function sl(value : boolean) return std_logic;

    function make_cell(
        fg, bg : natural;
        ch     : byte_t
    ) return cell_t;

    function palette(index : color_t) return rgb_t;
end package;

package body terminal_pkg is
    function sl(value : boolean) return std_logic is
    begin
        if value then
            return '1';
        else
            return '0';
        end if;
    end function;

    function make_cell(
        fg, bg : natural;
        ch     : byte_t
    ) return cell_t is
    begin
        return std_logic_vector(to_unsigned(bg, 4)) &
               std_logic_vector(to_unsigned(fg, 4)) &
               ch;
    end function;

    function palette(index : color_t) return rgb_t is
    begin
        case index is
            when x"0" => return x"000";
            when x"1" => return x"A00";
            when x"2" => return x"0A0";
            when x"3" => return x"AA0";
            when x"4" => return x"00A";
            when x"5" => return x"A0A";
            when x"6" => return x"0AA";
            when x"7" => return x"AAA";
            when x"8" => return x"555";
            when x"9" => return x"F55";
            when x"A" => return x"5F5";
            when x"B" => return x"FF5";
            when x"C" => return x"55F";
            when x"D" => return x"F5F";
            when x"E" => return x"5FF";
            when x"F" => return x"FFF";
            when others => return x"000";
        end case;
    end function;
end package body;