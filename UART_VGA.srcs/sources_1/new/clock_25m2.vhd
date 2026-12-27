library ieee;
use ieee.std_logic_1164.all;

library unisim;
use unisim.vcomponents.all;

entity clock_25m2 is
    generic(
        SIMULATION : boolean := false
    );
    port(
        clk100, reset : in std_logic;
        clk_pixel, locked : out std_logic
    );
end entity;

architecture rtl of clock_25m2 is
    signal fb_raw, fb_buf, out_raw : std_logic;
begin
    g_hardware : if not SIMULATION generate
        -- VCO = 100 MHz * 31.5 / 5 = 630 MHz.
        -- Pixel clock = 630 MHz / 25 = 25.2 MHz.

        u_mmcm : MMCME2_BASE
            generic map(
                BANDWIDTH => "OPTIMIZED",
                CLKIN1_PERIOD => 10.0,

                DIVCLK_DIVIDE => 5,
                CLKFBOUT_MULT_F => 31.5,
                CLKFBOUT_PHASE => 0.0,

                CLKOUT0_DIVIDE_F => 25.0,
                CLKOUT0_DUTY_CYCLE => 0.5,
                CLKOUT0_PHASE => 0.0,

                STARTUP_WAIT => false
            )
            port map(
                CLKIN1 => clk100,
                CLKFBIN => fb_buf,

                RST => reset,
                PWRDWN => '0',

                CLKFBOUT => fb_raw,
                CLKFBOUTB => open,

                CLKOUT0 => out_raw,
                CLKOUT0B => open,

                CLKOUT1 => open,
                CLKOUT1B => open,

                CLKOUT2 => open,
                CLKOUT2B => open,

                CLKOUT3 => open,
                CLKOUT3B => open,

                CLKOUT4 => open,
                CLKOUT5 => open,
                CLKOUT6 => open,

                LOCKED => locked
            );

        u_feedback : BUFG
            port map(
                I => fb_raw,
                O => fb_buf
            );

        u_output : BUFG
            port map(
                I => out_raw,
                O => clk_pixel
            );
    end generate;

    g_simulation : if SIMULATION generate
        signal model_clk : std_logic := '0';
        signal model_locked : std_logic := '0';
        signal lock_count : natural range 0 to 31 := 0;
    begin
        -- Functional simulation only.
        -- Keep SIMULATION=false when generating a bitstream.
        model_clk <= not model_clk after 19.841269841 ns;

        clk_pixel <= model_clk;
        locked <= model_locked;

        process(clk100)
        begin
            if rising_edge(clk100) then
                if reset = '1' then
                    model_locked <= '0';
                    lock_count <= 0;
                elsif model_locked = '0' then
                    if lock_count = 31 then
                        model_locked <= '1';
                    else
                        lock_count <= lock_count+1;
                    end if;
                end if;
            end if;
        end process;
    end generate;
end architecture;