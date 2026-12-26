-- Módulo: pwm_counter
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 19.09.2026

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
entity pwm_counter is
    generic (
        G_RST_POL       : std_logic := '1';
        G_MAX_STATE_L2  : natural := 25     -- Tamaño del vector de número de pulsos de un estado
    );
    port (
        CLK_I       : in std_logic;
        RST_I       : in std_logic;
        EN_I        : in std_logic;                                         -- Enable                                        
        VAL_I       : in std_logic_vector((G_MAX_STATE_L2 - 1) downto 0);   -- Estado actual
        INIT_I      : in std_logic;                                         -- Polaridad del primer estado
        IS_INIT_I   : in std_logic;                                         -- Indicador de primer estado
        PWM_O       : out std_logic
    );
end entity pwm_counter;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of pwm_counter is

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
    constant C_CEROS    : std_logic_vector((VAL_I'length - 1) downto 0) := (others => '0');
    constant C_UNOS     : std_logic_vector((VAL_I'length - 1) downto 0) := (others => '1'); -- NOTE (1)

    -------------------------------------------------
    -- Señales
    -------------------------------------------------
    -- Entradas y salidas
    signal r_pwm        : std_logic;

    -- Contador
    signal r_cnt    : unsigned((VAL_I'length - 1) downto 0) := (others => '0');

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
    -- n/a

    -------------------------------------------------
    -- Combinacionales
    -------------------------------------------------
    -- Salidas
    PWM_O <= r_pwm;

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    P_CNT : process (CLK_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_cnt <= (others => '0');
        elsif rising_edge(CLK_I) then
            if (EN_I = '1') then
                -- if (VAL_I /= C_CEROS) then -- NOTE (1)
                if (VAL_I /= C_UNOS) then
                    -- if (r_cnt < (unsigned(VAL_I) - 1)) then -- NOTE (1)
                    if (r_cnt /= unsigned(VAL_I)) then
                        r_cnt <= r_cnt + 1;
                    else
                        r_cnt <= (others => '0');
                    end if;
                else
                    r_cnt <= (others => '0');
                end if;
            else
                r_cnt <= (others => '0');
            end if;
        end if;
    end process P_CNT;


    P_PWM : process (CLK_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_pwm <= '0';
        elsif rising_edge(CLK_I) then
            if (EN_I = '1') then
                -- if (VAL_I /= C_CEROS) then -- NOTE (1)
                if (VAL_I /= C_UNOS) then
                    -- Primer valor de la configuración
                    if (IS_INIT_I = '1') then
                        r_pwm <= INIT_I;
                    -- Resto de estados
                    elsif (r_cnt = unsigned(C_CEROS)) then
                        r_pwm <= not r_pwm;
                    end if;
                else
                    r_pwm <= '0';
                end if;
            else
                r_pwm <= '0';
            end if;                
        end if;
    end process P_PWM;

end architecture beh;