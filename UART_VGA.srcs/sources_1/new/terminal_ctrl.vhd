library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.terminal_pkg.all;

entity terminal_ctrl is
    generic(
        COLS : positive := 80;
        ROWS : positive := 30;
        ESC_TIMEOUT_CYCLES : positive := 5040000
    );
    port(
        clk, rst, clear_req : in std_logic;

        in_data  : in byte_t;
        in_valid : in std_logic;
        in_ready : out std_logic;

        wr_en : out std_logic := '0';
        wr_addr : out addr_t := (others => '0');
        wr_data : out cell_t := x"0720";

        cursor_col : out column_t;
        cursor_row, origin_row : out row_t;

        foreground, background : out color_t;
        cursor_enabled, screen_ready, busy : out std_logic
    );
end entity;

architecture rtl of terminal_ctrl is
    constant CELLS : positive := COLS*ROWS;

    type state_t is (
        IDLE,
        CLEAR_ALL,
        ERASE_RANGE,
        WRITE_PENDING,
        APPLY_SGR
    );

    type parser_t is (
        NORMAL,
        ESCAPE,
        ESC_INTERMEDIATE,
        CSI_SEQUENCE
    );

    type params_t is array(0 to 3) of natural range 0 to 999;

    signal state : state_t := CLEAR_ALL;
    signal erase_return : state_t := IDLE;
    signal parser : parser_t := NORMAL;

    signal params : params_t := (others => 0);

    signal param_index, sgr_index, sgr_last :
        natural range 0 to 3 := 0;

    signal esc_ticks :
        natural range 0 to ESC_TIMEOUT_CYCLES-1 := 0;

    signal csi_bad, csi_private, wrap_pending, bold_enabled :
        boolean := false;

    signal col_i : natural range 0 to COLS-1 := 0;
    signal row_i, origin_i : natural range 0 to ROWS-1 := 0;

    signal fg : natural range 0 to 15 := 7;
    signal bg : natural range 0 to 15 := 0;

    signal cursor_en_i : std_logic := '1';
    signal screen_ready_i : std_logic := '0';

    signal clear_index, erase_addr, erase_last :
        natural range 0 to CELLS-1 := 0;

    signal blank_cell : cell_t := x"0720";
    signal pending_char : byte_t := (others => '0');
    signal ready_i : std_logic;

    function cell_addr(
        row, col, origin : natural
    ) return natural is
        variable physical : natural;
    begin
        physical := row+origin;

        if physical >= ROWS then
            physical := physical-ROWS;
        end if;

        return physical*COLS+col;
    end function;
