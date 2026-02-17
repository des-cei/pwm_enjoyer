-- Módulo: contador_32_bits
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 01.02.2026

-----------------------------------------------------------
-- Librerías
-----------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-----------------------------------------------------------
-- Entidad
-----------------------------------------------------------
entity contador_32_bits is
    generic (
        G_RST_POL   : std_logic := '1'
    );
    port (
        CLK_I       : in std_logic;
        RST_I       : in std_logic;
        ON_OFF_I    : in std_logic_vector(2 downto 0);      -- Señal de control de inicio y final del contador.
        CNT_O       : out std_logic_vector(31 downto 0);
        OVERFLOW_O  : out std_logic_vector(3 downto 0)
    );
end entity contador_32_bits;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of contador_32_bits is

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
    -- Entradas registradas
    signal r_on_trig        : std_logic;
    signal r_on_trig_d1     : std_logic;
    signal r_off_trig       : std_logic;
    signal r_off_trig_d1    : std_logic;

    -- Contador
    signal r_cnt        : unsigned(31 downto 0);
    signal r_overflow   : unsigned(3 downto 0);
    signal r_active     : std_logic;

    -------------------------------------------------
    -- ILA
    -------------------------------------------------
    attribute MARK_DEBUG : string;
    attribute MARK_DEBUG of r_on_trig   : signal is "true";
    attribute MARK_DEBUG of r_off_trig  : signal is "true";
    attribute MARK_DEBUG of r_cnt       : signal is "true";
    attribute MARK_DEBUG of r_overflow  : signal is "true";
    attribute MARK_DEBUG of r_active    : signal is "true";

begin

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Combinacionales
    -------------------------------------------------
    -- On / Off signals
    r_on_trig   <= '1' when (ON_OFF_I = "011") else '0';
    r_off_trig  <= '1' when (ON_OFF_I = "000") or (ON_OFF_I = "100") else '0';

    -- Salidas
    CNT_O       <= std_logic_vector(r_cnt);
    OVERFLOW_O  <= std_logic_vector(r_overflow);

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- Registro de entradas
    P_REG_IN : process (CLK_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_on_trig_d1    <= '0';
            r_off_trig_d1   <= '0';
        elsif rising_edge(CLK_I) then
            r_on_trig_d1    <= r_on_trig;
            r_off_trig_d1   <= r_off_trig;
        end if;
    end process P_REG_IN;

    -- Contador
    P_CNT : process (CLK_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_cnt       <= (others => '0');
            r_overflow  <= (others => '0');
            r_active    <= '0';
        elsif rising_edge(CLK_I) then
            -- Inicio
            if ((r_on_trig = '1') and (r_on_trig_d1 = '0')) then
                r_cnt       <= (others => '0');
                r_overflow  <= (others => '0');
                r_active    <= '1';
            -- Stop
            elsif ((r_off_trig = '1') and (r_off_trig_d1 = '0')) then
                r_active    <= '0';
            end if;
            -- Contador
            if (r_active = '1') then
                if (r_cnt < x"FFFF_FFFF") then
                    r_cnt <= r_cnt + 1;
                else
                    r_cnt <= (others => '0');
                    if (r_overflow < "1111") then
                        r_overflow <= r_overflow + 1;
                    else
                        r_overflow <= (others => '0');
                    end if;
                end if;
            end if;
        end if;
    end process P_CNT;


end architecture beh;