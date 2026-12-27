library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.terminal_pkg.all;

entity text_ram is
    generic(
        CELLS : positive := 2400
    );
    port(
        clk, wr_en : in std_logic;

        wr_addr : in addr_t;
        wr_data : in cell_t;

        rd_addr : in addr_t;
        rd_data : out cell_t
    );
end entity;

architecture rtl of text_ram is
    type memory_t is array(0 to CELLS-1) of cell_t;
    signal mem : memory_t;

    attribute ram_style : string;
    attribute ram_style of mem : signal is "block";
begin
    -- RAM is cleared sequentially by terminal_ctrl.
    process(clk)
    begin
        if rising_edge(clk) then
            if wr_en = '1' then
                mem(to_integer(wr_addr)) <= wr_data;
            end if;

            rd_data <= mem(to_integer(rd_addr));
        end if;
    end process;
end architecture;