begin
    assert COLS <= 128 and ROWS <= 32 and CELLS <= 4096
        report "Unsupported terminal dimensions"
        severity failure;

    ready_i <= sl(
        state = IDLE and clear_req = '0' and rst = '0'
    );

    in_ready <= ready_i;
    busy <= sl(state /= IDLE);

    cursor_col <= col_i;
    cursor_row <= row_i;
    origin_row <= origin_i;

    foreground <= std_logic_vector(to_unsigned(fg, 4));
    background <= std_logic_vector(to_unsigned(bg, 4));

    cursor_enabled <= cursor_en_i;
    screen_ready <= screen_ready_i;

    process(clk)
        variable b, n, target : natural;

        procedure start_clear(go_home : boolean) is
        begin
            state <= CLEAR_ALL;
            clear_index <= 0;
            origin_i <= 0;

            blank_cell <= make_cell(fg, bg, x"20");
            screen_ready_i <= '0';

            parser <= NORMAL;
            wrap_pending <= false;

            if go_home then
                col_i <= 0;
                row_i <= 0;
            end if;
        end procedure;

        procedure newline(return_state : state_t) is
        begin
            col_i <= 0;
            wrap_pending <= false;

            if row_i = ROWS-1 then
                if origin_i = ROWS-1 then
                    origin_i <= 0;
                else
                    origin_i <= origin_i+1;
                end if;

                -- Old top row becomes the new bottom row.
                erase_addr <= origin_i*COLS;
                erase_last <= origin_i*COLS+COLS-1;

                blank_cell <= make_cell(fg, bg, x"20");
                erase_return <= return_state;
                state <= ERASE_RANGE;
            else
                row_i <= row_i+1;
                state <= return_state;
            end if;
        end procedure;
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state <= CLEAR_ALL;
                erase_return <= IDLE;
                parser <= NORMAL;

                params <= (others => 0);
                param_index <= 0;
                sgr_index <= 0;
                sgr_last <= 0;
                esc_ticks <= 0;

                csi_bad <= false;
                csi_private <= false;
                wrap_pending <= false;
                bold_enabled <= false;

                col_i <= 0;
                row_i <= 0;
                origin_i <= 0;

                fg <= 7;
                bg <= 0;

                cursor_en_i <= '1';
                screen_ready_i <= '0';

                clear_index <= 0;
                erase_addr <= 0;
                erase_last <= 0;

                blank_cell <= x"0720";
                pending_char <= (others => '0');

                wr_en <= '0';
                wr_addr <= (others => '0');
                wr_data <= x"0720";
            else
                wr_en <= '0';

                if parser /= NORMAL then
                    if esc_ticks = ESC_TIMEOUT_CYCLES-1 then
                        parser <= NORMAL;
                        esc_ticks <= 0;
                    else
                        esc_ticks <= esc_ticks+1;
                    end if;
                else
                    esc_ticks <= 0;
                end if;

                if clear_req = '1' then
                    start_clear(true);
                else
                    case state is
                        when CLEAR_ALL =>
                            wr_en <= '1';
                            wr_addr <= to_unsigned(clear_index, 12);
                            wr_data <= blank_cell;

                            if clear_index = CELLS-1 then
                                state <= IDLE;
                                screen_ready_i <= '1';
                            else
                                clear_index <= clear_index+1;
                            end if;

                        when ERASE_RANGE =>
                            wr_en <= '1';
                            wr_addr <= to_unsigned(erase_addr, 12);
                            wr_data <= blank_cell;

                            if erase_addr = erase_last then
                                state <= erase_return;
                            else
                                erase_addr <= erase_addr+1;
                            end if;

                        when WRITE_PENDING =>
                            wr_en <= '1';

                            wr_addr <= to_unsigned(
                                cell_addr(row_i, col_i, origin_i), 12
                            );

                            wr_data <= make_cell(fg, bg, pending_char);

                            if col_i = COLS-1 then
                                wrap_pending <= true;
                            else
                                col_i <= col_i+1;
                            end if;

                            state <= IDLE;

                        when APPLY_SGR =>
                            n := params(sgr_index);

                            case n is
                                when 0 =>
                                    fg <= 7;
                                    bg <= 0;
                                    bold_enabled <= false;

                                when 1 =>
                                    if fg < 8 then
                                        fg <= fg+8;
                                    end if;

                                    bold_enabled <= true;

                                when 22 =>
                                    if fg >= 8 then
                                        fg <= fg-8;
                                    end if;

                                    bold_enabled <= false;

                                when 30 to 37 =>
                                    if bold_enabled then
                                        fg <= n-30+8;
                                    else
                                        fg <= n-30;
                                    end if;

                                when 39 =>
                                    if bold_enabled then
                                        fg <= 15;
                                    else
                                        fg <= 7;
                                    end if;

                                when 40 to 47 =>
                                    bg <= n-40;

                                when 49 =>
                                    bg <= 0;

                                when 90 to 97 =>
                                    fg <= n-90+8;

                                when 100 to 107 =>
                                    bg <= n-100+8;

                                when others =>
                                    null;
                            end case;

                            if sgr_index = sgr_last then
                                state <= IDLE;
                            else
                                sgr_index <= sgr_index+1;
                            end if;

                        when IDLE =>
                            if in_valid = '1' and ready_i = '1' then
                                b := to_integer(unsigned(in_data));
                                esc_ticks <= 0;

                                case parser is
                                    when NORMAL =>
                                        if b >= 32 and b <= 126 then
                                            if wrap_pending then
                                                pending_char <= in_data;
                                                newline(WRITE_PENDING);
                                            else
                                                wr_en <= '1';

                                                wr_addr <= to_unsigned(
                                                    cell_addr(
                                                        row_i,
                                                        col_i,
                                                        origin_i
                                                    ),
                                                    12
                                                );

                                                wr_data <= make_cell(
                                                    fg, bg, in_data
                                                );

                                                -- Delay wrapping until
                                                -- the next printable byte.
                                                if col_i = COLS-1 then
                                                    wrap_pending <= true;
                                                else
                                                    col_i <= col_i+1;
                                                end if;
                                            end if;
                                        else
                                            case b is
                                                when 27 =>
                                                    parser <= ESCAPE;

                                                when 13 =>
                                                    col_i <= 0;
                                                    wrap_pending <= false;

                                                when 10 =>
                                                    newline(IDLE);

                                                when 12 =>
                                                    start_clear(true);

                                                when 9 =>
                                                    target := (col_i/8+1)*8;

                                                    if wrap_pending or
                                                       target >= COLS then
                                                        newline(IDLE);
                                                    else
                                                        col_i <= target;
                                                        wrap_pending <= false;
                                                    end if;

                                                when 8 | 127 =>
                                                    if wrap_pending then
                                                        wrap_pending <= false;
                                                        wr_en <= '1';

                                                        wr_addr <= to_unsigned(
                                                            cell_addr(
                                                                row_i,
                                                                col_i,
                                                                origin_i
                                                            ),
                                                            12
                                                        );
                                                    elsif col_i /= 0 then
                                                        col_i <= col_i-1;
                                                        wr_en <= '1';

                                                        wr_addr <= to_unsigned(
                                                            cell_addr(
                                                                row_i,
                                                                col_i-1,
                                                                origin_i
                                                            ),
                                                            12
                                                        );
                                                    elsif row_i /= 0 then
                                                        row_i <= row_i-1;
                                                        col_i <= COLS-1;
                                                        wr_en <= '1';

                                                        wr_addr <= to_unsigned(
                                                            cell_addr(
                                                                row_i-1,
                                                                COLS-1,
                                                                origin_i
                                                            ),
                                                            12
                                                        );
                                                    end if;

                                                    wr_data <= make_cell(
                                                        fg, bg, x"20"
                                                    );

                                                when others =>
                                                    null;
                                            end case;
                                        end if;

                                    when ESCAPE =>
                                        if b = 91 then
                                            parser <= CSI_SEQUENCE;
                                            params <= (others => 0);
                                            param_index <= 0;
                                            csi_bad <= false;
                                            csi_private <= false;
                                        elsif b = 27 then
                                            parser <= ESCAPE;
                                        elsif b >= 32 and b <= 47 then
                                            -- ESC ( B, ESC ) 0, ESC # 8...
                                            parser <= ESC_INTERMEDIATE;
                                        else
                                            parser <= NORMAL;
                                        end if;

                                    when ESC_INTERMEDIATE =>
                                        -- Swallow the final byte.
                                        if b = 27 then
                                            parser <= ESCAPE;
                                        elsif b < 32 or b > 47 then
                                            parser <= NORMAL;
                                        end if;

                                    when CSI_SEQUENCE =>
                                        if b >= 48 and b <= 57 then
                                            if params(param_index) <= 99 then
                                                params(param_index) <=
                                                    params(param_index)*10+
                                                    b-48;
                                            else
                                                params(param_index) <= 999;
                                            end if;

                                        elsif b = 59 then
                                            if param_index < 3 then
                                                param_index <= param_index+1;
                                            else
                                                csi_bad <= true;
                                            end if;

                                        elsif b = 63 and
                                              param_index = 0 and
                                              params(0) = 0 and
                                              not csi_private then
                                            csi_private <= true;

                                        elsif b = 27 then
                                            parser <= ESCAPE;

                                        elsif b >= 64 and b <= 126 then
                                            parser <= NORMAL;

                                            if not csi_bad then
                                                if csi_private then
                                                    if params(0) = 25 and
                                                       param_index = 0 then
                                                        if b = 104 then
                                                            cursor_en_i <= '1';
                                                        elsif b = 108 then
                                                            cursor_en_i <= '0';
                                                        end if;
                                                    end if;
                                                else
                                                    n := params(0);

                                                    case b is
                                                        when 109 =>
                                                            sgr_index <= 0;
                                                            sgr_last <=
                                                                param_index;
                                                            state <= APPLY_SGR;

                                                        when 72 | 102 =>
                                                            if params(0) = 0 then
                                                                row_i <= 0;
                                                            elsif params(0) >=
                                                                  ROWS then
                                                                row_i <= ROWS-1;
                                                            else
                                                                row_i <=
                                                                    params(0)-1;
                                                            end if;

                                                            if params(1) = 0 then
                                                                col_i <= 0;
                                                            elsif params(1) >=
                                                                  COLS then
                                                                col_i <= COLS-1;
                                                            else
                                                                col_i <=
                                                                    params(1)-1;
                                                            end if;

                                                            wrap_pending <= false;

                                                        when 65 =>
                                                            if n = 0 then
                                                                n := 1;
                                                            end if;

                                                            if n > row_i then
                                                                row_i <= 0;
                                                            else
                                                                row_i <= row_i-n;
                                                            end if;

                                                            wrap_pending <= false;

                                                        when 66 =>
                                                            if n = 0 then
                                                                n := 1;
                                                            end if;

                                                            if row_i+n >=
                                                               ROWS then
                                                                row_i <= ROWS-1;
                                                            else
                                                                row_i <= row_i+n;
                                                            end if;

                                                            wrap_pending <= false;

                                                        when 67 =>
                                                            if n = 0 then
                                                                n := 1;
                                                            end if;

                                                            if col_i+n >=
                                                               COLS then
                                                                col_i <= COLS-1;
                                                            else
                                                                col_i <= col_i+n;
                                                            end if;

                                                            wrap_pending <= false;

                                                        when 68 =>
                                                            if n = 0 then
                                                                n := 1;
                                                            end if;

                                                            if n > col_i then
                                                                col_i <= 0;
                                                            else
                                                                col_i <= col_i-n;
                                                            end if;

                                                            wrap_pending <= false;

                                                        when 74 =>
                                                            if params(0) = 2 then
                                                                start_clear(false);
                                                            end if;

                                                        when 75 =>
                                                            if params(0) <= 2 then
                                                                if params(0) = 0
                                                                then
                                                                    erase_addr <=
                                                                        cell_addr(
                                                                            row_i,
                                                                            col_i,
                                                                            origin_i
                                                                        );
                                                                else
                                                                    erase_addr <=
                                                                        cell_addr(
                                                                            row_i,
                                                                            0,
                                                                            origin_i
                                                                        );
                                                                end if;

                                                                if params(0) = 1
                                                                then
                                                                    erase_last <=
                                                                        cell_addr(
                                                                            row_i,
                                                                            col_i,
                                                                            origin_i
                                                                        );
                                                                else
                                                                    erase_last <=
                                                                        cell_addr(
                                                                            row_i,
                                                                            COLS-1,
                                                                            origin_i
                                                                        );
                                                                end if;

                                                                blank_cell <=
                                                                    make_cell(
                                                                        fg,
                                                                        bg,
                                                                        x"20"
                                                                    );

                                                                erase_return <=
                                                                    IDLE;
                                                                state <=
                                                                    ERASE_RANGE;
                                                                wrap_pending <=
                                                                    false;
                                                            end if;

                                                        when others =>
                                                            null;
                                                    end case;
                                                end if;
                                            end if;
                                        else
                                            csi_bad <= true;
                                        end if;
                                end case;
                            end if;
                    end case;
                end if;
            end if;
        end if;
    end process;
end architecture;