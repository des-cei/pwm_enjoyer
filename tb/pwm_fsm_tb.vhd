-- Módulo: pwm_fsm test bench
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 10.11.2026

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
entity pwm_fsm_tb is
end entity pwm_fsm_tb;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of pwm_fsm_tb is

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
    signal CLK_WR_I         : std_logic;                                      
    signal CLK_RD_I         : std_logic;                                      
    signal RST_I            : std_logic;
    signal EN_I             : std_logic;                                      
    signal EN_WR_I          : std_logic;                                      
    signal ADDR_WR_I        : std_logic_vector((C_MEM_DEPTH_L2 - 1) downto 0);
    signal DATA_WR_I        : std_logic_vector((C_MAX_STATE_L2 - 1) downto 0);
    signal N_ADDR_I         : std_logic_vector(C_MEM_DEPTH_L2 downto 0);
    signal INIT_POL_I       : std_logic;
    signal CFG_RDY_I        : std_logic;
    signal CFG_SET_I        : std_logic;
    signal INIT_POL_O       : std_logic;
    signal IS_INIT_O        : std_logic;                  
    signal STATUS_O         : std_logic_vector(1 downto 0);
    signal CFG_BLOQ_O       : std_logic;

    signal s_en             : std_logic;                  
    signal s_init           : std_logic;                  
    signal s_sel_port_wr    : std_logic;                  
    signal s_next           : std_logic;                                     
    signal s_addr_rd        : std_logic_vector((C_MEM_DEPTH_L2 - 1) downto 0);

    -------------------------------------------------
    -- Funciones y procedimientos
    -------------------------------------------------
    -- Wait
    procedure p_wait (
        constant period : in time
    ) is
    begin
        wait for 0.99*period;
        wait until rising_edge(CLK_RD_I);
    end procedure p_wait;

    -- Reset
    procedure p_reset (
        signal rst      : out std_logic;
        signal en       : out std_logic;
        signal en_wr    : out std_logic;
        signal addr_wr  : out std_logic_vector;
        signal data_wr  : out std_logic_vector;
        signal n_addr   : out std_logic_vector;
        signal init_pol : out std_logic;
        signal cfg_rdy  : out std_logic;
        signal cfg_set  : out std_logic
    ) is
    begin
        rst         <= C_RST_POL;
        en          <= '0';
        en_wr       <= '0';
        addr_wr     <= (others => '0');
        data_wr     <= (others => '0');
        n_addr      <= (others => '0');
        init_pol    <= '0';
        cfg_rdy     <= '0';
        cfg_set     <= '0';
        p_wait(C_CLK_P);
        rst         <= not C_RST_POL;
    end procedure p_reset;            
            
