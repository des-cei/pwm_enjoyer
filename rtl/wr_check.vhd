-- Módulo: wr_check
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 19.11.2026
--      Comprueba que la configuración escrita es coherente:
--          DATA_WR en el rango [1, C_MAX_STATE_N]
--          N_ADDR coincide con las direcciones escritas
--          Suma de todos los DATA_WR en el rango [1, C_MAX_SUM_N]
--          NOTE : ADDR_WR no necesita comprobación ya que viene controlado desde CONTROL_UNIT y además
--          NOTE :  el propio tamaño de los registros de PWM_BRAM_CTRLR controla su tamaño.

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
entity wr_check is
    generic (
        G_DEBUG         : boolean   := false;
        G_RST_POL       : std_logic := '1';
        G_MAX_STATE_N   : unsigned := x"01FF_FFFF"; -- Valor máximo de un estado
        G_MAX_STATE_L2  : natural := 25;            -- Longitud del vector de datos
        G_MEM_DEPTH_N   : natural := 128;           -- Profundidad de la memoria por puerto
        G_MEM_DEPTH_L2  : natural := 7;             -- Longitud del vector de direcciones por puerto
        G_MAX_SUM_N     : unsigned := x"FFFF_FFFF"; -- Suma máxima de todos los estados
        G_MAX_SUM_L2    : natural := 32             -- Longitud del vector de la suma de estados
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
        CHECK_ERR_O : out std_logic_vector(2 downto 0)                      -- Estado de error: 
                                                                            --      [0] = 1: DATA_WR fuera de rango
                                                                            --      [1] = 1: Número de direcciones incoherente
                                                                            --      [2] = 1: Suma de estados fuera de rango
    );
