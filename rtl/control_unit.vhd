-- Módulo: control unit
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 20.11.2026
--  NOTE : Esta versión requiere que existan 5 pulsos del reloj lento entre el final de una configuración
--  NOTE :      (REG_CONTROL = 0x0000_0000) y el siguiente comando si se genera el módulo de comprobación
--  NOTE :      de configuraciones (WR_CHECK). Ver readme.md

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
entity control_unit is
    generic (
        G_DEBUG         : boolean   := false;
        G_RST_POL       : std_logic := '1';
        G_REG_WIDTH     : natural   := 32;              -- Ancho de los registros
        G_PWM_N         : natural   := 32;              -- Número de módulos
        G_MAX_STATE_N   : unsigned  := x"01FF_FFFF";    -- Valor máximo de un estado
        G_MAX_STATE_L2  : natural   := 25;              -- Longitud del vector de datos
        G_MEM_DEPTH_N   : natural   := 128;             -- Profundidad de la memoria por puerto
        G_MEM_DEPTH_L2  : natural   := 7;               -- Longitud del vector de direcciones por puerto
        G_MAX_SUM_N     : unsigned  := x"FFFF_FFFF";    -- Suma máxima de todos los estados
        G_MAX_SUM_L2    : natural   := 32;              -- Longitud del vector de la suma de estados
        G_CHECK_CFG_ERR : boolean   := true             -- Módulo de checkeo de configuración
    );
    port (
        CLK_FAST_I          : in std_logic;
        CLK_SLOW_I          : in std_logic;
        RST_I               : in std_logic;
        -- Registros
        -- NOTE : WR_DATA_VALID tiene que ser un pulso de reloj rápido
        REG_DIRECCIONES_I   : in std_logic_vector((G_REG_WIDTH - 1) downto 0);  -- Selección de cada módulo
        REG_CONTROL_I       : in std_logic_vector((G_REG_WIDTH - 1) downto 0);  -- Operación: [0]: Escribir configuración, [1]: Aplicar configuración, [2]: Apagar, [3]: Shutdown
        REG_WR_DATA_I       : in std_logic_vector((G_REG_WIDTH - 1) downto 0);  -- Valor de cada estado de la configuración
        REG_WR_DATA_VALID_I : in std_logic_vector((G_REG_WIDTH - 1) downto 0);  -- Data valid del valor escrito. 1 pulso del reloj rápido
        REG_N_ADDR_I        : in std_logic_vector((G_REG_WIDTH - 1) downto 0);  -- Número de estados de la configuración
        REG_INIT_POL_I      : in std_logic_vector((G_REG_WIDTH - 1) downto 0);  -- Polaridad del primer valor de la configuración
        REG_ERRORES_CFG_O   : out std_logic_vector((G_REG_WIDTH - 1) downto 0); -- Estado de la configuración escrita
        REG_STATUS_01_16_O  : out std_logic_vector((G_REG_WIDTH - 1) downto 0); -- Estado de los módulos 1 - 16
        REG_STATUS_17_32_O  : out std_logic_vector((G_REG_WIDTH - 1) downto 0); -- Estado de los módulos 17 - 32
        REG_ERR_CFG_BLOQ_O  : out std_logic_vector((G_REG_WIDTH - 1) downto 0); -- Estado al intentar hacer CFG_SET durante CFB_BLOQ
        ACCESO_CONTROL_I    : in std_logic;                                     -- Pulso que indica acceso desde la interfaz externa al registro de control
        -- Interfaz con los módulos PWM
        PWM_TOP_I           : in t_pwm_outs;                                    -- Salidas del PWM_TOP
        PWM_TOP_SLOW_O      : out t_pwm_slow_ins;                               -- Entradas lentas al PWM_TOP
        PWM_TOP_FAST_O      : out t_pwm_fast_ins                                -- Entradas rápidas al PWM_TOP
    );
