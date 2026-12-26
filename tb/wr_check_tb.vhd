-- Módulo: wr_check test bench
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 19.11.2026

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
entity wr_check_tb is
    generic (
        G_DEBUG : boolean   := false
    );
end entity wr_check_tb;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of wr_check_tb is

    -------------------------------------------------
    -- Componentes
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Señales
    -------------------------------------------------
    -- Simulación
    constant C_CLK_P    : time := (10**9/C_SYS_CLK_HZ) * 1 ns;
    signal state        : string(1 to 8); 

    -- Port map
    signal CLK_I        : std_logic;
    signal RST_I        : std_logic;
    signal EN_WR_I      : std_logic;                                         
    signal ADDR_WR_I    : std_logic_vector((C_MEM_DEPTH_L2 - 1) downto 0);
    signal DATA_WR_I    : std_logic_vector((C_MAX_STATE_L2 - 1) downto 0);
    signal N_ADDR_I     : std_logic_vector(C_MEM_DEPTH_L2 downto 0);
    signal SET_I        : std_logic;                                         
    signal CHECK_WR_O   : std_logic;
    signal CHECK_ERR_O  : std_logic_vector(2 downto 0);

    -- Memoria defectuosa
    type t_mem_defect is array (0 to 2*C_MEM_DEPTH_N - 1) of integer range -2*to_integer(C_MAX_STATE_N) to 2*to_integer(C_MAX_STATE_N);

    -------------------------------------------------
    -- Funciones y procedimientos
    -------------------------------------------------
    -- Wait
    procedure p_wait (
        constant period : in time
    ) is
    begin
        wait for 0.99*period;
        wait until rising_edge(CLK_I);
    end procedure p_wait;

    -- Reset
    procedure p_reset (
        signal rst      : out std_logic;
        signal en_wr    : out std_logic;
        signal addr_wr  : out std_logic_vector;
        signal data_wr  : out std_logic_vector;
        signal n_addr   : out std_logic_vector;
        signal set      : out std_logic
    ) is
    begin
        rst     <= C_RST_POL;
        en_wr   <= '0';
        addr_wr <= (others => '0');
        data_wr <= (others => '0');
        n_addr  <= (others => '0');
        set     <= '0';
        p_wait(C_CLK_P);
        rst     <= not C_RST_POL;
    end procedure p_reset;            
            