end entity wr_check;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of wr_check is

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
    constant C_SUM_DATA_MIN : unsigned(G_MAX_SUM_L2 downto 0) := (1 => '1', others => '0'); -- 2
    constant C_SUM_DATA_MAX : unsigned(G_MAX_SUM_L2 downto 0) := resize(G_MAX_SUM_N, G_MAX_SUM_L2 + 1); -- FFFF_FFFF

    -------------------------------------------------
    -- Señales
    -------------------------------------------------
    -- Salidas
    signal r_check_wr   : std_logic;
    signal r_check_err  : std_logic_vector((CHECK_ERR_O'length - 1) downto 0);

    -- Errores
    signal r_err_data       : std_logic;
    signal r_err_num_addr   : std_logic;
    signal r_err_sum_data   : std_logic;

    -- Control
    signal s_start      : std_logic;
    signal s_stop       : std_logic;
    signal r_init       : std_logic;
    signal r_cnt_addr   : unsigned(G_MEM_DEPTH_L2 downto 0);
    signal r_sum_data   : unsigned(G_MAX_SUM_L2 downto 0);
    
    -- Retardos
    signal r_set        : std_logic;
    signal r_set_d1     : std_logic;
    signal r_en_wr      : std_logic;
    signal s_stop_d1    : std_logic;
    signal s_stop_d2    : std_logic;
    signal r_data_wr    : std_logic_vector((DATA_WR_I'length - 1) downto 0);

    -------------------------------------------------
    -- ILA
    -------------------------------------------------
    attribute MARK_DEBUG : string;
    attribute MARK_DEBUG of EN_WR_I : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of r_en_wr : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of r_init  : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of s_start : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of s_stop  : signal is boolean'image(G_DEBUG);

begin

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Combinacionales
    -------------------------------------------------
    -- Salida
    CHECK_WR_O  <= r_check_wr;
    CHECK_ERR_O <= r_check_err;

    -- Inicio del proceso
    s_start <= '1' when ((r_init = '0') and (EN_WR_I = '1') and (r_en_wr = '0')) else '0';

    -- Final del proceso
    s_stop <= '1' when ((r_init = '1') and (r_set = '1') and (r_set_d1 = '0')) else '0';

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- Retardos
    P_RET : process (CLK_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_set       <= '0';
            r_set_d1    <= '0';
            r_en_wr     <= '0';
            s_stop_d1   <= '0';
            s_stop_d2   <= '0';
            r_data_wr   <= (others => '0');
        elsif rising_edge(CLK_I) then
            r_set       <= SET_I;
            r_set_d1    <= r_set;
            r_en_wr     <= EN_WR_I;
            s_stop_d1   <= s_stop;
            s_stop_d2   <= s_stop_d1;
            r_data_wr   <= DATA_WR_I;
        end if;
    end process P_RET;


    -- Flag de observación
    P_EN : process (CLK_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_init <= '0';
        elsif rising_edge(CLK_I) then
            if (s_start = '1') then
                r_init <= '1';
            elsif (s_stop = '1') then
                r_init <= '0';
            end if;
        end if;
    end process P_EN;


    -- Registro de errores
    P_ERR : process (CLK_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_check_err <= (others => '0');
            r_check_wr  <= '0';
        elsif rising_edge(CLK_I) then
            if (s_start = '1') then
                r_check_err <= (others => '0');
                r_check_wr  <= '0';
            elsif (s_stop_d1 = '1') then
                r_check_err(0)  <= r_err_data;
                r_check_err(1)  <= r_err_num_addr;
                r_check_err(2)  <= r_err_sum_data;
                r_check_wr      <= '1';
            elsif (s_stop_d2 = '1') then
                r_check_wr      <= '0';
            end if;
        end if;
    end process P_ERR;


    -- ERR_DATA: Error en DATA_WR, fuera del rango permitido
    P_ERR_DATA : process (CLK_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_err_data <= '0';
        elsif rising_edge(CLK_I) then
            if (r_init = '1') then
                if ((unsigned(r_data_wr) < 1) or (unsigned(r_data_wr) > G_MAX_STATE_N)) then
                    r_err_data <= '1';
                end if;
            end if;
            -- Reseteo
            if (s_stop_d1 = '1') then
                r_err_data <= '0';
            end if;
        end if;
    end process P_ERR_DATA;


    -- ERR_N_ADDR: Error en N_ADDR, no es coherente con ADDR_WR
    P_ERR_N_ADDR : process (CLK_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_err_num_addr  <= '0';
            r_cnt_addr      <= (others => '0');
        elsif rising_edge(CLK_I) then
            if (r_init = '1') then
                if (r_en_wr = '1') then
                    r_cnt_addr <= r_cnt_addr + 1;
                end if;
                if (r_cnt_addr /= unsigned(N_ADDR_I)) or (to_integer(r_cnt_addr) > G_MEM_DEPTH_N) then
                    r_err_num_addr <= '1';
                else
                    r_err_num_addr <= '0';
                end if;
            end if;
            -- Reseteo
            if (s_stop_d1 = '1') then
                r_err_num_addr <= '0';
                r_cnt_addr      <= (others => '0');
            end if;
        end if;
    end process P_ERR_N_ADDR;


    -- ERR_SUM_DATA: Error en la suma de todos los DATA_WR, fuera del rango permitido
    P_SUM_DATA : process (CLK_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_err_sum_data  <= '0';
            r_sum_data      <= (others => '0');
        elsif rising_edge(CLK_I) then
            if (r_init = '1') then
                if (r_en_wr = '1') then
                    r_sum_data <= resize(unsigned(r_data_wr) + r_sum_data, r_sum_data'length);
                end if;
                if ((r_sum_data < C_SUM_DATA_MIN) or (r_sum_data > C_SUM_DATA_MAX)) then
                    r_err_sum_data <= '1';
                else
                    r_err_sum_data <= '0';
                end if;
            end if;
            -- Reseteo
            if (s_stop_d1 = '1') then
                r_err_sum_data  <= '0';
                r_sum_data      <= (others => '0');
            end if;
        end if;
    end process P_SUM_DATA;

end architecture beh;