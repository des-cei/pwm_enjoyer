// Mapa de registros autogenerado desde mapa_reg.xlsx
// Autor: Alejandro Martínez Salgado
// Última modificación: 23.12.2026 20:27:44

package mapa_reg_pkg;

	// Registros
	parameter bit [31:0] DIR_BASE_PWM_ENJOYER	= 32'h4000_0000;
	parameter bit [31:0] REG_DIRECCIONES		= 32'h0000_0000;
	parameter bit [31:0] REG_CONTROL			= 32'h0000_0004;
	parameter bit [31:0] REG_WR_DATA			= 32'h0000_0008;
	parameter bit [31:0] REG_WR_DATA_VALID		= 32'h0000_000C;
	parameter bit [31:0] REG_N_ADDR				= 32'h0000_0010;
	parameter bit [31:0] REG_INIT_POL			= 32'h0000_0014;
	parameter bit [31:0] REG_ERRORES_CFG		= 32'h0000_0018;
	parameter bit [31:0] REG_STATUS_01_16		= 32'h0000_001C;
	parameter bit [31:0] REG_STATUS_17_32		= 32'h0000_0020;
	parameter bit [31:0] REG_ERR_CFG_BLOQ		= 32'h0000_0024;
	parameter bit [31:0] REG_RESET				= 32'h0000_0028;

	// Bits de REG_CONTROL
	parameter bit [31:0] CONFIGURAR				= 32'h0000_0001;
	parameter bit [31:0] APLICAR				= 32'h0000_0002;
	parameter bit [31:0] APAGAR					= 32'h0000_0004;
	parameter bit [31:0] SHUTDOWN				= 32'h0000_0008;

endpackage : mapa_reg_pkg
