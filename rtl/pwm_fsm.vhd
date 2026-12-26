-- Módulo: pwm_fsm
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
entity pwm_fsm is
    generic (
        G_RST_POL       : std_logic := '1';
        G_MEM_DEPTH_L2  : natural := 7      -- Longitud del vector de direcciones por puerto
    );
    port (
        CLK_I           : in std_logic;                                         -- Reloj rápido
        RST_I           : in std_logic;
        EN_I            : in std_logic;                                         -- Enable general
        CFG_RDY_I       : in std_logic;                                         -- Indicador de configuración preparada
        CFG_SET_I       : in std_logic;                                         -- Petición de cambio de configuración
        N_ADDR_I        : in std_logic_vector(G_MEM_DEPTH_L2 downto 0);         -- Número de estados de la configuración
        INIT_POL_I      : in std_logic;                                         -- Polaridad del primer estado
        ADDR_RD_I       : in std_logic_vector((G_MEM_DEPTH_L2 - 1) downto 0);   -- Dirección de lectura de la BRAM
        NEXT_I          : in std_logic;                                         -- Pulso de cambio de ADDR_RD
        EN_MEM_O        : out std_logic;                                        -- Enable para las memorias
        EN_CNT_O        : out std_logic;                                        -- Enable para el contador
        INIT_O          : out std_logic;                                        -- Inicio de configuraciones
        SEL_PORT_WR_O   : out std_logic;                                        -- Selector de puerto de escritura. A = '0', B = '1'
        INIT_POL_O      : out std_logic;                                        -- Polaridad del primer estado
        IS_INIT_O       : out std_logic;                                        -- Indicador de primer estado
        STATUS_O        : out std_logic_vector(1 downto 0);                     -- Estado de la configuración: "00": Desactivado, "01": Activo; "10": Finalizando
        CFG_BLOQ_O      : out std_logic                                         -- Señal de protección de sobreescritura
    );
end entity pwm_fsm;

