library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use work.terminal_pkg.all;

entity tb_uart is
end entity;

architecture sim of tb_uart is
    constant TCLK : time := 39683 ps;          -- 25.2 MHz
    constant TBIT : time := 8680556 ps;        -- 115200 baud from PC side

    signal clk : std_logic := '0';
    signal rst : std_logic := '1';
    signal rx  : std_logic := '1';
    signal clear_req, test_mode, cursor_hide : std_logic := '0';
    signal r, g, b : color_t;
    signal hs, vs, rx_toggle, ready, err : std_logic;
    signal px, py : pixel_t;
    signal pact : std_logic;
    signal nbytes : unsigned(31 downto 0);
    signal done : boolean := false;

    type frame_t is array(0 to 479, 0 to 639) of std_logic_vector(11 downto 0);
    signal capture_req : integer := 0;
    signal capture_ack : integer := 0;
    signal bytes_sent : integer := 0;
begin
    clk <= not clk after TCLK/2 when not done;

    dut : entity work.terminal_core
        port map(clk => clk, rst => rst, clear_req => clear_req,
                 uart_rx => rx, test_mode => test_mode, cursor_hide => cursor_hide,
                 vga_r => r, vga_g => g, vga_b => b, vga_hs => hs, vga_vs => vs,
                 rx_toggle => rx_toggle, ready => ready, error_sticky => err,
                 received_bytes => nbytes,
                 pixel_x => px, pixel_y => py, pixel_active => pact,
                 debug_wr_en => open, debug_wr_addr => open, debug_wr_data => open,
                 debug_col => open, debug_row => open, debug_origin => open,
                 debug_cursor_on => open);

    -- Sync timing checks
    process
        variable t_last_hs, t_last_vs : time := 0 ns;
        variable n : integer := 0;
    begin
        wait until rst = '0';
        for i in 1 to 2000 loop
            wait until falling_edge(hs);
            if t_last_hs /= 0 ns and n < 3 then
                report "HS period = " & integer'image((now - t_last_hs)/TCLK) & " clk";
                n := n + 1;
            end if;
            t_last_hs := now;
        end loop;
        wait;
    end process;

    process
        variable t0 : time;
    begin
        wait until rst = '0';
        wait until falling_edge(vs);
        t0 := now;
        wait until rising_edge(vs);
        report "VS low width = " & integer'image((now - t0)/(800*TCLK)) & " lines";
        wait until falling_edge(vs);
        report "VS period = " & integer'image((now - t0)/(800*TCLK)) & " lines";
        wait;
    end process;

    -- colour outside active region?
    process(clk)
        variable bad : integer := 0;
    begin
        if rising_edge(clk) then
            if pact = '0' and (r /= x"0" or g /= x"0" or b /= x"0") then
                bad := bad + 1;
                if bad = 1 then report "RGB non-zero outside active video!" severity error; end if;
            end if;
        end if;
    end process;

    -- Frame grabber
    process
        variable fname : line;
        file f : text;
        variable l : line;
        variable pix : std_logic_vector(11 downto 0);
        variable frame : frame_t;
    begin
        loop
            wait until capture_req /= capture_ack;
            -- wait for start of active frame
            loop
                wait until rising_edge(clk);
                exit when pact = '1' and px = 0 and py = 0;
            end loop;
            loop
                if pact = '1' then
                    frame(to_integer(py), to_integer(px)) := r & g & b;
                end if;
                exit when pact = '1' and px = 639 and py = 479;
                wait until rising_edge(clk);
            end loop;
            file_open(f, "frame" & integer'image(capture_req) & ".ppm", write_mode);
            write(l, string'("P3 640 480 15")); writeline(f, l);
            for y in 0 to 479 loop
                for x in 0 to 639 loop
                    pix := frame(y, x);
                    write(l, integer'image(to_integer(unsigned(pix(11 downto 8)))) & " " &
                             integer'image(to_integer(unsigned(pix(7 downto 4)))) & " " &
                             integer'image(to_integer(unsigned(pix(3 downto 0)))) & " ");
                end loop;
                writeline(f, l);
            end loop;
            file_close(f);
            report "Captured frame " & integer'image(capture_req);
            capture_ack <= capture_req;
        end loop;
    end process;

    -- Stimulus
    process
        procedure tx(c : natural) is
            variable v : std_logic_vector(7 downto 0) := std_logic_vector(to_unsigned(c, 8));
        begin
            rx <= '0'; wait for TBIT;
            for i in 0 to 7 loop rx <= v(i); wait for TBIT; end loop;
            rx <= '1'; wait for TBIT;
            bytes_sent <= bytes_sent + 1;
        end procedure;
        procedure txs(s : string) is
        begin
            for i in s'range loop tx(character'pos(s(i))); end loop;
        end procedure;
        procedure esc(s : string) is begin tx(27); txs(s); end procedure;
        procedure crlf is begin tx(13); tx(10); end procedure;
        procedure grab(n : integer) is
        begin
            capture_req <= n;
            wait until capture_ack = n;
        end procedure;
    begin
        wait for 200 ns;
        rst <= '0';
        wait until ready = '1';
        report "screen ready at " & time'image(now);

        txs("Hello, Arty!"); crlf;
        esc("[1;31m"); txs("RED-bold"); esc("[0m"); txs(" normal ");
        esc("[42m"); txs("green-bg"); esc("[0m");
        esc("[94m"); txs(" bright-blue"); esc("[m"); crlf;
        for i in 0 to 7 loop txs("0123456789"); end loop; txs("ABCDE"); crlf;
        txs("a"); tx(9); txs("b"); tx(9); txs("c"); crlf;
        txs("abcX"); tx(8); txs("d"); crlf;
        txs("erase-me-tail"); esc("[5D"); esc("[K"); crlf;
        esc("(B"); txs("after ESC(B"); crlf;
        esc("[10;20H"); txs("@10,20");
        esc("[?25l"); esc("[?25h");
        esc("[38;5;196m"); txs(" 256col-ignored"); esc("[0m");
        wait for 1 ms;
        grab(1);

        esc("[30;1H"); crlf;
        for i in 1 to 32 loop
            txs("Scroll line " & integer'image(i)); crlf;
        end loop;
        txs("prompt> ");
        wait for 1 ms;
        grab(2);

        report "bytes sent=" & integer'image(bytes_sent) & " received=" &
               integer'image(to_integer(nbytes)) & " error_sticky=" & std_logic'image(err);

        -- Clear button
        clear_req <= '1'; wait until rising_edge(clk); clear_req <= '0';
        wait for 1 ms;
        txs("after clear");
        wait for 1 ms;
        grab(3);
        done <= true;
        wait;
    end process;
end architecture;