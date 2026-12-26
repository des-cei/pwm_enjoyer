-- Módulo: next_rd_addr
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 05.11.2026
--      Genera la secuencia de direcciones de lectura de pwm_bram_ctrlr mediante la generación de un tren de pulsos "NEXT",
--      que replica y optimiza el comportamiento de la teórica señal de fin de cuenta del PWM_COUNTER.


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
entity next_rd_addr is
    generic (
        G_RST_POL       : std_logic := '1';
        G_MAX_STATE_L2  : natural := 25;    -- Longitud del vector de datos
        G_MEM_DEPTH_N   : natural := 128;   -- Profundidad de la memoria por puerto
        G_MEM_DEPTH_L2  : natural := 7;     -- Longitud del vector de direcciones por puerto
        G_MAX_SUM_L2    : natural := 32     -- Longitud del vector de la suma de estados
    );
    port (
        CLK_WR_I        : in std_logic;                                         -- Reloj de escritura
        CLK_RD_I        : in std_logic;                                         -- Reloj de lectura
        RST_I           : in std_logic;
        EN_I            : in std_logic;                                         -- Enable general
        EN_WR_I         : in std_logic;                                         -- Enable de escritura                                  
        ADDR_WR_I       : in std_logic_vector((G_MEM_DEPTH_L2 - 1) downto 0);   -- Dirección de escritura (0 to G_MEM_DEPTH_N - 1)
        DATA_WR_I       : in std_logic_vector((G_MAX_STATE_L2 - 1) downto 0);   -- Dato de escritura
        CFG_RDY_I       : in std_logic;                                         -- Indicador de configuración preparada
        INIT_I          : in std_logic;                                         -- Indicador de inicio del contador
        SEL_PORT_WR_I   : in std_logic;                                         -- Selector de puerto de escritura. A = '0', B = '1'
        NEXT_O          : out std_logic;                                        -- Pulso de cambio de ADDR_RD
        ADDR_RD_O       : out std_logic_vector((G_MEM_DEPTH_L2 - 1) downto 0)   -- Dirección de lectura (0 to G_MEM_DEPTH_N - 1) para el PWM_BRAM_CTRLR
    );
end entity next_rd_addr;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of next_rd_addr is

    -------------------------------------------------
    -- Componentes
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Tipos
    -------------------------------------------------
    subtype t_sum is std_logic_vector((G_MAX_SUM_L2 - 1) downto 0);
    type t_ram is array (0 to 2*G_MEM_DEPTH_N - 1) of t_sum;

    -------------------------------------------------
    -- Constantes
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Señales
    -------------------------------------------------
    -- Bloque de memoria
    signal r_ram    : t_ram := (others => (others => '0'));

    -- Dominio lento
    signal r_en_wr          : std_logic;
    signal r_addr_wr        : std_logic_vector((G_MEM_DEPTH_L2 - 1) downto 0);
    signal r_data_wr        : t_sum;
    signal r_sel_port_wr    : std_logic;   -- SEL_PORT_WR_I retardado 1 ciclo rápido
    signal r_init           : std_logic;   -- INIT_I retardado 1 ciclo rápido
    -- Umbrales de los dos primeros estados de cada banco (cuasi-estáticos, escritos en el dominio lento)
    signal r_f0_a, r_f0_b   : t_sum;
    signal r_f1_a, r_f1_b   : t_sum;
    signal r_first1_a, r_first1_b : std_logic;   -- el primer estado del banco dura 1 ciclo

    -- Dominio rápido
    signal r_addr_rd    : std_logic_vector((G_MEM_DEPTH_L2 - 1) downto 0);
    signal r_a2         : std_logic_vector((G_MEM_DEPTH_L2 - 1) downto 0);   -- r_addr_rd + 2
    signal r_cnt        : unsigned((G_MAX_SUM_L2 - 1) downto 0);
    signal r_cnt0       : std_logic;                                         -- r_cnt = 0 (primer ciclo del periodo)
    signal r_c0i        : std_logic;                                         -- r_cnt0 and r_init
    signal r_w0, r_w1   : t_sum;
    signal q            : std_logic;
    signal s_next       : std_logic;
    signal s_last       : std_logic;
    signal s_first1     : std_logic;
    signal s_w0e, s_w1e : t_sum;
    signal s_f0act, s_f1act : t_sum;
    signal s_eq0, s_eq1 : std_logic;
    signal s_g          : std_logic;
    signal s_cnt_rst    : std_logic;
    signal s_cnt0_next  : std_logic;

    signal r_n_est_a_m1 : unsigned((G_MEM_DEPTH_L2 - 1) downto 0);
    signal r_n_est_b_m1 : unsigned((G_MEM_DEPTH_L2 - 1) downto 0);

    signal r_cfg_rdy_toggle : std_logic;
    signal r_cfg_rdy_sync   : std_logic_vector(2 downto 0);
    signal r_cfg_rdy_slow   : std_logic;

    -- Atributos
    attribute max_fanout : integer;
    attribute max_fanout of r_addr_rd : signal is 16;


    -------------------------------------------------
    -- ILA
    -------------------------------------------------
    -- n/a