end entity control_unit;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of control_unit is

    -------------------------------------------------
    -- Componentes
    -------------------------------------------------
    component wr_check is
        generic (
            G_DEBUG         : boolean   := false;
            G_RST_POL       : std_logic := '1';
            G_MAX_STATE_N   : unsigned  := x"01FF_FFFF";    -- Valor máximo de un estado
            G_MAX_STATE_L2  : natural   := 25;              -- Longitud del vector de datos
            G_MEM_DEPTH_N   : natural   := 128;             -- Profundidad de la memoria por puerto
            G_MEM_DEPTH_L2  : natural   := 7;               -- Longitud del vector de direcciones por puerto
            G_MAX_SUM_N     : unsigned  := x"FFFF_FFFF";    -- Suma máxima de todos los estados
            G_MAX_SUM_L2    : natural   := 32               -- Longitud del vector de la suma de estados
        );
        port (
            CLK_I       : in std_logic;
            RST_I       : in std_logic;
            EN_WR_I     : in std_logic;                                         -- Enable de escritura
            ADDR_WR_I   : in std_logic_vector((G_MEM_DEPTH_L2 - 1) downto 0);   -- Dirección de escritura (0 to G_MEM_DEPTH_N - 1)
            DATA_WR_I   : in std_logic_vector((G_MAX_STATE_L2 - 1) downto 0);   -- Dato de escritura
            N_ADDR_I    : in std_logic_vector(G_MEM_DEPTH_L2 downto 0);         -- Número de estados
            SET_I       : in std_logic;                                         -- Pulso de confirmación de la configuración
            CHECK_WR_O  : out std_logic;                                        -- Pulso de finalización de comprobación
            CHECK_ERR_O : out std_logic_vector(2 downto 0)                      -- Estado de error
        );
    end component wr_check;

    -------------------------------------------------
    -- Tipos
    -------------------------------------------------
    type t_fsm is (S_IDLE, S_WR_CFG, S_CHECK_CFG, S_SET_CFG, S_OFF, S_SHUTDOWN);
    type t_sync is array (0 to (G_PWM_N - 1)) of std_logic_vector(2 downto 0);

    -------------------------------------------------
    -- Constantes
    -------------------------------------------------
    constant C_0_32b    : std_logic_vector(31 downto 0) := (others => '0');

    -------------------------------------------------
    -- Señales
    -------------------------------------------------
    -- Registros
    signal r_direcciones    : std_logic_vector((G_REG_WIDTH - 1) downto 0);
    signal r_control        : std_logic_vector((G_REG_WIDTH - 1) downto 0);
    signal r_wr_data        : std_logic_vector((G_REG_WIDTH - 1) downto 0);
    signal r_wr_data_valid  : std_logic;
    signal r_n_addr         : std_logic_vector((G_REG_WIDTH - 1) downto 0);
    signal r_init_pol       : std_logic;
    signal r_errores_cfg    : std_logic_vector((G_REG_WIDTH - 1) downto 0) := (others => '0');
    signal r_status_01_16   : std_logic_vector((G_REG_WIDTH - 1) downto 0) := (others => '0');
    signal r_status_17_32   : std_logic_vector((G_REG_WIDTH - 1) downto 0) := (others => '0');
    signal r_err_cfg_bloq   : std_logic_vector((G_REG_WIDTH - 1) downto 0) := (others => '0');

    -- Control
    signal r_addr_wr        : std_logic_vector((G_MEM_DEPTH_L2 - 1) downto 0);
    signal r_set            : std_logic;
    signal s_check_wr       : std_logic;
    signal s_check_err      : std_logic_vector(2 downto 0);
    signal r_state          : t_fsm;
    signal r_state_d1       : t_fsm;
    signal s_control_pulso  : std_logic_vector((G_REG_WIDTH - 1) downto 0);
    signal s_end_cfg_pulso  : std_logic;

    -- Cambio de reloj
    signal r_slow_cfg_rdy       : std_logic_vector((G_PWM_N - 1) downto 0);
    signal r_slow_cfg_set       : std_logic_vector((G_PWM_N - 1) downto 0);
    signal s_fast_cfg_rdy       : std_logic_vector((G_PWM_N - 1) downto 0);
    signal s_fast_cfg_set       : std_logic_vector((G_PWM_N - 1) downto 0);
    signal r_cfg_rdy_toggle     : std_logic_vector((G_PWM_N - 1) downto 0);
    signal r_cfg_set_toggle     : std_logic_vector((G_PWM_N - 1) downto 0);
    signal r_cfg_rdy_sync       : t_sync;
    signal r_cfg_set_sync       : t_sync;

    -- Errores adicionales
    signal r_err_wr_interrupt   : std_logic;

    -- Reset de WR_CHECK
    signal s_reset_wr_check     : std_logic;

    -- Atributos
    attribute MAX_FANOUT : integer;
    attribute MAX_FANOUT of r_state         : signal is 32;
    attribute MAX_FANOUT of r_wr_data       : signal is 16;
    attribute MAX_FANOUT of r_addr_wr       : signal is 16;
    attribute MAX_FANOUT of r_n_addr        : signal is 16;

    -------------------------------------------------
    -- ILA
    -------------------------------------------------
    attribute MARK_DEBUG : string;
    attribute MARK_DEBUG of r_state             : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of r_set               : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of s_check_wr          : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of s_fast_cfg_rdy      : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of s_fast_cfg_set      : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of s_control_pulso     : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of s_end_cfg_pulso     : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of s_reset_wr_check    : signal is boolean'image(G_DEBUG);

