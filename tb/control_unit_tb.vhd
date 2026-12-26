-- Módulo: control_unit test bench
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 22.11.2026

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
entity control_unit_tb is
    generic (
        G_DEBUG         : boolean   := false;   -- Depuración
        G_CHECK_CFG_ERR : boolean   := true     -- Módulo de checkeo de configuración
    );
end entity control_unit_tb;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of control_unit_tb is

    -------------------------------------------------
    -- Componentes
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Señales
    -------------------------------------------------
    -- Simulación
    constant C_CLK_FAST_P   : time := (10**9/C_SYS_CLK_HZ) * 1 ns;
    constant C_CLK_SLOW_P   : time := 2 * C_CLK_FAST_P;
    signal state            : string(1 to 8);

    -- Port map
    signal CLK_FAST_I          : std_logic;
    signal CLK_SLOW_I          : std_logic;
    signal RST_I               : std_logic;
    signal REG_DIRECCIONES_I   : std_logic_vector((C_REG_WIDTH - 1) downto 0);
    signal REG_CONTROL_I       : std_logic_vector((C_REG_WIDTH - 1) downto 0);
    signal REG_WR_DATA_I       : std_logic_vector((C_REG_WIDTH - 1) downto 0);
    signal REG_WR_DATA_VALID_I : std_logic_vector((C_REG_WIDTH - 1) downto 0);
    signal REG_N_ADDR_I        : std_logic_vector((C_REG_WIDTH - 1) downto 0);
    signal REG_INIT_POL_I      : std_logic_vector((C_REG_WIDTH - 1) downto 0);
    signal REG_ERRORES_CFG_O   : std_logic_vector((C_REG_WIDTH - 1) downto 0);
    signal REG_STATUS_01_16_O  : std_logic_vector((C_REG_WIDTH - 1) downto 0);
    signal REG_STATUS_17_32_O  : std_logic_vector((C_REG_WIDTH - 1) downto 0);
    signal REG_ERR_CFG_BLOQ_O  : std_logic_vector((C_REG_WIDTH - 1) downto 0);
    signal ACCESO_CONTROL_I    : std_logic;
    signal PWM_TOP_I           : t_pwm_outs;
    signal PWM_TOP_SLOW_O      : t_pwm_slow_ins;
    signal PWM_TOP_FAST_O      : t_pwm_fast_ins;

    -------------------------------------------------
    -- Funciones y procedimientos
    -------------------------------------------------
    -- Wait
    procedure p_wait (
        constant period : in time
    ) is
    begin
        wait for 0.99*period;
        wait until rising_edge(CLK_SLOW_I);
    end procedure p_wait;

    -- Reset
    procedure p_reset (
        signal rst      : out std_logic;
        signal reg_dir  : out std_logic_vector;
        signal reg_ctr  : out std_logic_vector;
        signal reg_dat  : out std_logic_vector;
        signal reg_dav  : out std_logic_vector;
        signal reg_nad  : out std_logic_vector;
        signal reg_ini  : out std_logic_vector;
        signal acc_ctr  : out std_logic;
        signal pwm_top  : out t_pwm_outs
    ) is
    begin
        rst     <= C_RST_POL;
        reg_dir <= (others => '0');
        reg_ctr <= (others => '0');
        reg_dat <= (others => '0');
        reg_dav <= (others => '0');
        reg_nad <= (others => '0');
        reg_ini <= (others => '0');
        acc_ctr <= '0';
        for i in 0 to (C_PWM_N - 1) loop
            pwm_top(i).status   <= (others => '0'); 
            pwm_top(i).cfg_bloq <= '0'; 
            pwm_top(i).pwm      <= '0'; 
        end loop;
        p_wait(C_CLK_SLOW_P);
        rst     <= not C_RST_POL;
    end procedure p_reset;

    -- Escritura en registro de entrada
    procedure p_wr_data (
        signal reg_ctr      : out std_logic_vector;
        signal reg_dat      : out std_logic_vector;
        signal reg_dav      : out std_logic_vector;
        signal reg_nad      : out std_logic_vector;
        signal reg_ini      : out std_logic_vector;
        signal acc_ctr      : out std_logic;
        variable mem        : in t_mem;
        variable n_addr     : in natural;
        variable init_p     : in std_logic;
        constant force_err  : in std_logic
    ) is
    begin
        -- Inicia WR_CFG
        reg_ctr <= C_WR_CFG;
        acc_ctr <= '1', '0' after 1.001*C_CLK_SLOW_P;
        -- Escribe N_ADDR
        if (force_err = '1') then
            reg_nad <= f_int_2_slv(n_addr + 1, reg_nad'length);
        else
            reg_nad <= f_int_2_slv(n_addr, reg_nad'length);
        end if;
        -- Escribe INIT_POL
        reg_ini <= (0 => init_p, others => '0');
        -- Escribe datos, con valid al final
        for i in 0 to (n_addr - 1) loop
            reg_dat <= f_int_2_slv(mem(i), reg_dat'length);
            if (C_CLK_FAST_P = C_CLK_SLOW_P) then
                reg_dav <= (0 => '1', others => '0');
                p_wait(C_CLK_SLOW_P);
            else
                p_wait(C_CLK_SLOW_P - C_CLK_FAST_P);
                reg_dav <= (0 => '1', others => '0');
                p_wait(C_CLK_FAST_P);
                reg_dav <= (0 => '0', others => '0');
            end if;
        end loop;
        reg_dav <= (0 => '0', others => '0');
        -- Finaliza wr_cfg
        reg_ctr <= (others => '0');
        acc_ctr <= '1', '0' after 1.001*C_CLK_SLOW_P;
        if (G_CHECK_CFG_ERR = true) then
            p_wait(5*C_CLK_SLOW_P);
        else
            p_wait(C_CLK_SLOW_P);
        end if;
    end p_wr_data;
            
begin

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    control_unit_i : entity work.control_unit
        generic map (
            G_DEBUG         => G_DEBUG,
            G_RST_POL       => C_RST_POL,
            G_REG_WIDTH     => C_REG_WIDTH,
            G_PWM_N         => C_PWM_N,
            G_MAX_STATE_N   => C_MAX_STATE_N,
            G_MAX_STATE_L2  => C_MAX_STATE_L2,
            G_MEM_DEPTH_N   => C_MEM_DEPTH_N,
            G_MEM_DEPTH_L2  => C_MEM_DEPTH_L2,
            G_MAX_SUM_N     => C_MAX_SUM_N,
            G_MAX_SUM_L2    => C_MAX_SUM_L2,
            G_CHECK_CFG_ERR => G_CHECK_CFG_ERR
        )
        port map (
            CLK_FAST_I          => CLK_FAST_I,
            CLK_SLOW_I          => CLK_SLOW_I,
            RST_I               => RST_I,
            REG_DIRECCIONES_I   => REG_DIRECCIONES_I,
            REG_CONTROL_I       => REG_CONTROL_I,
            REG_WR_DATA_I       => REG_WR_DATA_I,
            REG_WR_DATA_VALID_I => REG_WR_DATA_VALID_I,
            REG_N_ADDR_I        => REG_N_ADDR_I,
            REG_INIT_POL_I      => REG_INIT_POL_I,
            REG_ERRORES_CFG_O   => REG_ERRORES_CFG_O,
            REG_STATUS_01_16_O  => REG_STATUS_01_16_O,
            REG_STATUS_17_32_O  => REG_STATUS_17_32_O,
            REG_ERR_CFG_BLOQ_O  => REG_ERR_CFG_BLOQ_O,
            ACCESO_CONTROL_I    => ACCESO_CONTROL_I,
            PWM_TOP_I           => PWM_TOP_I,
            PWM_TOP_SLOW_O      => PWM_TOP_SLOW_O,
            PWM_TOP_FAST_O      => PWM_TOP_FAST_O
        );

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- Reloj
    P_CLK_FAST : process
    begin
        CLK_FAST_I <= '1';
        wait for C_CLK_FAST_P/2;
        CLK_FAST_I <= '0';
        wait for C_CLK_FAST_P/2;
    end process;

    P_CLK_SLOW : process
    begin
        CLK_SLOW_I <= '1';
        wait for C_CLK_SLOW_P/2;
        CLK_SLOW_I <= '0';
        wait for C_CLK_SLOW_P/2;
    end process;

    -------------------------------------------------
    -- Estímulos
    -------------------------------------------------
    -- Estímulos
    P_STIM : process
        variable mem        : t_mem := (others => 0);
        variable n_estados  : integer := 0;
        variable init_pol   : std_logic := '1';
    begin

        ------------------------------
        -- Init
        ------------------------------
        assert FALSE report "*** Start simulation ***" severity note;

        state <= "INIT    ";
        p_reset(RST_I, REG_DIRECCIONES_I, REG_CONTROL_I, REG_WR_DATA_I, REG_WR_DATA_VALID_I, REG_N_ADDR_I, REG_INIT_POL_I, ACCESO_CONTROL_I, PWM_TOP_I);
        
        p_wait(10*C_CLK_SLOW_P);

        ------------------------------
        -- Config 1: Normal
        ------------------------------
        state <= "CONFIG 1";
        
        n_estados := 5;
        init_pol := '1';
        mem := (0 => 1,
                1 => 4,
                2 => 2,
                3 => 1,
                4 => 3,
                others => 0);
        
        REG_DIRECCIONES_I <= x"0000_0001";
        p_wait(C_CLK_SLOW_P);
        -- Configurar
        p_wr_data(REG_CONTROL_I, REG_WR_DATA_I, REG_WR_DATA_VALID_I, REG_N_ADDR_I, REG_INIT_POL_I, ACCESO_CONTROL_I, mem, n_estados, init_pol, '0');
        -- Aplicar
        REG_CONTROL_I       <= C_APPLY_CFG;
        ACCESO_CONTROL_I    <= '1', '0' after 1.001*C_CLK_SLOW_P;
        p_wait(C_CLK_SLOW_P);

        p_wait(10*C_CLK_SLOW_P);
        PWM_TOP_I(0).status <= "01";
        p_wait(20*C_CLK_SLOW_P);
        PWM_TOP_I(0).status <= "11";
        p_wait(5*C_CLK_SLOW_P);
        PWM_TOP_I(0).status <= "00";
        p_wait(30*C_CLK_SLOW_P);
        
        ------------------------------
        -- Config 2: Error de config por N_ADDR
        ------------------------------
        state <= "CONFIG 2";

        n_estados := 5;
        init_pol := '1';
        mem := (0 => 1,
                1 => 4,
                2 => 0,
                3 => 1,
                4 => 3,
                others => 0);
        
        REG_DIRECCIONES_I <= x"0000_0001";
        p_wait(C_CLK_SLOW_P);
        -- Configurar
        p_wr_data(REG_CONTROL_I, REG_WR_DATA_I, REG_WR_DATA_VALID_I, REG_N_ADDR_I, REG_INIT_POL_I, ACCESO_CONTROL_I, mem, n_estados, init_pol, '1');
        -- Aplicar
        REG_CONTROL_I       <= C_APPLY_CFG;
        ACCESO_CONTROL_I    <= '1', '0' after 1.001*C_CLK_SLOW_P;
        p_wait(C_CLK_SLOW_P);

        p_wait(30*C_CLK_SLOW_P);

        ------------------------------
        -- Config 3: Normal 2 configs
        ------------------------------
        state <= "CONFIG 3";
        
        n_estados := 3;
        init_pol := '1';
        mem := (0 => 1,
                1 => 5,
                2 => 1,
                others => 0);
        
        REG_DIRECCIONES_I <= x"0000_0001";
        p_wait(C_CLK_SLOW_P);
        -- Configurar
        p_wr_data(REG_CONTROL_I, REG_WR_DATA_I, REG_WR_DATA_VALID_I, REG_N_ADDR_I, REG_INIT_POL_I, ACCESO_CONTROL_I, mem, n_estados, init_pol, '0');
        -- Aplicar
        REG_CONTROL_I       <= C_APPLY_CFG;
        ACCESO_CONTROL_I    <= '1', '0' after 1.001*C_CLK_SLOW_P;
        p_wait(C_CLK_SLOW_P);

        p_wait(30*C_CLK_SLOW_P);

        n_estados := 3;
        init_pol := '0';
        mem := (0 => 2,
                1 => 1,
                2 => 1,
                others => 0);
        
        -- Configurar
        p_wr_data(REG_CONTROL_I, REG_WR_DATA_I, REG_WR_DATA_VALID_I, REG_N_ADDR_I, REG_INIT_POL_I, ACCESO_CONTROL_I, mem, n_estados, init_pol, '0');
        -- Aplicar
        REG_CONTROL_I       <= C_APPLY_CFG;
        ACCESO_CONTROL_I    <= '1', '0' after 1.001*C_CLK_SLOW_P;
        p_wait(C_CLK_SLOW_P);

        p_wait(30*C_CLK_SLOW_P);

        ------------------------------
        -- Config 4: No se carga por CFG_BLOQ
        ------------------------------
        state <= "CONFIG 4";
        
        n_estados := 3;
        init_pol := '1';
        mem := (0 => 6,
                1 => 1,
                2 => 3,
                others => 0);

        PWM_TOP_I(0).cfg_bloq <= '1';
        
        REG_DIRECCIONES_I <= x"0000_0001";
        p_wait(C_CLK_SLOW_P);
        -- Configurar
        p_wr_data(REG_CONTROL_I, REG_WR_DATA_I, REG_WR_DATA_VALID_I, REG_N_ADDR_I, REG_INIT_POL_I, ACCESO_CONTROL_I, mem, n_estados, init_pol, '0');
        -- Aplicar
        REG_CONTROL_I       <= C_APPLY_CFG;
        ACCESO_CONTROL_I    <= '1', '0' after 1.001*C_CLK_SLOW_P;
        p_wait(C_CLK_SLOW_P);

        p_wait(30*C_CLK_SLOW_P);
        PWM_TOP_I(0).cfg_bloq <= '0';

        ------------------------------
        -- Config 5: 2 configuraciones diferentes en 2 módulos diferentes, se aplican a la vez
        ------------------------------
        state <= "CONFIG 5";
        
        n_estados := 3;
        init_pol := '1';
        mem := (0 => 1,
                1 => 5,
                2 => 1,
                others => 0);
        
        -- Configura el primero
        REG_DIRECCIONES_I <= x"0000_0001";
        p_wait(C_CLK_SLOW_P);
        -- Configurar
        p_wr_data(REG_CONTROL_I, REG_WR_DATA_I, REG_WR_DATA_VALID_I, REG_N_ADDR_I, REG_INIT_POL_I, ACCESO_CONTROL_I, mem, n_estados, init_pol, '0');
        
        n_estados := 2;
        init_pol := '0';
        mem := (0 => 4,
                1 => 2,
                others => 0);
        
        -- Configura el segundo
        REG_DIRECCIONES_I <= x"0000_0002";
        p_wait(C_CLK_SLOW_P);
        -- Configurar
        p_wr_data(REG_CONTROL_I, REG_WR_DATA_I, REG_WR_DATA_VALID_I, REG_N_ADDR_I, REG_INIT_POL_I, ACCESO_CONTROL_I, mem, n_estados, init_pol, '0');
        
        -- Inicia los dos
        REG_DIRECCIONES_I <= x"0000_0003";
        REG_CONTROL_I       <= C_APPLY_CFG;
        ACCESO_CONTROL_I    <= '1', '0' after 1.001*C_CLK_SLOW_P;
        p_wait(C_CLK_SLOW_P);

        p_wait(30*C_CLK_SLOW_P);
        
        ------------------------------
        -- Config 6: 1 configuración en 2 módulos diferentes, se aplican a la vez y se apagan separados
        ------------------------------
        state <= "CONFIG 6";
        
        n_estados := 3;
        init_pol := '1';
        mem := (0 => 1,
                1 => 5,
                2 => 1,
                others => 0);
        
        REG_DIRECCIONES_I <= x"0000_0003";
        p_wait(C_CLK_SLOW_P);
        -- Configurar
        p_wr_data(REG_CONTROL_I, REG_WR_DATA_I, REG_WR_DATA_VALID_I, REG_N_ADDR_I, REG_INIT_POL_I, ACCESO_CONTROL_I, mem, n_estados, init_pol, '0');
        -- Aplicar
        REG_CONTROL_I       <= C_APPLY_CFG;
        ACCESO_CONTROL_I    <= '1', '0' after 1.001*C_CLK_SLOW_P;
        p_wait(30*C_CLK_SLOW_P);
        -- Apagar el primero
        REG_DIRECCIONES_I <= x"0000_0001";
        p_wait(C_CLK_SLOW_P);
        REG_CONTROL_I       <= C_OFF;
        ACCESO_CONTROL_I    <= '1', '0' after 1.001*C_CLK_SLOW_P;
        p_wait(15*C_CLK_SLOW_P);
        -- Apagar el segundo
        REG_DIRECCIONES_I <= x"0000_0002";
        p_wait(C_CLK_SLOW_P);
        REG_CONTROL_I       <= C_OFF;
        ACCESO_CONTROL_I    <= '1', '0' after 1.001*C_CLK_SLOW_P;
        p_wait(15*C_CLK_SLOW_P);
        
        ------------------------------
        -- Reset
        ------------------------------
        p_wait(10*C_CLK_SLOW_P);

        state <= "RESET   ";
        p_reset(RST_I, REG_DIRECCIONES_I, REG_CONTROL_I, REG_WR_DATA_I, REG_WR_DATA_VALID_I, REG_N_ADDR_I, REG_INIT_POL_I, ACCESO_CONTROL_I, PWM_TOP_I);
        p_wait(10*C_CLK_SLOW_P);

        ------------------------------
        -- End
        ------------------------------
        state <= "END SIM ";
        p_wait(10*C_CLK_SLOW_P);

        assert FALSE report "*** End simulation ***" severity failure;

    end process P_STIM;


end architecture beh;