begin

    -- NOTE: Cambios para mejorar timing
    -- NOTE (1): Se registra la resta en el dominio lento para evitar hacer la resta y comparación el dominio rápido.
    -- NOTE (2): Reducción del fan-out

    -------------------------------------------------
    -- Instancias
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Combinacionales
    -------------------------------------------------
    -- Salidas
    ADDR_RD_O <= r_addr_rd;
    NEXT_O    <= s_next;

    -- Banco activo: SEL = '1' -> A ; SEL = '0' -> B
    s_first1 <= r_first1_a when SEL_PORT_WR_I = '1' else r_first1_b;

    -- s_next: primer ciclo del periodo -> el primer estado dura 1 ciclo; resto -> predicción registrada
    s_next <= EN_I and ((r_c0i and s_first1) or ((not r_c0i) and q));

    s_last <= '1' when ((SEL_PORT_WR_I = '1') and (unsigned(r_addr_rd) >= r_n_est_a_m1)) or
                       ((SEL_PORT_WR_I = '0') and (unsigned(r_addr_rd) >= r_n_est_b_m1)) else '0';

    -- Ventana efectiva: en el primer ciclo del periodo se usan los umbrales fijos del banco activo
    s_f0act <= r_f0_a when SEL_PORT_WR_I = '1' else r_f0_b;
    s_f1act <= r_f1_a when SEL_PORT_WR_I = '1' else r_f1_b;
    s_w0e   <= s_f0act when r_cnt0 = '1' else r_w0;
    s_w1e   <= s_f1act when r_cnt0 = '1' else r_w1;

    s_eq0 <= '1' when r_cnt = unsigned(s_w0e) else '0';
    s_eq1 <= '1' when r_cnt = unsigned(s_w1e) else '0';
    s_g   <= EN_I and INIT_I and r_init;

    s_cnt_rst   <= '1' when (INIT_I = '0') or (r_init = '0') or ((s_next = '1') and (s_last = '1')) else '0';
    s_cnt0_next <= s_cnt_rst when EN_I = '1' else r_cnt0;

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- Delays
    P_DEL_CLK_RD : process (CLK_RD_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_sel_port_wr   <= '0';
            r_init          <= '0';
        elsif rising_edge(CLK_RD_I) then
            r_sel_port_wr   <= SEL_PORT_WR_I;
            r_init          <= INIT_I;
        end if;
    end process P_DEL_CLK_RD;

    P_DEL_CLK_WR : process (CLK_WR_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_en_wr         <= '0';
            r_addr_wr       <= (others => '0');
        elsif rising_edge(CLK_WR_I) then
            r_en_wr         <= EN_WR_I;
            r_addr_wr       <= ADDR_WR_I;
        end if;
    end process P_DEL_CLK_WR;

    -- Cambio de reloj CFG_RDY
    P_CFG_RDY_FAST : process (CLK_RD_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_cfg_rdy_toggle <= '0';
        elsif rising_edge(CLK_RD_I) then
            if (CFG_RDY_I = '1') then
                r_cfg_rdy_toggle <= not r_cfg_rdy_toggle;
            end if;
        end if;
    end process P_CFG_RDY_FAST;

    P_CFG_RDY_SLOW : process (CLK_WR_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_cfg_rdy_sync <= "000";
        elsif rising_edge(CLK_WR_I) then
            r_cfg_rdy_sync <= r_cfg_rdy_sync(1 downto 0) & r_cfg_rdy_toggle;
        end if;
    end process P_CFG_RDY_SLOW;

    r_cfg_rdy_slow <= r_cfg_rdy_sync(2) xor r_cfg_rdy_sync(1);


    -- Datos escritos
    P_SUM_DATA : process (CLK_WR_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_data_wr    <= (others => '0');
            r_n_est_a_m1 <= (others => '1');
            r_n_est_b_m1 <= (others => '1');
        elsif rising_edge(CLK_WR_I) then
            if (EN_I = '1') then
                if (EN_WR_I = '1') then
                    r_data_wr <= std_logic_vector(unsigned(r_data_wr) + unsigned(DATA_WR_I));
                    if (SEL_PORT_WR_I = '0') then
                        r_n_est_a_m1 <= unsigned(ADDR_WR_I);
                    else
                        r_n_est_b_m1 <= unsigned(ADDR_WR_I);
                    end if;
                end if;
                if (r_cfg_rdy_slow = '1') then
                    r_data_wr <= (others => '0');
                end if;
            else
                r_data_wr    <= (others => '0');
                r_n_est_a_m1 <= (others => '1');
                r_n_est_b_m1 <= (others => '1');
            end if;
        end if;
    end process P_SUM_DATA;


    -- RAM de umbrales (suma acumulada - 2) y copias de los dos primeros umbrales de cada banco
    P_RAM_WR : process (CLK_WR_I)
        variable v : t_sum;
    begin
        if rising_edge(CLK_WR_I) then
            if (EN_I = '1') then
                if (r_en_wr = '1') then
                    v := std_logic_vector(unsigned(r_data_wr) - 2);
                    r_ram(f_slv_2_int(r_sel_port_wr & r_addr_wr)) <= v;
                    if (unsigned(r_addr_wr) = 0) then
                        if (r_sel_port_wr = '0') then
                            r_f0_a <= v;
                            if (unsigned(r_data_wr) = 1) then r_first1_a <= '1'; else r_first1_a <= '0'; end if;
                        else
                            r_f0_b <= v;
                            if (unsigned(r_data_wr) = 1) then r_first1_b <= '1'; else r_first1_b <= '0'; end if;
                        end if;
                    elsif (unsigned(r_addr_wr) = 1) then
                        if (r_sel_port_wr = '0') then r_f1_a <= v; else r_f1_b <= v; end if;
                    end if;
                end if;
            end if;
        end if;
    end process P_RAM_WR;


    -- Ventana de umbrales y predicción de s_next para el ciclo siguiente
    P_WIN : process (CLK_RD_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_w0 <= (others => '0');
            r_w1 <= (others => '0');
            q    <= '0';
        elsif rising_edge(CLK_RD_I) then
            if (s_next = '1') then
                r_w0 <= s_w1e;
                r_w1 <= r_ram(f_slv_2_int((not SEL_PORT_WR_I) & r_a2));
                q    <= s_g and (not s_last) and s_eq1;
            else
                r_w0 <= s_w0e;
                r_w1 <= s_w1e;
                q    <= s_g and s_eq0;
            end if;
        end if;
    end process P_WIN;

    
    -- Contador para S_NEXT
    P_CNT : process (CLK_RD_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_cnt  <= (others => '0');
            r_cnt0 <= '1';
            r_c0i  <= '0';
        elsif rising_edge(CLK_RD_I) then
            r_cnt0 <= s_cnt0_next;
            r_c0i  <= s_cnt0_next and INIT_I;
            if (EN_I = '1') then
                if (s_cnt_rst = '1') then
                    r_cnt <= (others => '0');
                else
                    r_cnt <= r_cnt + 1;
                end if;
            end if;
        end if;
    end process P_CNT;


    -- Incremento de ADDR_RD
    P_ADDR_RD : process (CLK_RD_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_addr_rd <= (others => '0');
            r_a2      <= std_logic_vector(to_unsigned(2, G_MEM_DEPTH_L2));
        elsif rising_edge(CLK_RD_I) then
            if (s_next = '1') then
                if (s_last = '1') then
                    r_addr_rd <= (others => '0');
                    r_a2      <= std_logic_vector(to_unsigned(2, G_MEM_DEPTH_L2));
                else
                    r_addr_rd <= std_logic_vector(unsigned(r_addr_rd) + 1);
                    r_a2      <= std_logic_vector(unsigned(r_a2) + 1);
                end if;
            end if;
        end if;
    end process P_ADDR_RD;

end architecture beh;