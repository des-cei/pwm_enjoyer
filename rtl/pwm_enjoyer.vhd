-- Módulo: pwm_enjoyer
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 27.11.2026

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
entity pwm_enjoyer is
    generic (
        G_DEBUG		    : boolean	:= false;			-- Depuración
        G_RST_POL       : std_logic := '1';             -- Valor activo del reset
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
        REG_DIRECCIONES_I   : in std_logic_vector((G_REG_WIDTH - 1) downto 0);  -- Selección de cada módulo
        REG_CONTROL_I       : in std_logic_vector((G_REG_WIDTH - 1) downto 0);  -- Operación:
        REG_WR_DATA_I       : in std_logic_vector((G_REG_WIDTH - 1) downto 0);  -- Valor de cada estado de la configuración
        REG_WR_DATA_VALID_I : in std_logic_vector((G_REG_WIDTH - 1) downto 0);  -- Data valid del valor escrito. 1 pulso del reloj rápido
        REG_N_ADDR_I        : in std_logic_vector((G_REG_WIDTH - 1) downto 0);  -- Número de estados de la configuración
        REG_INIT_POL_I      : in std_logic_vector((G_REG_WIDTH - 1) downto 0);  -- Polaridad del primer valor de la configuración
        REG_ERRORES_CFG_O   : out std_logic_vector((G_REG_WIDTH - 1) downto 0); -- Estado de la configuración escrita
        REG_STATUS_01_16_O  : out std_logic_vector((G_REG_WIDTH - 1) downto 0); -- Estado de los módulos 1 - 16
        REG_STATUS_17_32_O  : out std_logic_vector((G_REG_WIDTH - 1) downto 0); -- Estado de los módulos 17 - 32
        REG_ERR_CFG_BLOQ_O  : out std_logic_vector((G_REG_WIDTH - 1) downto 0); -- Estado al intentar hacer CFG_SET durante CFB_BLOQ
        ACCESO_CONTROL_I    : in std_logic;                                     -- Pulso que indica acceso desde la interfaz externa al registro de control
        -- PWM
        PWM_O               : out std_logic_vector((G_PWM_N - 1) downto 0)      -- Salidas PWM
    );
end entity pwm_enjoyer;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture str of pwm_enjoyer is

    -------------------------------------------------
    -- Componentes
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Tipos
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Constantes
    -------------------------------------------------
    constant C_0_32b : std_logic_vector(31 downto 0) := (others => '0');

    -------------------------------------------------
    -- Señales
    -------------------------------------------------
    signal s_pwm_top_inputs_fast    : t_pwm_fast_ins;
    signal s_pwm_top_inputs_slow    : t_pwm_slow_ins;
    signal s_pwm_top_outputs        : t_pwm_outs;

    signal s_reg_errores_cfg    : std_logic_vector((G_REG_WIDTH - 1) downto 0);
    signal s_reg_status_01_16   : std_logic_vector((G_REG_WIDTH - 1) downto 0);
    signal s_reg_status_17_32   : std_logic_vector((G_REG_WIDTH - 1) downto 0);
    signal s_reg_err_cfg_bloq   : std_logic_vector((G_REG_WIDTH - 1) downto 0);

    -------------------------------------------------
    -- ILA
    -------------------------------------------------
    attribute MARK_DEBUG : string;
    attribute MARK_DEBUG of REG_DIRECCIONES_I   : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of REG_CONTROL_I      	: signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of REG_WR_DATA_I       : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of REG_WR_DATA_VALID_I : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of REG_N_ADDR_I        : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of REG_INIT_POL_I      : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of REG_ERRORES_CFG_O   : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of REG_STATUS_01_16_O  : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of REG_STATUS_17_32_O  : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of REG_ERR_CFG_BLOQ_O  : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of ACCESO_CONTROL_I    : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of PWM_O               : signal is boolean'image(G_DEBUG);

