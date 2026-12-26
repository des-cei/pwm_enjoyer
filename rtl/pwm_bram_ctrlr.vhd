-- Módulo: pwm_bram_ctrlr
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
entity pwm_bram_ctrlr is
    generic (
        G_RST_POL       : std_logic := '1';
        G_MAX_STATE_L2  : natural := 25;    -- Longitud del vector de datos
        G_MEM_DEPTH_N   : natural := 128;   -- Profundidad de la memoria por puerto
        G_MEM_DEPTH_L2  : natural := 7      -- Longitud del vector de direcciones por puerto
    );
    port (
        CLK_WR_I        : in std_logic;                                         -- Reloj de escritura
        CLK_RD_I        : in std_logic;                                         -- Reloj de lectura
        RST_I           : in std_logic;
        EN_I            : in std_logic;                                         -- Enable general
        EN_WR_I         : in std_logic;                                         -- Enable de escritura                                  
        ADDR_WR_I       : in std_logic_vector((G_MEM_DEPTH_L2 - 1) downto 0);   -- Dirección de escritura (0 to G_MEM_DEPTH_N - 1)
        DATA_WR_I       : in std_logic_vector((G_MAX_STATE_L2 - 1) downto 0);   -- Dato de escritura
        SEL_PORT_WR_I   : in std_logic;                                         -- Selector de puerto de escritura. A = '0', B = '1'
        ADDR_RD_I       : in std_logic_vector((G_MEM_DEPTH_L2 - 1) downto 0);   -- Dirección de lectura (0 to G_MEM_DEPTH_N - 1)
        VAL_O           : out std_logic_vector((G_MAX_STATE_L2 - 1) downto 0)   -- Estado actual
    );
end entity pwm_bram_ctrlr;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of pwm_bram_ctrlr is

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
    -- Control
    signal s_addr_wr    : std_logic_vector(ADDR_WR_I'length downto 0);    -- Dirección de escritura (0 - 255)
    signal s_addr_rd    : std_logic_vector(ADDR_WR_I'length downto 0);    -- Dirección de lectura (0 - 255)

    signal s_data_wr_m1 : std_logic_vector((DATA_WR_I'length - 1) downto 0);

    -------------------------------------------------
    -- ILA
    -------------------------------------------------
    -- n/a

begin

    -- NOTE: Cambios para mejorar timing
    -- NOTE (1): Se registra la resta en el dominio lento para evitar hacer la resta y comparación el dominio rápido.

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    bram_dualport_i : entity work.bram_dualport
        generic map (
            C_DATA_WIDTH => G_MAX_STATE_L2,     -- Data width (in bits)         - x"01FF_FFFF" => 25 bits
            C_ADDR_WIDTH => G_MEM_DEPTH_L2 + 1, -- Address width (in bits)      - 0 - 255 => 8 bits
            C_MEM_DEPTH  => G_MEM_DEPTH_N * 2,  -- Memory depth (# positions)   - 128 posiciones por puerto => 256 posiciones
            C_MEM_MODE   => "LOW_LATENCY"       -- Memory performance configuration mode ("HIGH_PERFORMANCE", "LOW_LATENCY")
        )
        port map (
            -- A: Escritura
            clk_a  => CLK_WR_I,
            rst_a  => RST_I,
            en_a   => EN_I,
            we_a   => EN_WR_I,
            addr_a => s_addr_wr,
            -- din_a  => DATA_WR_I, -- NOTE (1)
            din_a  => s_data_wr_m1,
            dout_a => open,
            -- B: Lectura
            clk_b  => CLK_RD_I,
            rst_b  => RST_I,
            en_b   => EN_I,
            we_b   => '0',
            addr_b => s_addr_rd,
            din_b  => (others => '0'),
            dout_b => VAL_O
        );

    -------------------------------------------------
    -- Combinacionales
    -------------------------------------------------
    -- Direcciones
    s_addr_wr <= ('0' & ADDR_WR_I) when (SEL_PORT_WR_I = '0') else ('1' & ADDR_WR_I);
    s_addr_rd <= ('1' & ADDR_RD_I) when (SEL_PORT_WR_I = '0') else ('0' & ADDR_RD_I);

    -- Datos
    s_data_wr_m1 <= std_logic_vector(unsigned(DATA_WR_I) - 1); -- NOTE (1)

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- n/a

end architecture beh;