-----------------------------------------------------------
-- Arquitectura
-----------------------------------------------------------
architecture beh of pwm_fsm is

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
    constant C_CEROS_ADDR   : std_logic_vector((ADDR_RD_I'length - 1) downto 0) := (others => '0');
    constant C_CEROS_STATUS : std_logic_vector((STATUS_O'length - 1) downto 0) := (others => '0');

    -------------------------------------------------
    -- Señales
    -------------------------------------------------
    -- Retardos
    signal r_en         : std_logic;
    signal r_addr_rd    : std_logic_vector((ADDR_RD_I'length - 1) downto 0);
    -- signal r_n_addr     : std_logic_vector((N_ADDR_I'length - 1) downto 0); -- NOTE (1)
    signal r_n_addr_m1  : std_logic_vector((N_ADDR_I'length - 1) downto 0); -- NOTE (1)
    signal r_init_d1    : std_logic;
    
    -- Control
    signal r_init           : std_logic;
    signal r_sel_port_wr    : std_logic;
    signal r_change         : std_logic_vector(2 downto 0); -- [0]: Enable, [1]: CFG_RDY, [2]: CFG_SET
    signal r_cfg_bloq       : std_logic;
    signal r_status         : std_logic_vector((STATUS_O'length - 1) downto 0);

    -- Atributos
    attribute max_fanout : integer;
    attribute max_fanout of EN_MEM_O : signal is 16; -- NOTE (2)
    attribute max_fanout of EN_CNT_O : signal is 16; -- NOTE (2)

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
    IS_INIT_O       <= '1' when (r_init = '1') and (r_init_d1 = '1') and (r_addr_rd = C_CEROS_ADDR) else '0';
    INIT_O          <= r_init;
    SEL_PORT_WR_O   <= r_sel_port_wr;
    CFG_BLOQ_O      <= r_cfg_bloq;
    STATUS_O        <= r_status;

    -------------------------------------------------
    -- Procesos
    -------------------------------------------------
    -- Delays
    P_DEL : process (CLK_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_en        <= '0';
            r_init_d1   <= '0';
            r_addr_rd   <= (others => '0');
        elsif rising_edge(CLK_I) then
            r_en        <= EN_I;
            r_init_d1   <= r_init;
            r_addr_rd   <= ADDR_RD_I;
        end if;
    end process P_DEL;


    -- Enables
    P_EN : process (CLK_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            EN_MEM_O <= '0';
            EN_CNT_O <= '0';
        elsif rising_edge(CLK_I) then
            -- Memorias
            if ((EN_I = '1') and (r_en = '0')) then
                EN_MEM_O <= '1';
            -- elsif ((NEXT_I = '1') and (unsigned(ADDR_RD_I) = (unsigned(r_n_addr) - 1)) and (r_change = "000")) then -- NOTE (1)
            elsif ((NEXT_I = '1') and (unsigned(ADDR_RD_I) = unsigned(r_n_addr_m1)) and (r_change = "000")) then
                EN_MEM_O <= '0';
            elsif ((EN_I = '0') and (r_en = '1') and (r_status = C_CEROS_STATUS)) then
                EN_MEM_O <= '0';
            end if;
            -- Contador
            if ((r_init = '1') and (r_cfg_bloq = '0')) then
                EN_CNT_O <= '1';
            elsif ((r_init = '0') and (r_init_d1 = '1')) then
                EN_CNT_O <= '0';
            end if;
        end if;
    end process P_EN;


    -- Gestión de los cambios
    P_FSM : process (CLK_I, RST_I)
    begin
        if (RST_I = G_RST_POL) then
            r_init          <= '0';
            r_sel_port_wr   <= '0';
            -- r_n_addr        <= (others => '0'); -- NOTE (1)
            r_n_addr_m1     <= (others => '1');
            r_change        <= (others => '0');
            r_status        <= (others => '0');
            r_cfg_bloq      <= '0';
            INIT_POL_O      <= '0';
        elsif rising_edge(CLK_I) then
            -- Preparación de la configuración
            if (EN_I /= r_en) then
                r_change(0) <= EN_I;
                if (EN_I = '0') then
                    if (r_status = "01") then
                        r_status <= "10";
                    end if;
                    r_cfg_bloq  <= '1';
                elsif (EN_I = '1') then
                    r_cfg_bloq  <= '0';
                end if;
            end if;
            if (CFG_RDY_I = '1') then
                r_change(1) <= '1';
            end if;
            if (CFG_SET_I = '1') then
                r_change(2) <= '1';
                r_cfg_bloq  <= '1';
            end if;

            -- Señal de inicio
            if ((r_init = '0') and (r_change = "111")) then
                r_init <= '1';
            -- Primera configuración
            elsif ((r_init = '1') and (r_init_d1 = '0') and (r_change = "111")) then
                r_sel_port_wr   <= not r_sel_port_wr;
                -- r_n_addr        <= N_ADDR_I; -- NOTE (1)
                r_n_addr_m1     <= std_logic_vector(unsigned(N_ADDR_I) - 1);
                r_change        <= "001";
                r_status        <= "01";
                INIT_POL_O      <= INIT_POL_I;
                r_cfg_bloq      <= '0';
            -- Resto de configuraciones
            -- elsif ((NEXT_I = '1') and (unsigned(ADDR_RD_I) = (unsigned(r_n_addr) - 1)) and (r_change = "111")) then -- NOTE (1)
            elsif ((NEXT_I = '1') and (unsigned(ADDR_RD_I) = unsigned(r_n_addr_m1)) and (r_change = "111")) then
                r_sel_port_wr   <= not r_sel_port_wr;
                -- r_n_addr        <= N_ADDR_I; -- NOTE (1)
                r_n_addr_m1     <= std_logic_vector(unsigned(N_ADDR_I) - 1);
                r_change        <= "001";
                r_status        <= "01";
                INIT_POL_O      <= INIT_POL_I;
                r_cfg_bloq      <= '0';
            -- Desactivación
            -- elsif ((NEXT_I = '1') and (unsigned(ADDR_RD_I) = (unsigned(r_n_addr) - 1)) and (r_change = "000")) then -- NOTE (1)
            elsif ((NEXT_I = '1') and (unsigned(ADDR_RD_I) = unsigned(r_n_addr_m1)) and (r_change = "000")) then
                r_init          <= '0';
                r_sel_port_wr   <= '0';
                -- r_n_addr        <= (others => '0'); -- NOTE (1)
                r_n_addr_m1     <= (others => '0'); -- NOTE (1)
                r_change        <= "000";
                r_status        <= "00";
                INIT_POL_O      <= '0';
                r_cfg_bloq      <= '0'; 
            end if;
        end if;
    end process P_FSM;

end architecture beh;