begin

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    -- Unidad de control
    control_unit_i : entity work.control_unit
        generic map (
            G_DEBUG         => G_DEBUG,
            G_RST_POL       => G_RST_POL,    
            G_REG_WIDTH     => G_REG_WIDTH,     -- Ancho de los registros
            G_PWM_N         => G_PWM_N,         -- Número de módulos
            G_MAX_STATE_N   => G_MAX_STATE_N,   -- Valor máximo de un estado
            G_MAX_STATE_L2  => G_MAX_STATE_L2,  -- Longitud del vector de datos
            G_MEM_DEPTH_N   => G_MEM_DEPTH_N,   -- Profundidad de la memoria por puerto
            G_MEM_DEPTH_L2  => G_MEM_DEPTH_L2,  -- Longitud del vector de direcciones por puerto
            G_MAX_SUM_N     => G_MAX_SUM_N,     -- Suma máxima de todos los estados
            G_MAX_SUM_L2    => G_MAX_SUM_L2,    -- Longitud del vector de la suma de estados
            G_CHECK_CFG_ERR => G_CHECK_CFG_ERR  -- Módulo de checkeo de configuración
        )
        port map (
            CLK_FAST_I          => CLK_FAST_I,
            CLK_SLOW_I          => CLK_SLOW_I,
            RST_I               => RST_I,
            REG_DIRECCIONES_I   => REG_DIRECCIONES_I,       -- Selección de cada módulo
            REG_CONTROL_I       => REG_CONTROL_I,           -- Operación: [0]: Escribir configuración, [1]: Aplicar configuración, [2]: Apagar, [3]: Shutdown
            REG_WR_DATA_I       => REG_WR_DATA_I,           -- Valor de cada estado de la configuración
            REG_WR_DATA_VALID_I => REG_WR_DATA_VALID_I,     -- Data valid del valor escrito. 1 pulso del reloj rápido
            REG_N_ADDR_I        => REG_N_ADDR_I,            -- Número de estados de la configuración
            REG_INIT_POL_I      => REG_INIT_POL_I,          -- Polaridad del primer valor de la configuración
            REG_ERRORES_CFG_O   => s_reg_errores_cfg ,      -- Estado de la configuración escrita
            REG_STATUS_01_16_O  => s_reg_status_01_16,      -- Estado de los módulos 1 - 16
            REG_STATUS_17_32_O  => s_reg_status_17_32,      -- Estado de los módulos 17 - 32
            REG_ERR_CFG_BLOQ_O  => s_reg_err_cfg_bloq,      -- Estado al intentar hacer CFG_SET durante CFB_BLOQ
            ACCESO_CONTROL_I    => ACCESO_CONTROL_I,        -- Pulso que indica acceso desde la interfaz externa al registro de control
            PWM_TOP_I           => s_pwm_top_outputs,       -- Salidas del PWM_TOP
            PWM_TOP_SLOW_O      => s_pwm_top_inputs_slow,   -- Entradas lentas al PWM_TOP
            PWM_TOP_FAST_O      => s_pwm_top_inputs_fast    -- Entradas rápidas al PWM_TOP
        );

    -- Módulos PWM
    gen_pwm_top_i : for i in 0 to (G_PWM_N - 1) generate
    begin
        pwm_i : entity work.pwm_top
            generic map (
                G_RST_POL       => G_RST_POL,  
                G_MAX_STATE_L2  => G_MAX_STATE_L2,  -- Longitud del vector de datos
                G_MEM_DEPTH_N   => G_MEM_DEPTH_N,   -- Profundidad de la memoria por puerto
                G_MEM_DEPTH_L2  => G_MEM_DEPTH_L2,  -- Longitud del vector de direcciones por puerto
                G_MAX_SUM_L2    => G_MAX_SUM_L2     -- Longitud del vector de la suma de estados
            )
            port map (
                CLK_WR_I    => CLK_SLOW_I,                          -- Reloj de escritura (lento)
                CLK_RD_I    => CLK_FAST_I,                          -- Reloj de lectura (rápido)
                RST_I       => s_pwm_top_inputs_slow(i).rst,        -- Reset general
                EN_I        => s_pwm_top_inputs_slow(i).en,         -- Enable general
                EN_WR_I     => s_pwm_top_inputs_slow(i).en_wr,      -- Enable de escritura
                ADDR_WR_I   => s_pwm_top_inputs_slow(i).addr_wr,    -- Dirección de escritura (0 to G_MEM_DEPTH_N - 1)
                DATA_WR_I   => s_pwm_top_inputs_slow(i).data_wr,    -- Dato de escritura
                N_ADDR_I    => s_pwm_top_inputs_slow(i).n_addr,     -- Número de estados
                INIT_POL_I  => s_pwm_top_inputs_slow(i).init_pol,   -- Polaridad del primer estado
                CFG_RDY_I   => s_pwm_top_inputs_fast(i).cfg_rdy,    -- Indicador de configuración preparada
                CFG_SET_I   => s_pwm_top_inputs_fast(i).cfg_set,    -- Petición de cambio de configuración
                STATUS_O    => s_pwm_top_outputs(i).status,         -- Estado de la configuración: "00": Desactivado, "01": Activo; "10": Finalizando
                CFG_BLOQ_O  => s_pwm_top_outputs(i).cfg_bloq,       -- Señal de protección de sobreescritura
                PWM_O       => s_pwm_top_outputs(i).pwm             -- Tren de pulsos PWM
            );
    end generate gen_pwm_top_i;

    -------------------------------------------------
    -- Combinacionales
    -------------------------------------------------
    -- Salidas PWM
    gen_pwm_i : for i in 0 to (G_PWM_N - 1) generate
    begin
        PWM_O(i) <= s_pwm_top_outputs(i).pwm;
    end generate gen_pwm_i;

    -- Registros de salida
    REG_ERRORES_CFG_O   <= s_reg_errores_cfg;
    REG_STATUS_01_16_O  <= s_reg_status_01_16;
    REG_STATUS_17_32_O  <= s_reg_status_17_32;
    REG_ERR_CFG_BLOQ_O  <= s_reg_err_cfg_bloq;
    
    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- n/a

end architecture str;