begin

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    gen_wr_check : if G_CHECK_CFG_ERR = true generate
        wr_check_i : component wr_check
            generic map (
                G_DEBUG         => G_DEBUG,
                G_RST_POL       => G_RST_POL,
                G_MAX_STATE_N   => G_MAX_STATE_N,
                G_MAX_STATE_L2  => G_MAX_STATE_L2,
                G_MEM_DEPTH_N   => G_MEM_DEPTH_N,
                G_MEM_DEPTH_L2  => G_MEM_DEPTH_L2,
                G_MAX_SUM_N     => G_MAX_SUM_N,
                G_MAX_SUM_L2    => G_MAX_SUM_L2
            )
            port map (
                CLK_I       => CLK_SLOW_I,
                RST_I       => s_reset_wr_check,
                EN_WR_I     => r_wr_data_valid,
                ADDR_WR_I   => r_addr_wr,
                DATA_WR_I   => r_wr_data((G_MAX_STATE_L2 - 1) downto 0),
                N_ADDR_I    => r_n_addr(G_MEM_DEPTH_L2 downto 0),
                SET_I       => r_set,
                CHECK_WR_O  => s_check_wr,
                CHECK_ERR_O => s_check_err
            );
    end generate gen_wr_check;

    gen_no_wr_check : if G_CHECK_CFG_ERR = false generate
        s_check_wr  <= '0';
        s_check_err <= (others => '0');
    end generate gen_no_wr_check;

    -------------------------------------------------
    -- Combinacionales
    -------------------------------------------------
    -- Registros de status
    REG_ERRORES_CFG_O   <= r_errores_cfg;
    REG_STATUS_01_16_O  <= r_status_01_16;
    REG_STATUS_17_32_O  <= r_status_17_32;
    REG_ERR_CFG_BLOQ_O  <= r_err_cfg_bloq;

    -- Control
    s_control_pulso <= REG_CONTROL_I when (ACCESO_CONTROL_I = '1') else (others => '0');
    s_end_cfg_pulso <= '1' when (REG_CONTROL_I(0) = '0') and (r_control(0) = '1') else '0';

    -- Reset de WR_CHECK
    s_reset_wr_check <= G_RST_POL when (RST_I = G_RST_POL) or (s_control_pulso = C_WR_CFG) else (not G_RST_POL);

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- Registros lentos
    P_REG_WR : process (CLK_SLOW_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            -- Entradas
            r_direcciones   <= (others => '0');
            r_control       <= (others => '0');
            r_wr_data       <= (others => '0');
            r_wr_data_valid <= '0';
            r_n_addr        <= (others => '0');
            r_init_pol      <= '0';
        elsif rising_edge(CLK_SLOW_I) then
            -- Entradas
            r_direcciones   <= REG_DIRECCIONES_I;
            r_control       <= REG_CONTROL_I;
            r_wr_data       <= REG_WR_DATA_I;
            r_wr_data_valid <= REG_WR_DATA_VALID_I(0);
            r_n_addr        <= REG_N_ADDR_I;
            r_init_pol      <= REG_INIT_POL_I(0);
            -- Autolimpiado data valid
            -- NOTE : Requiere también el autolimpiado desde la interfaz AXI
            if (r_wr_data_valid /= '0') then
                r_wr_data_valid <= '0';
            end if;
        end if;
    end process P_REG_WR;


    -- Registros rápidos
    P_REG_RD : process (CLK_FAST_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            -- Entradas desde PWM_TOP
            for i in 0 to (G_PWM_N - 1) loop
                PWM_TOP_FAST_O(i).cfg_rdy   <= '0';
                PWM_TOP_FAST_O(i).cfg_set   <= '0';
            end loop;
            -- Salidas
            r_errores_cfg   <= (others => '0');
            r_status_01_16  <= (others => '0');
            r_status_17_32  <= (others => '0');
        elsif rising_edge(CLK_FAST_I) then
            -- Entradas desde PWM_TOP
            for i in 0 to (G_PWM_N - 1) loop
                PWM_TOP_FAST_O(i).cfg_rdy   <= s_fast_cfg_rdy(i);
                PWM_TOP_FAST_O(i).cfg_set   <= s_fast_cfg_set(i);
            end loop;
            -- Salidas
            r_errores_cfg((s_check_err'high + 1) downto 0)  <= r_err_wr_interrupt & s_check_err;
            for i in 0 to 15 loop
                r_status_01_16((2*i + 1) downto (2*i))  <= PWM_TOP_I(i).status;
            end loop;
            for i in 16 to (G_PWM_N - 1) loop
                r_status_17_32((2*(i - 16) + 1) downto (2*(i - 16)))    <= PWM_TOP_I(i).status;
            end loop;
        end if;
    end process P_REG_RD;


    -- Cambios de reloj de CFG_RDY Y CFG_SET
    P_CLK_IN : process (CLK_SLOW_I, RST_I)
    begin
        if (RST_I = C_RST_POL) then
            for i in 0 to (G_PWM_N - 1) loop
                r_cfg_rdy_toggle(i) <= '0';
                r_cfg_set_toggle(i) <= '0';
            end loop;
        elsif rising_edge(CLK_SLOW_I) then
            for i in 0 to (G_PWM_N - 1) loop
                if (r_slow_cfg_rdy(i) = '1') then
                    r_cfg_rdy_toggle(i) <= not r_cfg_rdy_toggle(i);
                end if; 
                if (r_slow_cfg_set(i) = '1') then
                    r_cfg_set_toggle(i) <= not r_cfg_set_toggle(i);
                end if; 
            end loop;
        end if;
    end process P_CLK_IN;

    P_CLK_OUT : process (CLK_FAST_I, RST_I)
    begin
        if (RST_I = C_RST_POL) then
            for i in 0 to (G_PWM_N - 1) loop
                r_cfg_rdy_sync(i) <= "000";
                r_cfg_set_sync(i) <= "000";
            end loop;
        elsif rising_edge(CLK_FAST_I) then
            for i in 0 to (G_PWM_N - 1) loop
                r_cfg_rdy_sync(i) <= r_cfg_rdy_sync(i)(1 downto 0) & r_cfg_rdy_toggle(i);
                r_cfg_set_sync(i) <= r_cfg_set_sync(i)(1 downto 0) & r_cfg_set_toggle(i);
            end loop;
        end if;
    end process P_CLK_OUT;

    gen_rdy_set : for i in 0 to (G_PWM_N - 1) generate
    begin
        s_fast_cfg_rdy(i) <= r_cfg_rdy_sync(i)(2) xor r_cfg_rdy_sync(i)(1);
        s_fast_cfg_set(i) <= r_cfg_set_sync(i)(2) xor r_cfg_set_sync(i)(1);
    end generate gen_rdy_set;


    -- Máquina de estados
    P_FSM : process (CLK_SLOW_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_state         <= S_IDLE;
            r_state_d1      <= S_IDLE;
            r_addr_wr       <= (others => '0');
            r_set           <= '0';
            r_slow_cfg_rdy  <= (others => '0');
            r_slow_cfg_set  <= (others => '0');
            r_err_cfg_bloq  <= (others => '0');
            r_err_wr_interrupt  <= '0';
            for i in 0 to (G_PWM_N - 1) loop
                PWM_TOP_SLOW_O(i).rst        <= G_RST_POL;
                PWM_TOP_SLOW_O(i).en         <= '0';
                PWM_TOP_SLOW_O(i).en_wr      <= '0';
                PWM_TOP_SLOW_O(i).addr_wr    <= (others => '0');
                PWM_TOP_SLOW_O(i).data_wr    <= (others => '0');
                PWM_TOP_SLOW_O(i).n_addr     <= (others => '0');
                PWM_TOP_SLOW_O(i).init_pol   <= '0';
            end loop;
        elsif rising_edge(CLK_SLOW_I) then
            r_state_d1  <= r_state;

            if (r_state /= r_state_d1) and (r_state_d1 = S_WR_CFG) then
                for i in 0 to (G_PWM_N - 1) loop
                    PWM_TOP_SLOW_O(i).en_wr <= '0';
                end loop;
            end if;

            case r_state is

                -- Estado de reposo
                when S_IDLE =>
                    r_addr_wr       <= (others => '0');
                    r_slow_cfg_rdy  <= (others => '0');
                    r_slow_cfg_set  <= (others => '0');
                    for i in 0 to (G_PWM_N - 1) loop
                        PWM_TOP_SLOW_O(i).rst   <= not G_RST_POL;
                    end loop;

                    case s_control_pulso is
                        when C_WR_CFG =>
                            -- Habilitar módulos
                            for i in 0 to (G_PWM_N - 1) loop
                                if (r_direcciones(i) = '1') then
                                    PWM_TOP_SLOW_O(i).en <= '1';
                                end if;
                            end loop;
                            r_err_wr_interrupt  <= '0';
                            r_state     <= S_WR_CFG;
                        when C_APPLY_CFG =>
                            r_state <= S_SET_CFG;
                        when C_OFF =>
                            r_state <= S_OFF;
                        when C_SHUTDOWN =>
                            r_state <= S_SHUTDOWN;
                        when others =>
                            r_state <= S_IDLE;
                    end case;

                -- Escribe una configuración
                when S_WR_CFG =>
                    -- Contador de direcciones
                    if (r_wr_data_valid = '1') then
                        if (unsigned(r_addr_wr) < (G_MEM_DEPTH_N - 1)) then
                            r_addr_wr <= std_logic_vector(unsigned(r_addr_wr) + 1);
                        else
                            r_addr_wr <= (others => '0');
                        end if;
                    end if;
                    -- Escribir datos (si no está bloqueada)
                    for i in 0 to (G_PWM_N - 1) loop
                        if (PWM_TOP_I(i).cfg_bloq = '0') then
                            if (r_direcciones(i) = '1') then
                                PWM_TOP_SLOW_O(i).en_wr     <= r_wr_data_valid;
                                PWM_TOP_SLOW_O(i).addr_wr   <= r_addr_wr;
                                PWM_TOP_SLOW_O(i).data_wr   <= r_wr_data((G_MAX_STATE_L2 - 1) downto 0);
                                PWM_TOP_SLOW_O(i).n_addr    <= r_n_addr(G_MEM_DEPTH_L2 downto 0);
                                PWM_TOP_SLOW_O(i).init_pol  <= r_init_pol;
                            end if;
                        end if;
                    end loop;
                    -- Avanzar
                    if (s_end_cfg_pulso = '1') then
                        if (G_CHECK_CFG_ERR = true) then
                            r_set   <= '1';
                            r_state <= S_CHECK_CFG;
                        else
                            for i in 0 to (G_PWM_N - 1) loop
                                if (r_direcciones(i) = '1') then
                                    r_slow_cfg_rdy(i) <= '1';
                                end if;
                            end loop;
                            r_state     <= S_IDLE;
                        end if;
                    end if;
                    -- Interrupción de la escritura
                    if (s_control_pulso /= C_0_32b) then
                        r_err_wr_interrupt <= '1';
                    end if;

                -- Verifica la configuración escrita y levanta el cfg_rdy
                when S_CHECK_CFG =>
                    r_set <= '0';
                    if (s_check_wr = '1') then
                        if (s_check_err = "000") then
                            for i in 0 to (G_PWM_N - 1) loop
                                if (r_direcciones(i) = '1') then
                                    r_slow_cfg_rdy(i) <= '1';
                                end if;
                            end loop;
                        end if;
                        r_state     <= S_IDLE;
                    end if;

                -- Aplicar nueva configuración
                when S_SET_CFG =>
                    for i in 0 to (G_PWM_N - 1) loop
                        if (r_direcciones(i) = '1') then
                            r_slow_cfg_rdy(i) <= '0';
                            if (r_errores_cfg = C_0_32b) then
                                if (PWM_TOP_I(i).cfg_bloq = '0') then
                                    r_slow_cfg_set(i)   <= '1';
                                    r_err_cfg_bloq(i)   <= '0';
                                else
                                    r_err_cfg_bloq(i)   <= '1';
                                end if;
                            end if;
                        end if;
                    end loop;
                    r_state <= S_IDLE;

                -- Apagar ordenadamente
                when S_OFF =>
                    for i in 0 to (G_PWM_N - 1) loop
                        if (r_direcciones(i) = '1') then
                            PWM_TOP_SLOW_O(i).en <= '0';
                        end if;
                    end loop;
                    r_state <= S_IDLE;

                -- Apagar todos los módulos inmediatamente
                when S_SHUTDOWN =>
                    for i in 0 to (G_PWM_N - 1) loop
                        PWM_TOP_SLOW_O(i).rst       <= G_RST_POL;
                        PWM_TOP_SLOW_O(i).en        <= '0';
                        PWM_TOP_SLOW_O(i).en_wr     <= '0';
                        PWM_TOP_SLOW_O(i).addr_wr   <= (others => '0');
                        PWM_TOP_SLOW_O(i).data_wr   <= (others => '0');
                        PWM_TOP_SLOW_O(i).n_addr    <= (others => '0');
                        PWM_TOP_SLOW_O(i).init_pol  <= '0';
                    end loop;
                    r_state <= S_IDLE;

                when others =>
                    r_state <= S_IDLE;

            end case;
        end if;
    end process P_FSM;

end architecture beh;