begin

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    wr_check_i : entity work.wr_check
        generic map (
            G_DEBUG         => G_DEBUG,
            G_RST_POL       => C_RST_POL,
            G_MAX_STATE_N   => C_MAX_STATE_N,
            G_MAX_STATE_L2  => C_MAX_STATE_L2,
            G_MEM_DEPTH_N   => C_MEM_DEPTH_N,
            G_MEM_DEPTH_L2  => C_MEM_DEPTH_L2,
            G_MAX_SUM_N     => C_MAX_SUM_N,
            G_MAX_SUM_L2    => C_MAX_SUM_L2
        )
        port map (
            CLK_I       => CLK_I,
            RST_I       => RST_I,
            EN_WR_I     => EN_WR_I,
            ADDR_WR_I   => ADDR_WR_I,
            DATA_WR_I   => DATA_WR_I,
            N_ADDR_I    => N_ADDR_I,
            SET_I       => SET_I,
            CHECK_WR_O  => CHECK_WR_O,
            CHECK_ERR_O => CHECK_ERR_O
        );

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- Reloj
    P_CLK : process
    begin
        CLK_I <= '0';
        wait for C_CLK_P/2;
        CLK_I <= '1';
        wait for C_CLK_P/2;
    end process;

    -------------------------------------------------
    -- Estímulos
    -------------------------------------------------
    -- Estímulos
    P_STIM : process
        variable mem        : t_mem_defect := (others => 0);
        variable n_estados  : integer := 0;
    begin

        ------------------------------
        -- Init
        ------------------------------
        assert FALSE report "*** Start simulation ***" severity note;

        state <= "INIT    ";
        p_reset(RST_I, EN_WR_I, ADDR_WR_I, DATA_WR_I, N_ADDR_I, SET_I);
        p_wait(5*C_CLK_P);

        ------------------------------
        -- Error 1.1: DATA fuera de rango por debajo
        ------------------------------
        p_wait(10*C_CLK_P);

        state <= "ERR 1.1 ";

        n_estados := 5;
        mem := (0 => 1,
                1 => 4,
                2 => 2,
                3 => 0,
                4 => 3,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            N_ADDR_I    <= f_int_2_slv(n_estados, N_ADDR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        SET_I       <= '1';
        p_wait(C_CLK_P);
        SET_I       <= '0';

        wait until falling_edge(CHECK_WR_O);
        assert (CHECK_ERR_O(0) = '1') report "*** Error no encontado. Valor esperado: 001 - Valor obtenido: " & f_slv_2_string(CHECK_ERR_O) severity error;

        ------------------------------
        -- Error 1.2: DATA fuera de rango por encima
        ------------------------------
        p_wait(10*C_CLK_P);

        state <= "ERR 1.2 ";

        n_estados := 5;
        mem := (0 => 1,
                1 => 4,
                2 => to_integer(C_MAX_STATE_N + 1),
                3 => 1,
                4 => 3,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            N_ADDR_I    <= f_int_2_slv(n_estados, N_ADDR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        SET_I       <= '1';
        p_wait(C_CLK_P);
        SET_I       <= '0';

        wait until falling_edge(CHECK_WR_O);
        assert (CHECK_ERR_O(0) = '1') report "*** Error no encontado. Valor esperado: 001 - Valor obtenido: " & f_slv_2_string(CHECK_ERR_O) severity error;

        ------------------------------
        -- Error 2.1: N_ADDR mal por abajo
        ------------------------------
        p_wait(10*C_CLK_P);

        state <= "ERR 2.1 ";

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
            N_ADDR_I    <= f_int_2_slv(n_estados - 1, N_ADDR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        SET_I       <= '1';
        p_wait(C_CLK_P);
        SET_I       <= '0';

        wait until falling_edge(CHECK_WR_O);
        assert (CHECK_ERR_O(1) = '1') report "*** Error no encontrado. Valor esperado: 010 - Valor obtenido: " & f_slv_2_string(CHECK_ERR_O) severity error;

        ------------------------------
        -- Error 2.2: N_ADDR mal por arriba
        ------------------------------
        p_wait(10*C_CLK_P);

        state <= "ERR 2.2 ";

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
            N_ADDR_I    <= f_int_2_slv(n_estados + 1, N_ADDR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        SET_I       <= '1';
        p_wait(C_CLK_P);
        SET_I       <= '0';

        wait until falling_edge(CHECK_WR_O);
        assert (CHECK_ERR_O(1) = '1') report "*** Error no encontrado. Valor esperado: 010 - Valor obtenido: " & f_slv_2_string(CHECK_ERR_O) severity error;

        ------------------------------
        -- Error 3.1: Suma de estados fuera de rango por abajo
        -- NOTE : No se puede dar por sí solo porque las entradas del DUT capan esta opción
        ------------------------------
        p_wait(10*C_CLK_P);

        state <= "ERR 3.1 ";

        n_estados := 2;
        mem := (0 => 0,
                1 => 1,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            N_ADDR_I    <= f_int_2_slv(n_estados, N_ADDR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        SET_I       <= '1';
        p_wait(C_CLK_P);
        SET_I       <= '0';

        wait until falling_edge(CHECK_WR_O);
        assert (CHECK_ERR_O(2) = '1') report "*** Error no encontrado. Valor esperado: 1XX - Valor obtenido: " & f_slv_2_string(CHECK_ERR_O) severity error;
        
        ------------------------------
        -- Error 3.2: Suma de estados fuera de rango por encima
        -- NOTE : No se puede dar por sí solo porque las entradas del DUT capan esta opción
        ------------------------------
        p_wait(10*C_CLK_P);

        state <= "ERR 3.2 ";

        n_estados := 3;
        mem := (0 => to_integer(C_MAX_SUM_N),
                1 => 1,
                2 => 1,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            N_ADDR_I    <= f_int_2_slv(n_estados, N_ADDR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        SET_I       <= '1';
        p_wait(C_CLK_P);
        SET_I       <= '0';

        wait until falling_edge(CHECK_WR_O);
        assert (CHECK_ERR_O(2) = '1') report "*** Error no encontrado. Valor esperado: 1XX - Valor obtenido: " & f_slv_2_string(CHECK_ERR_O) severity error;

        ------------------------------
        -- No error
        ------------------------------
        p_wait(10*C_CLK_P);

        state <= "NO ERROR";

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
            N_ADDR_I    <= f_int_2_slv(n_estados, N_ADDR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        SET_I       <= '1';
        p_wait(C_CLK_P);
        SET_I       <= '0';

        wait until falling_edge(CHECK_WR_O);
        assert (CHECK_ERR_O = "000") report "*** Error inesperado. Valor esperado: 000 - Valor obtenido: " & f_slv_2_string(CHECK_ERR_O) severity error;

        ------------------------------
        -- Múltiples errores
        ------------------------------
        p_wait(10*C_CLK_P);

        state <= "ERROR + ";

        n_estados := 131;
        mem := (0       => 0,
                others  => to_integer(C_MAX_STATE_N));

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            N_ADDR_I    <= f_int_2_slv(n_estados + 1, N_ADDR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        SET_I       <= '1';
        p_wait(C_CLK_P);
        SET_I       <= '0';

        wait until falling_edge(CHECK_WR_O);
        assert (CHECK_ERR_O = "111") report "*** Error inconsistente. Valor esperado: 111 - Valor obtenido: " & f_slv_2_string(CHECK_ERR_O) severity error;

        ------------------------------
        -- Reset
        ------------------------------
        p_wait(10*C_CLK_P);

        state <= "RESET   ";
        p_reset(RST_I, EN_WR_I, ADDR_WR_I, DATA_WR_I, N_ADDR_I, SET_I);
        p_wait(10*C_CLK_P);

        ------------------------------
        -- End
        ------------------------------
        state <= "END SIM ";
        p_wait(10*C_CLK_P);

        assert FALSE report "*** End simulation ***" severity failure;

    end process P_STIM;


end architecture beh;