library ieee;
use ieee.std_logic_1164.all;
use work.terminal_pkg.all;

entity byte_fifo is
    generic(
        ADDR_BITS : positive := 6
    );
    port(
        clk, rst : in std_logic;

        in_data  : in byte_t;
        in_valid : in std_logic;
        in_ready : out std_logic;

        out_data  : out byte_t;
        out_valid : out std_logic;
        out_ready : in std_logic;

        overflow : out std_logic := '0'
    );
end entity;

architecture rtl of byte_fifo is
    constant DEPTH : positive := 2**ADDR_BITS;

    type memory_t is array(0 to DEPTH-1) of byte_t;
    signal mem : memory_t;

    signal wr_ptr, rd_ptr : natural range 0 to DEPTH-1 := 0;
    signal count : natural range 0 to DEPTH := 0;

    signal take, put, ready_i : std_logic;

    attribute ram_style : string;
    attribute ram_style of mem : signal is "distributed";
begin
    out_valid <= sl(count /= 0);
    out_data <= mem(rd_ptr);

    take <= sl(count /= 0 and out_ready = '1');
    ready_i <= sl(count < DEPTH or take = '1');

    in_ready <= ready_i;
    put <= in_valid and ready_i;

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                wr_ptr <= 0;
                rd_ptr <= 0;
                count <= 0;
                overflow <= '0';
            else
                overflow <= in_valid and not ready_i;

                if put = '1' then
                    mem(wr_ptr) <= in_data;

                    if wr_ptr = DEPTH-1 then
                        wr_ptr <= 0;
                    else
                        wr_ptr <= wr_ptr+1;
                    end if;
                end if;

                if take = '1' then
                    if rd_ptr = DEPTH-1 then
                        rd_ptr <= 0;
                    else
                        rd_ptr <= rd_ptr+1;
                    end if;
                end if;

                if put = '1' and take = '0' then
                    count <= count+1;
                elsif put = '0' and take = '1' then
                    count <= count-1;
                end if;
            end if;
        end if;
    end process;
end architecture;