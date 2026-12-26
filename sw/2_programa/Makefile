WSL_PATH = /home/ajmsalgado/tfm

run:
	@echo "[MAKE] Compilando"
	@gcc pwm_enjoyer.c -o pwm_enjoyer
	@echo "[MAKE] Ejectuando"
	@./pwm_enjoyer

sim:
	@echo "[MAKE] Compilando versión de simulación"
	@gcc pwm_enjoyer.c -DSIM -o pwm_enjoyer_sim
	@echo "[MAKE] Ejectuando versión de simulación"
	@./pwm_enjoyer_sim

clean:
	@echo "[CLEAN] Eliminando ficheros de compilación"
	@rm -f pwm_enjoyer_sim
	@echo "[CLEAN] Eliminando directorio de WSL"
	@rm -rf $(WSL_PATH)