begin

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    pwm_fsm_i : entity work.pwm_fsm
        generic map (
            G_RST_POL       => C_RST_POL,
            G_MEM_DEPTH_L2  => C_MEM_DEPTH_L2     -- Longitud del vector de direcciones por puerto
        )
        port map (
            CLK_I           => CLK_RD_I,        
            RST_I           => RST_I,        
            EN_I            => EN_I,         
            CFG_RDY_I       => CFG_RDY_I,    
            CFG_SET_I       => CFG_SET_I,    
            N_ADDR_I        => N_ADDR_I,
            INIT_POL_I      => INIT_POL_I,
            ADDR_RD_I       => s_addr_rd,    
            NEXT_I          => s_next,       
            EN_MEM_O        => s_en,         
            INIT_O          => s_init,       
            SEL_PORT_WR_O   => s_sel_port_wr,
            INIT_POL_O      => INIT_POL_O,
            IS_INIT_O       => IS_INIT_O,    
            STATUS_O        => STATUS_O,
            CFG_BLOQ_O      => CFG_BLOQ_O
        );

    next_rd_addr_i : entity work.next_rd_addr
        generic map (
            G_RST_POL       => C_RST_POL,
            G_MAX_STATE_L2  => C_MAX_STATE_L2,  -- Longitud del vector de datos
            G_MEM_DEPTH_N   => C_MEM_DEPTH_N,   -- Profundidad de la memoria por puerto
            G_MEM_DEPTH_L2  => C_MEM_DEPTH_L2,  -- Longitud del vector de direcciones por puerto
            G_MAX_SUM_L2    => C_MAX_SUM_L2     -- Longitud del vector de la suma de estados
        )
        port map (
            CLK_WR_I        => CLK_WR_I,
            CLK_RD_I        => CLK_RD_I,
            RST_I           => RST_I,
            EN_I            => s_en,
            EN_WR_I         => EN_WR_I,
            ADDR_WR_I       => ADDR_WR_I,
            DATA_WR_I       => DATA_WR_I,
            INIT_I          => s_init,
            SEL_PORT_WR_I   => s_sel_port_wr,
            NEXT_O          => s_next,
            ADDR_RD_O       => s_addr_rd
        );

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- Reloj
    P_CLK : process
    begin
        CLK_RD_I <= '0';
        CLK_WR_I <= '0';
        wait for C_CLK_P/2;
        CLK_RD_I <= '1';
        CLK_WR_I <= '1';
        wait for C_CLK_P/2;
    end process;

    -------------------------------------------------
    -- Estímulos
    -------------------------------------------------
    -- Estímulos y escritura de estados
    P_WR : process
        variable mem        : t_mem := (others => 0);
        variable n_estados  : integer := 0;
    begin

        ------------------------------
        -- Init
        ------------------------------
        assert FALSE report "*** Start simulation ***" severity note;

        state <= "INIT    ";
        p_reset(RST_I, EN_I, EN_WR_I, ADDR_WR_I, DATA_WR_I, N_ADDR_I, INIT_POL_I, CFG_RDY_I, CFG_SET_I);
        p_wait(5*C_CLK_P);

        EN_I <= '1';

        ------------------------------
        -- Config 1 : 1-4-2-1-3
        ------------------------------
        p_wait(10*C_CLK_P);

        state <= "CONFIG 1";

        n_estados := 5;
        mem := (0 => 1,
                1 => 4,
                2 => 2,
                3 => 1,
                4 => 3,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        ADDR_WR_I   <= (others => '0');
        DATA_WR_I   <= (others => '0');
        N_ADDR_I    <= f_int_2_slv(n_estados, N_ADDR_I'length);
        INIT_POL_I  <= '1';
        CFG_RDY_I   <= '1';
        CFG_SET_I   <= '1';
        p_wait(C_CLK_P);
        CFG_RDY_I   <= '0';
        CFG_SET_I   <= '0';

        ------------------------------
        -- Config 2 : 1-1-6-1
        ------------------------------
        p_wait(50*C_CLK_P);

        state <= "CONFIG 2";

        n_estados := 4;
        mem := (0 => 1,
                1 => 1,
                2 => 6,
                3 => 1,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        ADDR_WR_I   <= (others => '0');
        DATA_WR_I   <= (others => '0');
        N_ADDR_I    <= f_int_2_slv(n_estados, N_ADDR_I'length);
        INIT_POL_I  <= '1';
        CFG_RDY_I   <= '1';
        CFG_SET_I   <= '1';
        p_wait(C_CLK_P);
        CFG_RDY_I   <= '0';
        CFG_SET_I   <= '0';

        ------------------------------
        -- Config 3 : 5-1-3
        ------------------------------
        p_wait(30*C_CLK_P);

        state <= "CONFIG 3";

        n_estados := 3;
        mem := (0 => 5,
                1 => 1,
                2 => 3,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        ADDR_WR_I   <= (others => '0');
        DATA_WR_I   <= (others => '0');
        N_ADDR_I    <= f_int_2_slv(n_estados, N_ADDR_I'length);
        INIT_POL_I  <= '0';
        CFG_RDY_I   <= '1';
        CFG_SET_I   <= '1';
        p_wait(C_CLK_P);
        CFG_RDY_I   <= '0';
        CFG_SET_I   <= '0';

        ------------------------------
        -- Config 4 : 1-6
        ------------------------------
        p_wait(40*C_CLK_P);

        state <= "CONFIG 4";

        n_estados := 2;
        mem := (0 => 1,
                1 => 6,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        ADDR_WR_I   <= (others => '0');
        DATA_WR_I   <= (others => '0');
        N_ADDR_I    <= f_int_2_slv(n_estados, N_ADDR_I'length);
        INIT_POL_I  <= '0';
        CFG_RDY_I   <= '1';
        CFG_SET_I   <= '1';
        p_wait(C_CLK_P);
        CFG_RDY_I   <= '0';
        CFG_SET_I   <= '0';

        ------------------------------
        -- Disenable
        ------------------------------
        p_wait(40*C_CLK_P);

        state <= "DISENABL";

        EN_I <= '0';

        ------------------------------
        -- Config 5 : 3-2-1
        ------------------------------
        p_wait(30*C_CLK_P);
        EN_I <= '1';
        p_wait(C_CLK_P);

        state <= "CONFIG 5";

        n_estados := 3;
        mem := (0 => 3,
                1 => 2,
                2 => 1,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        ADDR_WR_I   <= (others => '0');
        DATA_WR_I   <= (others => '0');
        N_ADDR_I    <= f_int_2_slv(n_estados, N_ADDR_I'length);
        INIT_POL_I  <= '1';
        CFG_RDY_I   <= '1';
        CFG_SET_I   <= '1';
        p_wait(C_CLK_P);
        CFG_RDY_I   <= '0';
        CFG_SET_I   <= '0';

        ------------------------------
        -- Config 6 : 1-1
        ------------------------------
        p_wait(40*C_CLK_P);

        state <= "CONFIG 6";

        n_estados := 2;
        mem := (0 => 1,
                1 => 1,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        ADDR_WR_I   <= (others => '0');
        DATA_WR_I   <= (others => '0');
        N_ADDR_I    <= f_int_2_slv(n_estados, N_ADDR_I'length);
        INIT_POL_I  <= '1';
        CFG_RDY_I   <= '1';
        CFG_SET_I   <= '1';
        p_wait(C_CLK_P);
        CFG_RDY_I   <= '0';
        CFG_SET_I   <= '0';

        ------------------------------
        -- Disenable
        ------------------------------
        p_wait(40*C_CLK_P);

        state <= "DISENABL";

        EN_I <= '0';

        ------------------------------
        -- Config 7 : 1-7-1
        ------------------------------
        p_wait(30*C_CLK_P);
        EN_I <= '1';
        p_wait(C_CLK_P);

        state <= "CONFIG 7";

        n_estados := 3;
        mem := (0 => 1,
                1 => 7,
                2 => 1,
                others => 0);

        for i in 0 to (n_estados - 1) loop
            EN_WR_I     <= '1';
            ADDR_WR_I   <= f_int_2_slv(i, ADDR_WR_I'length);
            DATA_WR_I   <= f_int_2_slv(mem(i), DATA_WR_I'length);
            p_wait(C_CLK_P);
        end loop;
        EN_WR_I     <= '0';
        ADDR_WR_I   <= (others => '0');
        DATA_WR_I   <= (others => '0');
        N_ADDR_I    <= f_int_2_slv(n_estados, N_ADDR_I'length);
        INIT_POL_I  <= '1';
        CFG_RDY_I   <= '1';
        CFG_SET_I   <= '1';
        p_wait(C_CLK_P);
        CFG_RDY_I   <= '0';
        CFG_SET_I   <= '0';

        ------------------------------
        -- Reset
        ------------------------------
        p_wait(40*C_CLK_P);

        state <= "RESET   ";
        p_reset(RST_I, EN_I, EN_WR_I, ADDR_WR_I, DATA_WR_I, N_ADDR_I, INIT_POL_I, CFG_RDY_I, CFG_SET_I);
        p_wait(10*C_CLK_P);

        ------------------------------
        -- End
        ------------------------------
        state <= "END SIM ";
        p_wait(10*C_CLK_P);

        assert FALSE report "*** End simulation ***" severity failure;

    end process P_WR;

end architecture beh;