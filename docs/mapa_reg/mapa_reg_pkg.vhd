-- Mapa de registros autogenerado desde mapa_reg.xlsx
-- Autor: Alejandro Martínez Salgado
-- Última modificación: 23.12.2026 20:27:44

library ieee;
use ieee.std_logic_1164.all;

package mapa_reg_pkg is

	-- Registros
	constant C_DIR_BASE_PWM_ENJOYER	: std_logic_vector(31 downto 0) := x"4000_0000";
	constant C_REG_DIRECCIONES		: std_logic_vector(31 downto 0) := x"0000_0000";
	constant C_REG_CONTROL			: std_logic_vector(31 downto 0) := x"0000_0004";
	constant C_REG_WR_DATA			: std_logic_vector(31 downto 0) := x"0000_0008";
	constant C_REG_WR_DATA_VALID	: std_logic_vector(31 downto 0) := x"0000_000C";
	constant C_REG_N_ADDR			: std_logic_vector(31 downto 0) := x"0000_0010";
	constant C_REG_INIT_POL			: std_logic_vector(31 downto 0) := x"0000_0014";
	constant C_REG_ERRORES_CFG		: std_logic_vector(31 downto 0) := x"0000_0018";
	constant C_REG_STATUS_01_16		: std_logic_vector(31 downto 0) := x"0000_001C";
	constant C_REG_STATUS_17_32		: std_logic_vector(31 downto 0) := x"0000_0020";
	constant C_REG_ERR_CFG_BLOQ		: std_logic_vector(31 downto 0) := x"0000_0024";
	constant C_REG_RESET			: std_logic_vector(31 downto 0) := x"0000_0028";

	-- Bits de REG_CONTROL
	constant C_CONFIGURAR			: std_logic_vector(31 downto 0) := x"0000_0001";
	constant C_APLICAR				: std_logic_vector(31 downto 0) := x"0000_0002";
	constant C_APAGAR				: std_logic_vector(31 downto 0) := x"0000_0004";
	constant C_SHUTDOWN				: std_logic_vector(31 downto 0) := x"0000_0008";

end package mapa_reg_pkg;
