-- Módulo: status_leds_16 test bench
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 23.12.2026

-----------------------------------------------------------
-- Librerías
-----------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;

-----------------------------------------------------------
-- Entidad
-----------------------------------------------------------
entity status_leds_16_tb is
end entity status_leds_16_tb;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of status_leds_16_tb is

    -------------------------------------------------
    -- Componentes
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Señales
    -------------------------------------------------
    -- Simulación
    signal state        : string(1 to 8); 

    -- Port map
    signal REG_STATUS_I : std_logic_vector(31 downto 0);
    signal SWITCHES_I   : std_logic_vector(1 downto 0);
    signal LEDS_O       : std_logic_vector(3 downto 0);

    -------------------------------------------------
    -- Funciones y procedimientos
    -------------------------------------------------
    -- n/a         
            
begin

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    status_leds_16_i : entity work.status_leds_16
        generic map (
            G_DEBUG         => false
        )
        port map (
            REG_STATUS_I    => REG_STATUS_I,
            SWITCHES_I      => SWITCHES_I,
            LEDS_O          => LEDS_O
        );

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Estímulos
    -------------------------------------------------
    -- Estímulos
    P_STIM : process
    begin

        ------------------------------
        -- Init
        ------------------------------
        assert FALSE report "*** Start simulation ***" severity note;

        state <= "INIT    ";
        wait for 5 us;

        ------------------------------
        -- Cambios
        ------------------------------
        REG_STATUS_I    <= x"C0F0_FCFF";

        SWITCHES_I      <= "00";
        wait for 20 us;
        SWITCHES_I      <= "01";
        wait for 20 us;
        SWITCHES_I      <= "10";
        wait for 20 us;
        SWITCHES_I      <= "11";
        wait for 20 us;

        REG_STATUS_I    <= x"FFFC_F0C0";

        SWITCHES_I      <= "00";
        wait for 20 us;
        SWITCHES_I      <= "01";
        wait for 20 us;
        SWITCHES_I      <= "10";
        wait for 20 us;
        SWITCHES_I      <= "11";
        wait for 20 us;

        REG_STATUS_I    <= x"AAAA_0000";

        SWITCHES_I      <= "00";
        wait for 20 us;
        SWITCHES_I      <= "01";
        wait for 20 us;
        SWITCHES_I      <= "10";
        wait for 20 us;
        SWITCHES_I      <= "11";
        wait for 20 us;

        REG_STATUS_I    <= x"0000_5555";

        SWITCHES_I      <= "00";
        wait for 20 us;
        SWITCHES_I      <= "01";
        wait for 20 us;
        SWITCHES_I      <= "10";
        wait for 20 us;
        SWITCHES_I      <= "11";
        wait for 20 us;

        ------------------------------
        -- End
        ------------------------------
        state <= "END SIM ";
        wait for 5 us;

        assert FALSE report "*** End simulation ***" severity failure;

    end process P_STIM;


end architecture beh;