-- Módulo: pwm_bram_ctrlr test bench
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 13.10.2026

-----------------------------------------------------------
-- Librerías
-----------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
use work.pwm_pkg.all;

-----------------------------------------------------------
-- Entidad
-----------------------------------------------------------
entity pwm_bram_ctrlr_tb is
    generic (
        G_SUM_VAL_N     : integer := 25;    -- Suma de todos los estados para simulación
        G_VARIOS_CLKS   : boolean := true
    );
end entity pwm_bram_ctrlr_tb;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of pwm_bram_ctrlr_tb is

    -------------------------------------------------
    -- Componentes
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Señales
    -------------------------------------------------
    -- Simulación
    constant C_FAST_CLK_P   : time := (10**9/C_SYS_CLK_HZ) * 1 ns;
    constant C_SLOW_CLK_P   : time := 2*C_FAST_CLK_P when G_VARIOS_CLKS else C_FAST_CLK_P;
    signal state            : string(1 to 8); 

    -- Port map
    signal CLK_WR_I         : std_logic;                                      
    signal CLK_RD_I         : std_logic;                                      
    signal RST_I            : std_logic;
    signal EN_I             : std_logic;                                      
    signal EN_WR_I          : std_logic;                                      
    signal ADDR_WR_I        : std_logic_vector((C_MEM_DEPTH_L2 - 1) downto 0);
    signal DATA_WR_I        : std_logic_vector((C_MAX_STATE_L2 - 1) downto 0);
    signal SEL_PORT_WR_I    : std_logic;                                      
    signal ADDR_RD_I        : std_logic_vector((C_MEM_DEPTH_L2 - 1) downto 0) := (others => '0');
    signal VAL_O            : std_logic_vector((C_MAX_STATE_L2 - 1) downto 0);

    -- Señales auxiliares
    signal s_wr_ready       : std_logic := '0';
    signal s_wr_ready_slow  : std_logic := '0';
    signal r_wr_ready_togl  : std_logic := '0';
    signal r_wr_ready_sync  : std_logic_vector(2 downto 0) := "000";
    signal s_rd_ready       : std_logic := '0';     -- Comportamiento de "end"
    signal s_change_config  : std_logic := '0';
    signal s_wr_n_estados   : integer range 0 to C_MEM_DEPTH_N := 0;
    signal s_rd_n_estados   : integer range 0 to C_MEM_DEPTH_N := 0;
    signal s_init           : std_logic := '0';
    signal s_wr_sum_val     : integer range 0 to G_SUM_VAL_N := 0;
    signal s_rd_sum_val     : integer range 0 to G_SUM_VAL_N := 0;
    signal s_wr_sum_mem     : t_mem := (others => 0);
    signal s_rd_sum_mem     : t_mem := (others => 0);
    signal s_cnt            : integer range 0 to G_SUM_VAL_N := 0;
    signal s_cnt_ts_activo  : integer range 0 to C_MEM_DEPTH_N := 0;
    signal s_ts_activo      : integer range 0 to G_SUM_VAL_N := 0;

    -------------------------------------------------
    -- Funciones y procedimientos
    -------------------------------------------------
    -- Wait
    procedure p_wait (
        constant period : in time
    ) is
    begin
        wait for 0.99*period;
        -- wait until rising_edge(CLK_RD_I);
        wait until rising_edge(CLK_WR_I);
    end procedure p_wait;

    -- Reset
    procedure p_reset (
        signal rst      : out std_logic;
        signal en       : out std_logic;
        signal en_wr    : out std_logic;
        signal addr_wr  : out std_logic_vector;
        signal data_wr  : out std_logic_vector
        -- signal sel_port : out std_logic;
        -- signal addr_rd  : out std_logic_vector
    ) is
    begin
        rst         <= C_RST_POL;
        en          <= '0';
        en_wr       <= '0';
        addr_wr     <= (others => '0');
        data_wr     <= (others => '0');
        -- sel_port    <= '0';
        -- addr_rd     <= (others => '0');
        p_wait(C_SLOW_CLK_P);
        rst         <= not C_RST_POL;
    end procedure p_reset;

    -- Suma de estados
    function f_sum_val (
        mem : in t_mem;
        n   : in integer
    ) return integer is
        variable v_acc  : integer   := 0;
    begin
        for i in 0 to (n-1) loop
            v_acc := v_acc + mem(i);
        end loop;
        return v_acc;
    end function f_sum_val;

    -- Memoria de suma de estados
    function f_mem_sum_val (
        mem : in t_mem;
        n   : in integer
    ) return t_mem is
        variable v_acc      : integer   := 0;
        variable v_acc_vec  : t_mem     := (others => 0);
    begin
        for i in 0 to (n-1) loop
            v_acc           := v_acc + mem(i);
            v_acc_vec(i)    := v_acc;
        end loop;
        return v_acc_vec;
    end function f_mem_sum_val;
            
            
