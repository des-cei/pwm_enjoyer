-- Módulo: status_leds_16
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 17.12.2026

-----------------------------------------------------------
-- Librerías
-----------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-----------------------------------------------------------
-- Entidad
-----------------------------------------------------------
entity status_leds_16 is
    generic (
        G_DEBUG		    : boolean	:= false
    );
    port (
        REG_STATUS_I    : in std_logic_vector(31 downto 0);
        SWITCHES_I      : in std_logic_vector(1 downto 0);
        LEDS_O          : out std_logic_vector(3 downto 0)
    );
end entity status_leds_16;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of status_leds_16 is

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
    -- n/a

    -------------------------------------------------
    -- ILA
    -------------------------------------------------
    attribute MARK_DEBUG : string;
    attribute MARK_DEBUG of SWITCHES_I  : signal is boolean'image(G_DEBUG);
    attribute MARK_DEBUG of LEDS_O      : signal is boolean'image(G_DEBUG);

begin

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Combinacionales
    -------------------------------------------------
    LEDS_O(0) <=    (REG_STATUS_I(0) or REG_STATUS_I(1))    when (SWITCHES_I = "00") else
                    (REG_STATUS_I(8) or REG_STATUS_I(9))    when (SWITCHES_I = "01") else 
                    (REG_STATUS_I(16) or REG_STATUS_I(17))  when (SWITCHES_I = "10") else  
                    (REG_STATUS_I(24) or REG_STATUS_I(25))  when (SWITCHES_I = "11") else
                    '0'; 
    LEDS_O(1) <=    (REG_STATUS_I(2) or REG_STATUS_I(3))    when (SWITCHES_I = "00") else
                    (REG_STATUS_I(10) or REG_STATUS_I(11))  when (SWITCHES_I = "01") else 
                    (REG_STATUS_I(18) or REG_STATUS_I(19))  when (SWITCHES_I = "10") else  
                    (REG_STATUS_I(26) or REG_STATUS_I(27))  when (SWITCHES_I = "11") else
                    '0'; 
    LEDS_O(2) <=    (REG_STATUS_I(4) or REG_STATUS_I(5))    when (SWITCHES_I = "00") else
                    (REG_STATUS_I(12) or REG_STATUS_I(13))  when (SWITCHES_I = "01") else 
                    (REG_STATUS_I(20) or REG_STATUS_I(21))  when (SWITCHES_I = "10") else  
                    (REG_STATUS_I(28) or REG_STATUS_I(29))  when (SWITCHES_I = "11") else
                    '0'; 
    LEDS_O(3) <=    (REG_STATUS_I(6) or REG_STATUS_I(7))    when (SWITCHES_I = "00") else
                    (REG_STATUS_I(14) or REG_STATUS_I(15))  when (SWITCHES_I = "01") else 
                    (REG_STATUS_I(22) or REG_STATUS_I(23))  when (SWITCHES_I = "10") else  
                    (REG_STATUS_I(30) or REG_STATUS_I(31))  when (SWITCHES_I = "11") else
                    '0'; 

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- n/a

end architecture beh;