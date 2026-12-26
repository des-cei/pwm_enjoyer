-- Módulo: my_pkg
-- Autor: Alejandro Martínez Salgado
-- Fecha de creación: 23.06.2025

-----------------------------------------------------------
-- Librerías
-----------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

library work;
use work.mapa_reg_pkg.all;

-----------------------------------------------------------
-- Encabezado
-----------------------------------------------------------
package pwm_pkg is

    -------------------------------------------------
    -- Genéricos
    -------------------------------------------------
    -- Relojes
    constant C_SYS_CLK_HZ       : natural := 125_000_000;   -- Reloj del sistema, 8 ns, lento
    constant C_SYS_CLK_FAST_HZ  : natural := 250_000_000;   -- Reloj rápido, 4 ns   

    -- Nivel activo del reset
    constant C_RST_POL      : std_logic := '1';

    -- Profundidad de la memoria: número máximo de estados de una configuración
    constant C_MEM_DEPTH_N  : natural := 128;
    constant C_MEM_DEPTH_L2 : natural := integer(ceil(log2(real(C_MEM_DEPTH_N))));  -- 0 - (C_MEM_DEPTH_N - 1)

    -- Valor máximo de cada uno de los estados
    constant C_MAX_STATE_N  : unsigned := x"01FF_FFFF"; -- FFFF_FFFF / C_MEM_DEPTH_N
    constant C_MAX_STATE_L2 : natural := integer(ceil(log2(real(to_integer(C_MAX_STATE_N) + 1)))); -- 0 - C_MAX_STATE_N

    -- Valor máximo de la suma de estados
    constant C_MAX_SUM_N    : unsigned := x"FFFF_FFFF";
    constant C_MAX_SUM_L2   : natural := 32;

    -- Número máximo de módulos PWM
    constant C_PWM_N        : natural := 32;

    -- Ancho de los registros de control - Debería ser un múltiplo de C_PWM_N
    constant C_REG_WIDTH    : natural := 32;

    -- Control de los módulos
    constant C_WR_CFG       : std_logic_vector((C_REG_WIDTH - 1) downto 0)  := C_CONFIGURAR;
    constant C_APPLY_CFG    : std_logic_vector((C_REG_WIDTH - 1) downto 0)  := C_APLICAR;
    constant C_OFF          : std_logic_vector((C_REG_WIDTH - 1) downto 0)  := C_APAGAR;
    constant C_SHUTDOWN     : std_logic_vector((C_REG_WIDTH - 1) downto 0)  := C_SHUTDOWN;

    -- Módulo de checkeo de configuración
    constant C_CHECK_CFG_ERR    : boolean := true;

    -- S_AXI
    constant C_S_AXI_DATA_WIDTH : natural := 32;    -- Ancho del bus de datos
    constant C_S_AXI_ADDR_WIDTH	: natural := 6;     -- Ancho de bus de direcciones (DIRECCIONES = N_REG * 4 Bytes)

    -------------------------------------------------
    -- Tipos
    -------------------------------------------------
    -- Memorias
    type t_mem is array (0 to C_MEM_DEPTH_N - 1) of integer range 0 to to_integer(C_MAX_STATE_N);

    -- Entradas de cada módulo (pwm_top)
    type t_pwm_slow_i is record
        rst         : std_logic;
        en          : std_logic;
        en_wr       : std_logic;
        addr_wr     : std_logic_vector((C_MEM_DEPTH_L2 - 1) downto 0);
        data_wr     : std_logic_vector((C_MAX_STATE_L2 - 1) downto 0);
        n_addr      : std_logic_vector(C_MEM_DEPTH_L2 downto 0);
        init_pol    : std_logic;
    end record t_pwm_slow_i;

    type t_pwm_fast_i is record
        cfg_rdy     : std_logic;
        cfg_set     : std_logic;
    end record t_pwm_fast_i;

    -- Salidas de cada módulo (pwm_top)
    type t_pwm_o is record
        status      : std_logic_vector(1 downto 0);
        cfg_bloq    : std_logic;
        pwm         : std_logic;
    end record t_pwm_o;

    -- I/O de todos los módulos
    type t_pwm_slow_ins is array (0 to (C_PWM_N - 1)) of t_pwm_slow_i;
    type t_pwm_fast_ins is array (0 to (C_PWM_N - 1)) of t_pwm_fast_i;
    type t_pwm_outs is array (0 to (C_PWM_N - 1)) of t_pwm_o;

    -------------------------------------------------
    -- Constantes
    -------------------------------------------------
    -- n/a

    -------------------------------------------------
    -- Funciones y procedimientos
    -------------------------------------------------
    -- std_logic_vector to integer conversion
    function f_slv_2_int (
        slv : in std_logic_vector
    ) return integer;

    -- integer to std_logic_vector conversion
    function f_int_2_slv (
        int : in integer;
        len : in integer
    ) return std_logic_vector;

    -- std_logic_vector to string conversion
    function f_slv_2_string (
        slv : std_logic_vector
    ) return string;

end package pwm_pkg;

-----------------------------------------------------------
-- Cuerpo
-----------------------------------------------------------
package body pwm_pkg is

    -------------------------------------------------
    -- Funciones y procedimientos
    -------------------------------------------------
    -- std_logic_vector to integer conversion
    function f_slv_2_int (
        slv : in std_logic_vector
    ) return integer is
    begin
        return to_integer(unsigned(slv));
    end function f_slv_2_int;

    -- integer to std_logic_vector conversion
    function f_int_2_slv (
        int : in integer;
        len : in integer
    ) return std_logic_vector is
    begin
        return std_logic_vector(to_unsigned(int, len));
    end function f_int_2_slv;

    -- std_logic_vector to string conversion
    function f_slv_2_string (
        slv : std_logic_vector
    ) return string is
        variable result : string(1 to slv'length);
    begin
        for i in slv'range loop
            result(slv'length - i) := std_logic'image(slv(i))(2);
        end loop;
        return result;
    end function f_slv_2_string;

end package body pwm_pkg;