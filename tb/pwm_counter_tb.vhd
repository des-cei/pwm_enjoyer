-- Módulo: pwm_counter test bench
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
entity pwm_counter_tb is
end entity pwm_counter_tb;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of pwm_counter_tb is

    -------------------------------------------------
    -- Componentes
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Señales
    -------------------------------------------------
    -- Simulación
    constant C_CLK_P    : time := (10**9/C_SYS_CLK_HZ) * 1 ns;
    signal state        : string(1 to 8); 

    -- Port map
    signal CLK_I        : std_logic;
    signal RST_I        : std_logic;
    signal EN_I         : std_logic;                                      
    signal VAL_I        : std_logic_vector((C_MAX_STATE_L2 - 1) downto 0);
    signal INIT_I       : std_logic;
    signal IS_INIT_I    : std_logic;
    signal PWM_O        : std_logic;

    -------------------------------------------------
    -- Funciones y procedimientos
    -------------------------------------------------
    -- Wait
    procedure p_wait (
        constant period : in time
    ) is
    begin
        wait for 0.99*period;
        wait until rising_edge(CLK_I);
    end procedure p_wait;

    -- Reset
    procedure p_reset (
        signal rst      : out std_logic;  
        signal en       : out std_logic;  
        signal val      : out std_logic_vector;  
        signal init     : out std_logic;  
        signal is_init  : out std_logic
    ) is
    begin
        rst     <= C_RST_POL;
        en      <= '0';
        val     <= (others => '0');
        init    <= '0';
        is_init <= '0';
        p_wait(C_CLK_P);
        rst     <= not C_RST_POL;
    end procedure p_reset;

begin

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    pwm_counter_i : entity work.pwm_counter
        generic map (
            G_RST_POL       => C_RST_POL,
            G_MAX_STATE_L2  => C_MAX_STATE_L2
        )
        port map (
            CLK_I       => CLK_I,
            RST_I       => RST_I,
            EN_I        => EN_I,
            VAL_I       => VAL_I,
            INIT_I      => INIT_I,
            IS_INIT_I   => IS_INIT_I,
            PWM_O       => PWM_O
        );

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- Reloj
    P_CLK : process
    begin
        CLK_I <= '0';
        wait for C_CLK_P/2;
        CLK_I <= '1';
        wait for C_CLK_P/2;
    end process;

    -------------------------------------------------
    -- Estímulos
    -------------------------------------------------
    P_STIM : process
        variable v_estado : integer := 0;
    begin

        ------------------------------
        -- Init
        ------------------------------
        assert FALSE report "*** Start simulation ***" severity note;

        state <= "RESET   ";
        p_reset(RST_I, EN_I, VAL_I, INIT_I, IS_INIT_I);
        p_wait(10*C_CLK_P);

        ------------------------------
        -- Enable
        ------------------------------
        state <= "ENABLE  ";
        EN_I <= '1';
        p_wait(10*C_CLK_P);

        ------------------------------
        -- 1a Config : 111 0 11
        ------------------------------
        state <= "1.CONFIG";

        for i in 0 to 3 loop
            -- Estado 1
            v_estado    := 3;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            INIT_I      <= '1';
            IS_INIT_I   <= '1';
            p_wait(v_estado*C_CLK_P);
            -- Estado 2
            v_estado    := 1;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
            -- Estado 3
            v_estado    := 2;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
        end loop;

        ------------------------------
        -- 2a Config : 11111 0 1 00
        ------------------------------
        state <= "2.CONFIG";

        for i in 0 to 4 loop
            -- Estado 1
            v_estado    := 5;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            INIT_I      <= '1';
            IS_INIT_I   <= '1';
            p_wait(v_estado*C_CLK_P);
            -- Estado 2
            v_estado    := 1;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
            -- Estado 3
            v_estado    := 1;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
            -- Estado 4
            v_estado    := 2;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
        end loop;

        ------------------------------
        -- Disable
        ------------------------------
        state <= "DISENABL";
        EN_I <= '0';
        p_wait(10*C_CLK_P);

        ------------------------------
        -- Enable
        ------------------------------
        state <= "ENABLE  ";
        EN_I <= '1';
        p_wait(C_CLK_P);

        ------------------------------
        -- 3a Config : 111 0 11
        ------------------------------
        state <= "3.CONFIG";

        for i in 0 to 3 loop
            -- Estado 1
            v_estado    := 3;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            INIT_I      <= '1';
            IS_INIT_I   <= '1';
            p_wait(v_estado*C_CLK_P);
            -- Estado 2
            v_estado    := 1;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
            -- Estado 3
            v_estado    := 2;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
        end loop;

        ------------------------------
        -- 4a Config : 00000 1 0 11
        ------------------------------
        state <= "4.CONFIG";

        for i in 0 to 4 loop
            -- Estado 1
            v_estado    := 5;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            INIT_I      <= '0';
            IS_INIT_I   <= '1';
            p_wait(v_estado*C_CLK_P);
            -- Estado 2
            v_estado    := 1;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
            -- Estado 3
            v_estado    := 1;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
            -- Estado 4
            v_estado    := 2;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
        end loop;

        ------------------------------
        -- Disable
        ------------------------------
        state <= "DISENABL";
        EN_I <= '0';
        p_wait(10*C_CLK_P);

        ------------------------------
        -- Enable
        ------------------------------
        state <= "ENABLE  ";
        EN_I <= '1';
        p_wait(2*C_CLK_P);

        ------------------------------
        -- 5a Config : 000 1 0 111
        ------------------------------
        state <= "5.CONFIG";

        for i in 0 to 3 loop
            -- Estado 1
            v_estado    := 3;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            INIT_I      <= '0';
            IS_INIT_I   <= '1';
            p_wait(v_estado*C_CLK_P);
            -- Estado 2
            v_estado    := 1;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
            -- Estado 3
            v_estado    := 1;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
            -- Estado 4
            v_estado    := 3;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
        end loop;

        ------------------------------
        -- 6a Config : 00 11 00
        ------------------------------
        state <= "6.CONFIG";

        for i in 0 to 4 loop
            -- Estado 1
            v_estado    := 2;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            INIT_I      <= '0';
            IS_INIT_I   <= '1';
            p_wait(v_estado*C_CLK_P);
            -- Estado 2
            v_estado    := 2;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
            -- Estado 3
            v_estado    := 2;
            VAL_I       <= f_int_2_slv(v_estado, VAL_I'length);
            IS_INIT_I   <= '0';
            p_wait(v_estado*C_CLK_P);
        end loop;

        ------------------------------
        -- Reset
        ------------------------------
        state <= "RESET   ";
        p_reset(RST_I, EN_I, VAL_I, INIT_I, IS_INIT_I);
        p_wait(10*C_CLK_P);

        ------------------------------
        -- End
        ------------------------------
        state <= "END SIM ";
        p_wait(10*C_CLK_P);

        assert FALSE report "*** End simulation ***" severity failure;

    end process P_STIM;    

end architecture beh;