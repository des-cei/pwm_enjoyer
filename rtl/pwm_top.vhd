-- Módulo: pwm_top
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 11.11.2026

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
entity pwm_top is
    generic (
        G_RST_POL       : std_logic := '1';
        G_MAX_STATE_L2  : natural := 25;    -- Longitud del vector de datos
        G_MEM_DEPTH_N   : natural := 128;   -- Profundidad de la memoria por puerto
        G_MEM_DEPTH_L2  : natural := 7;     -- Longitud del vector de direcciones por puerto
        G_MAX_SUM_L2    : natural := 32     -- Longitud del vector de la suma de estados
    );
    port (
        CLK_WR_I    : in std_logic;                                         -- Reloj de escritura (lento)
        CLK_RD_I    : in std_logic;                                         -- Reloj de lectura (rápido)
        RST_I       : in std_logic;                                         -- Reset general
        EN_I        : in std_logic;                                         -- Enable general
        -- Configuración
        EN_WR_I     : in std_logic;                                         -- Enable de escritura
        ADDR_WR_I   : in std_logic_vector((G_MEM_DEPTH_L2 - 1) downto 0);   -- Dirección de escritura (0 to G_MEM_DEPTH_N - 1)
        DATA_WR_I   : in std_logic_vector((G_MAX_STATE_L2 - 1) downto 0);   -- Dato de escritura
        N_ADDR_I    : in std_logic_vector(G_MEM_DEPTH_L2 downto 0);         -- Número de estados
        INIT_POL_I  : in std_logic;                                         -- Polaridad del primer estado
        -- Pulsos de activación
        CFG_RDY_I   : in std_logic;                                         -- Indicador de configuración preparada
        CFG_SET_I   : in std_logic;                                         -- Petición de cambio de configuración
        -- Estado
        STATUS_O    : out std_logic_vector(1 downto 0);                     -- Estado de la configuración: "00": Desactivado, "01": Activo; "10": Finalizando
        CFG_BLOQ_O  : out std_logic;                                        -- Señal de protección de sobreescritura
        -- Salida
        PWM_O       : out std_logic                                         -- Tren de pulsos PWM
    );
end entity pwm_top;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture str of pwm_top is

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
    -- n/a

    -------------------------------------------------
    -- Señales
    -------------------------------------------------
    -- Interconexiones
    signal s_en_mem         : std_logic;
    signal s_en_cnt         : std_logic;
    signal s_addr_rd        : std_logic_vector((G_MEM_DEPTH_L2 - 1) downto 0);
    signal s_next           : std_logic;
    signal s_init           : std_logic;
    signal s_sel_port_wr    : std_logic;
    signal s_init_pol       : std_logic;
    signal s_is_init        : std_logic;
    signal s_val            : std_logic_vector((G_MAX_STATE_L2 - 1) downto 0);

    -- Reset de relojes
    signal r_rst_d0 : std_logic;
    signal r_rst_d1 : std_logic;

    -------------------------------------------------
    -- ILA
    -------------------------------------------------
    -- n/a

begin

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    -- Máquina de estados
    pwm_fsm_i : entity work.pwm_fsm
        generic map (
            G_RST_POL       => G_RST_POL,
            G_MEM_DEPTH_L2  => G_MEM_DEPTH_L2
        )
        port map (
            CLK_I           => CLK_RD_I,
            RST_I           => r_rst_d1,
            EN_I            => EN_I,
            CFG_RDY_I       => CFG_RDY_I,
            CFG_SET_I       => CFG_SET_I,
            N_ADDR_I        => N_ADDR_I,
            INIT_POL_I      => INIT_POL_I,
            ADDR_RD_I       => s_addr_rd,
            NEXT_I          => s_next,
            EN_MEM_O        => s_en_mem,
            EN_CNT_O        => s_en_cnt,
            INIT_O          => s_init,
            SEL_PORT_WR_O   => s_sel_port_wr,
            INIT_POL_O      => s_init_pol,
            IS_INIT_O       => s_is_init,
            STATUS_O        => STATUS_O,
            CFG_BLOQ_O      => CFG_BLOQ_O
        );

    -- Memoria de gestión de ADDR_RD
    next_rd_addr_i : entity work.next_rd_addr
        generic map (
            G_RST_POL       => G_RST_POL,
            G_MAX_STATE_L2  => G_MAX_STATE_L2,
            G_MEM_DEPTH_N   => G_MEM_DEPTH_N,
            G_MEM_DEPTH_L2  => G_MEM_DEPTH_L2,
            G_MAX_SUM_L2    => G_MAX_SUM_L2 
        )
        port map (
            CLK_WR_I        => CLK_WR_I,
            CLK_RD_I        => CLK_RD_I,
            RST_I           => r_rst_d1,
            EN_I            => s_en_mem,
            EN_WR_I         => EN_WR_I,
            ADDR_WR_I       => ADDR_WR_I,
            DATA_WR_I       => DATA_WR_I,
            CFG_RDY_I       => CFG_RDY_I,
            INIT_I          => s_init,
            SEL_PORT_WR_I   => s_sel_port_wr,
            NEXT_O          => s_next,
            ADDR_RD_O       => s_addr_rd
        );

    -- Memoria principal
    pwm_bram_ctrlr_i : entity work.pwm_bram_ctrlr
        generic map (
            G_RST_POL       => G_RST_POL,
            G_MAX_STATE_L2  => G_MAX_STATE_L2,
            G_MEM_DEPTH_N   => G_MEM_DEPTH_N,
            G_MEM_DEPTH_L2  => G_MEM_DEPTH_L2
        )
        port map (
            CLK_WR_I        => CLK_WR_I,
            CLK_RD_I        => CLK_RD_I,
            RST_I           => r_rst_d1,
            EN_I            => s_en_mem,
            EN_WR_I         => EN_WR_I,
            ADDR_WR_I       => ADDR_WR_I,
            DATA_WR_I       => DATA_WR_I,
            SEL_PORT_WR_I   => s_sel_port_wr,
            ADDR_RD_I       => s_addr_rd,
            VAL_O           => s_val
        );

    -- Generador del PWM
    pwm_counter_i : entity work.pwm_counter
        generic map (
            G_RST_POL       => G_RST_POL,
            G_MAX_STATE_L2  => G_MAX_STATE_L2
        )
        port map (
            CLK_I       => CLK_RD_I,
            RST_I       => r_rst_d1,
            EN_I        => s_en_cnt,
            VAL_I       => s_val,
            INIT_I      => s_init_pol,
            IS_INIT_I   => s_is_init,
            PWM_O       => PWM_O
        );

    -------------------------------------------------
    -- Combinacionales
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- Registro de resets
    P_RST : process (CLK_RD_I)
    begin
        if rising_edge(CLK_RD_I) then
            r_rst_d0    <= RST_I;
            r_rst_d1    <= r_rst_d0;
        end if;
    end process P_RST;

end architecture str;