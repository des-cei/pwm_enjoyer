-- Módulo: bram_dualport test bench
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 12.10.2026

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
entity bram_dualport_tb is
end entity bram_dualport_tb;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of bram_dualport_tb is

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
    signal CLK_A        : std_logic;
    signal RST_A        : std_logic;
    signal EN_A         : std_logic;                                      
    signal WE_A         : std_logic;                                      
    signal ADDR_A       : std_logic_vector((C_MEM_DEPTH_L2 - 1) downto 0);
    signal DIN_A        : std_logic_vector((C_MAX_STATE_L2 - 1) downto 0);
    signal DOUT_A       : std_logic_vector((C_MAX_STATE_L2 - 1) downto 0);
    signal CLK_B        : std_logic;
    signal RST_B        : std_logic;
    signal EN_B         : std_logic;                                      
    signal WE_B         : std_logic;                                      
    signal ADDR_B       : std_logic_vector((C_MEM_DEPTH_L2 - 1) downto 0);
    signal DIN_B        : std_logic_vector((C_MAX_STATE_L2 - 1) downto 0);
    signal DOUT_B       : std_logic_vector((C_MAX_STATE_L2 - 1) downto 0);

    -------------------------------------------------
    -- Funciones y procedimientos
    -------------------------------------------------
    -- Wait
    procedure p_wait (
        constant period : in time
    ) is
    begin
        wait for 0.99*period;
        wait until rising_edge(CLK_A);
    end procedure p_wait;

    -- Reset
    procedure p_reset (
        signal rst_a    : out std_logic;
        signal rst_b    : out std_logic;
        signal en_a     : out std_logic;
        signal en_b     : out std_logic;
        signal we_a     : out std_logic;
        signal we_b     : out std_logic;
        signal addr_a   : out std_logic_vector;
        signal addr_b   : out std_logic_vector;
        signal din_a    : out std_logic_vector;
        signal din_b    : out std_logic_vector
    ) is
    begin
        rst_a   <= C_RST_POL;
        rst_b   <= C_RST_POL;
        en_a    <= '0';
        en_b    <= '0';
        we_a    <= '0';
        we_b    <= '0';
        addr_a  <= (others => '0');
        addr_b  <= (others => '0');
        din_a   <= (others => '0');
        din_b   <= (others => '0');
        p_wait(C_CLK_P);
        rst_a   <= not C_RST_POL;
        rst_b   <= not C_RST_POL;
    end procedure p_reset;

begin

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    bram_dualport_i : entity work.bram_dualport
        generic map (
            C_DATA_WIDTH => C_MAX_STATE_L2, -- Data width (in bits)
            C_ADDR_WIDTH => C_MEM_DEPTH_L2, -- Address width (in bits)
            C_MEM_DEPTH  => C_MEM_DEPTH_N,  -- Memory depth (# positions)
            C_MEM_MODE   => "LOW_LATENCY"   -- Memory performance configuration mode ("HIGH_PERFORMANCE", "LOW_LATENCY")
        )
        port map (
            clk_a  => CLK_A,
            rst_a  => RST_A,
            en_a   => EN_A,
            we_a   => WE_A,
            addr_a => ADDR_A,
            din_a  => DIN_A,
            dout_a => DOUT_A,
            clk_b  => CLK_B,
            rst_b  => RST_B,
            en_b   => EN_B,
            we_b   => WE_B,
            addr_b => ADDR_B,
            din_b  => DIN_B,
            dout_b => DOUT_B
        );

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- Reloj
    P_CLK : process
    begin
        CLK_A <= '0';
        CLK_B <= '0';
        wait for C_CLK_P/2;
        CLK_A <= '1';
        CLK_B <= '1';
        wait for C_CLK_P/2;
    end process;

    -------------------------------------------------
    -- Estímulos
    -------------------------------------------------
    P_STIM : process
        variable mem        : t_mem := (others => 0);
        variable n_estados  : integer := 0;
        variable n_ciclos   : integer := 0;
    begin

        ------------------------------
        -- Init
        ------------------------------
        assert FALSE report "*** Start simulation ***" severity note;

        state <= "RESET   ";
        p_reset(RST_A, RST_B, EN_A, EN_B, WE_A, WE_B, ADDR_A, ADDR_B, DIN_A, DIN_B);
        p_wait(10*C_CLK_P);

        ------------------------------
        -- Set config : 1-4-2-1-3
        ------------------------------
        state <= "SET CONF";
        n_estados := 5;
        mem := (0 => 1,
                1 => 4,
                2 => 2,
                3 => 1,
                4 => 3,
                others => 0);

        -- Escritura
        EN_A <= '1';
        WE_A <= '1';
        for i in 0 to (n_estados - 1) loop
            ADDR_A  <= f_int_2_slv(i, ADDR_A'length);
            DIN_A   <= f_int_2_slv(mem(i), DIN_A'length);
            p_wait(C_CLK_P);
        end loop;

        -- Lectura del mismo puerto
        n_ciclos := 5;
        WE_A <= '0';
        for j in 0 to (n_ciclos - 1) loop
            for i in 0 to (n_estados - 1) loop
                ADDR_A <= f_int_2_slv(i, ADDR_A'length);
                p_wait(mem(i)*C_CLK_P);
            end loop;
        end loop;

        ------------------------------
        -- Reset
        ------------------------------
        state <= "RESET   ";
        p_reset(RST_A, RST_B, EN_A, EN_B, WE_A, WE_B, ADDR_A, ADDR_B, DIN_A, DIN_B);
        p_wait(10*C_CLK_P);

        ------------------------------
        -- End
        ------------------------------
        state <= "END SIM ";
        p_wait(10*C_CLK_P);

        assert FALSE report "*** End simulation ***" severity failure;

    end process P_STIM;    

end architecture beh;