begin

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    pwm_bram_ctrlr_i : entity work.pwm_bram_ctrlr
        generic map (
            G_RST_POL       => C_RST_POL,
            G_MAX_STATE_L2  => C_MAX_STATE_L2,  -- Longitud del vector de datos
            G_MEM_DEPTH_N   => C_MEM_DEPTH_N,   -- Profundidad de la memoria por puerto
            G_MEM_DEPTH_L2  => C_MEM_DEPTH_L2   -- Longitud del vector de direcciones por puerto
        )
        port map (
            CLK_WR_I        => CLK_WR_I,
            CLK_RD_I        => CLK_RD_I,
            RST_I           => RST_I,
            EN_I            => EN_I,
            EN_WR_I         => EN_WR_I,
            ADDR_WR_I       => ADDR_WR_I,
            DATA_WR_I       => DATA_WR_I,
            SEL_PORT_WR_I   => SEL_PORT_WR_I,
            ADDR_RD_I       => ADDR_RD_I,
            VAL_O           => VAL_O
        );

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- Relojes
    P_SLOW_CLK : process
    begin
        CLK_WR_I <= '0';
        wait for C_SLOW_CLK_P/2;
        CLK_WR_I <= '1';
        wait for C_SLOW_CLK_P/2;
    end process;

    P_FAST_CLK : process
    begin
        CLK_RD_I <= '0';
        wait for C_FAST_CLK_P/2;
        CLK_RD_I <= '1';
        wait for C_FAST_CLK_P/2;
    end process;

    -------------------------------------------------
    -- Estímulos
    -------------------------------------------------
    -- Estímulos y escritura de estados
    P_WR : process
        variable mem        : t_mem := (others => 0);
        variable n_estados  : integer := 0;
    begin

        ------------------------------
        -- Init
        ------------------------------
        assert FALSE report "*** Start simulation ***" severity note;

        state <= "INIT    ";
        -- p_reset(RST_I, EN_I, EN_WR_I, ADDR_WR_I, DATA_WR_I, SEL_PORT_WR_I, ADDR_RD_I);
        p_reset(RST_I, EN_I, EN_WR_I, ADDR_WR_I, DATA_WR_I);
        p_wait(5*C_SLOW_CLK_P);

        EN_I        <= '1';

        ------------------------------
        -- Config 1 : 1-4-2-1-3
        ------------------------------
        p_wait(10*C_SLOW_CLK_P);

        state <= "CONFIG 1";

        n_estados := 5;
        mem := (0 => 1,
                1 => 4,
                2 => 2,
                3 => 1,
                4 => 3,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            p_wait(C_SLOW_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        ADDR_WR_I   <= (others => '0');
        DATA_WR_I   <= (others => '0');
        
        s_wr_ready_slow <= '1';
        s_wr_n_estados  <= n_estados;
        s_wr_sum_val    <= f_sum_val(mem, n_estados);
        s_wr_sum_mem    <= f_mem_sum_val(mem, n_estados);
        p_wait(C_SLOW_CLK_P);
        s_wr_ready_slow <= '0';

        ------------------------------
        -- Config 2 : 1-1-6-1
        ------------------------------
        p_wait(50*C_SLOW_CLK_P);

        state <= "CONFIG 2";

        n_estados := 4;
        mem := (0 => 1,
                1 => 1,
                2 => 6,
                3 => 1,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            p_wait(C_SLOW_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        ADDR_WR_I   <= (others => '0');
        DATA_WR_I   <= (others => '0');
        
        s_wr_ready_slow <= '1';
        s_wr_n_estados  <= n_estados;
        s_wr_sum_val    <= f_sum_val(mem, n_estados);
        s_wr_sum_mem    <= f_mem_sum_val(mem, n_estados);
        p_wait(C_SLOW_CLK_P);
        s_wr_ready_slow <= '0';

        ------------------------------
        -- Config 3 : 5-1-3
        ------------------------------
        p_wait(30*C_SLOW_CLK_P);

        state <= "CONFIG 3";

        n_estados := 3;
        mem := (0 => 5,
                1 => 1,
                2 => 3,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            p_wait(C_SLOW_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        ADDR_WR_I   <= (others => '0');
        DATA_WR_I   <= (others => '0');

        s_wr_ready_slow <= '1';
        s_wr_n_estados  <= n_estados;
        s_wr_sum_val    <= f_sum_val(mem, n_estados);
        s_wr_sum_mem    <= f_mem_sum_val(mem, n_estados);
        p_wait(C_SLOW_CLK_P);
        s_wr_ready_slow <= '0';

        ------------------------------
        -- Config 4 : 1-6
        ------------------------------
        p_wait(40*C_SLOW_CLK_P);

        state <= "CONFIG 4";

        n_estados := 2;
        mem := (0 => 1,
                1 => 6,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            p_wait(C_SLOW_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        ADDR_WR_I   <= (others => '0');
        DATA_WR_I   <= (others => '0');

        s_wr_ready_slow <= '1';
        s_wr_n_estados  <= n_estados;
        s_wr_sum_val    <= f_sum_val(mem, n_estados);
        s_wr_sum_mem    <= f_mem_sum_val(mem, n_estados);
        p_wait(C_SLOW_CLK_P);
        s_wr_ready_slow <= '0';

        ------------------------------
        -- Reset
        ------------------------------
        p_wait(40*C_SLOW_CLK_P);

        state <= "RESET   ";
        p_reset(RST_I, EN_I, EN_WR_I, ADDR_WR_I, DATA_WR_I);
        p_wait(10*C_SLOW_CLK_P);

        ------------------------------
        -- End
        ------------------------------
        state <= "END SIM ";
        p_wait(10*C_SLOW_CLK_P);

        assert FALSE report "*** End simulation ***" severity failure;

    end process P_WR;

    -- Cambio de relojes
    gen_varios_clk_on : if G_VARIOS_CLKS = true generate

        P_CLK_IN : process (CLK_WR_I, RST_I)
        begin
            if (RST_I = C_RST_POL) then
                r_wr_ready_togl <= '0';
            elsif rising_edge(CLK_WR_I) then
                if (s_wr_ready_slow = '1') then
                    r_wr_ready_togl <= not r_wr_ready_togl;
                end if; 
            end if;
        end process P_CLK_IN;

        P_CLK_OUT : process (CLK_RD_I, RST_I)
        begin
            if (RST_I = C_RST_POL) then
                r_wr_ready_sync <= "000";
            elsif rising_edge(CLK_RD_I) then
                r_wr_ready_sync <= r_wr_ready_sync(1 downto 0) & r_wr_ready_togl;
            end if;
        end process P_CLK_OUT;

        s_wr_ready <= r_wr_ready_sync(2) xor r_wr_ready_sync(1);

    end generate gen_varios_clk_on;

    gen_varios_clk_off : if G_VARIOS_CLKS = false generate

        s_wr_ready <= s_wr_ready_slow;

    end generate gen_varios_clk_off;


    -- Cambio de configuración
    P_CHANGE : process (CLK_RD_I, RST_I)
    begin
        if (RST_I = C_RST_POL) then
            SEL_PORT_WR_I   <= '0';
            s_change_config <= '0';
            s_rd_n_estados  <= 0;
            s_init              <= '0';
            s_rd_sum_mem        <= s_wr_sum_mem;
        elsif rising_edge(CLK_RD_I) then
            if (s_wr_ready = '1') then
                s_init          <= '1';
                s_change_config <= '1';
            end if;
            -- Primera configuración
            if ((s_wr_ready = '1') and (s_init = '0')) then
                SEL_PORT_WR_I   <= not SEL_PORT_WR_I;
                s_change_config <= '0';
                s_rd_n_estados  <= s_wr_n_estados;
                s_rd_sum_val        <= s_wr_sum_val;
                s_rd_sum_mem        <= s_wr_sum_mem;
            -- Resto de configuraciones
            elsif ((s_change_config = '1') and (s_rd_ready = '1') and (f_slv_2_int(ADDR_RD_I) = (s_rd_n_estados - 1))) then
                SEL_PORT_WR_I   <= not SEL_PORT_WR_I;
                s_change_config <= '0';
                s_rd_n_estados  <= s_wr_n_estados;
                s_rd_sum_val        <= s_wr_sum_val;
                s_rd_sum_mem        <= s_wr_sum_mem;
            end if;
        end if;
    end process P_CHANGE;


    -- Generador de rd_ready
    P_GEN_RD_RDY : process(CLK_RD_I, RST_I)
    begin
        if (RST_I = C_RST_POL) then
            s_cnt           <= 0;
            s_cnt_ts_activo <= 0;
        elsif rising_edge(CLK_RD_I) then
            if (s_rd_n_estados > 0) then
                -- Contador
                if (s_cnt < (s_rd_sum_val - 1)) then
                    s_cnt <= s_cnt + 1;
                else
                    s_cnt <= 0;
                end if;
                -- Memoria de valores sumados
                if (s_ts_activo = (s_cnt + 1)) then
                    if (s_cnt_ts_activo < (s_rd_n_estados - 1)) then
                        s_cnt_ts_activo <= s_cnt_ts_activo + 1;
                    else
                        s_cnt_ts_activo <= 0;
                    end if;
                end if;
            else
                s_cnt           <= 0;
                s_cnt_ts_activo <= 0;
            end if;
        end if;
    end process P_GEN_RD_RDY;

    s_ts_activo <= s_rd_sum_mem(s_cnt_ts_activo);
    s_rd_ready  <= '1' when (s_cnt = (s_ts_activo - 1)) else '0';


    -- Lectura de datos
    P_RD : process(CLK_RD_I, RST_I)
    begin
        if (RST_I = C_RST_POL) then
            ADDR_RD_I <= (others => '0');
        elsif rising_edge(CLK_RD_I) then
            if (s_rd_n_estados > 0) then
                if (s_rd_ready = '1') then
                    if (f_slv_2_int(ADDR_RD_I) < (s_rd_n_estados - 1)) then
                        ADDR_RD_I <= std_logic_vector(unsigned(ADDR_RD_I) + 1);
                    else
                        ADDR_RD_I <= (others => '0');
                    end if;
                end if;
            else
                ADDR_RD_I <= (others => '0');
            end if;
        end if;
    end process P_RD;

end architecture beh;