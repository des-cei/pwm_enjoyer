import random


def gen_random_config (n_max=128, val_max=int("0x1FFFFFF",16), prob_1=0.3):
    """ Genera una configuración aleatoria, de al menos 2 estados, con probalidad controlada de meter '1'. """

    if (n_max > 128):
        print(f"Número de estados por encima de límite: {n_max} > 128.")
        return
    elif (val_max > int("0x1FFFFFF",16)):
        print(f"Valor máximo por encima de límite: {n_max} > 128.")
        return

    n_estados = random.randint(2, n_max)
    init = random.choice([0,1])
    config = []

    for _ in range(n_estados):
        if random.random() < prob_1:
            config.append(1)
        else:
            config.append(random.randint(1, val_max))

    return {"init": init, "config": config}


def gen_io_vector (lista, init):
    """ Genera los vectores de referencia del PWM_COUNTER."""

    v_val = []
    v_is_init = []
    v_pwm = []
    sign = init

    for index, estado in enumerate(lista):
        for _ in range(estado):
            v_val.append(estado)
            v_pwm.append(sign)
            if index == 0:
                v_is_init.append(1)
            else:
                v_is_init.append(0)
        sign = abs(sign - 1)

    return v_val, v_is_init, v_pwm


def gen_pwm_counter (max_ciclos, max_estados, max_valores):
    """ Genera las entradas y salidas para el autotest del PWM_COUNTER."""

    n_ciclos = random.randint(2,max_ciclos)
    cfg_dict = gen_random_config(max_estados, max_valores)
    cfg = cfg_dict["config"]
    init = cfg_dict["init"]
    (val, is_init, pwm) = gen_io_vector(cfg, init)

    return (n_ciclos, cfg, init, val, is_init, pwm)


def gen_wr_config (lista):
    """ Genera los vectores de escritura de configuraciones."""

    wr_en = []
    wr_addr = []
    wr_data = lista

    for ind, _ in enumerate(lista):
        wr_en.append(1)
        wr_addr.append(ind)

    return wr_en, wr_addr, wr_data


def gen_pwm_bram_ctrlr (configs, n_max_ciclos=10):
    """ Genera los vectores temporales para PWM_BRAM_CTRLR."""

    sum_val = []
    n_ciclos = []
    ultimo_ciclo = []
    sel_port = 0
    cnt = 0

    v_wr_en = []
    v_wr_addr = []
    v_wr_data = []
    v_sel_port = []
    v_rd_addr = []
    v_val = []

    # Retraso inicial
    ret = [0 for _ in range(len(configs[0]))] + [0,0]

    for i, config in enumerate(configs):

        sum_val.append(sum(config))
        if i < (len(configs) - 1):
            ciclos_min = (len(configs[i+1]) // sum_val[i]) + 2
        else:
            ciclos_min = 2
        n_ciclos.append(random.randint(ciclos_min, n_max_ciclos))
        sel_port = abs(sel_port - 1)

        # RD_ADDR y VAL
        for ciclo in range(n_ciclos[i]):
            for estado in config:
                for _ in range(estado):
                    v_sel_port.append(sel_port)
                    v_rd_addr.append(cnt)
                    v_val.append(estado)
                    if ciclo == (n_ciclos[i] - 1):
                        ultimo_ciclo.append(1)
                    else:
                        ultimo_ciclo.append(0)
                cnt += 1
            cnt = 0

    # WR
    # Configuraciones con '0' hasta el final del SEL_PORT
    dummy_sel_port = v_sel_port
    long_config = []
    cut = 0
    for i, config in enumerate(configs):
        (wr_en, wr_addr, wr_data) = gen_wr_config(config)
        for j, _ in enumerate(dummy_sel_port):
            if j < (len(dummy_sel_port) - 1):
                if (dummy_sel_port[j] != dummy_sel_port[j+1]):
                    cut = j + 1
                    break
        dummy_sel_port = dummy_sel_port[cut:]
        if i < (len(configs) - 1):
            long_config.append(len(wr_en) + len([0 for _ in range(cut - len(wr_en))]))
            v_wr_en += wr_en + [0 for _ in range(cut - len(wr_en))]
            v_wr_addr += wr_addr + [0 for _ in range(cut - len(wr_addr))]
            v_wr_data += wr_data + [0 for _ in range(cut - len(wr_data))]
        else:
            long_config.append(len(wr_en) + len([0 for _ in range(len(v_sel_port) - len(v_wr_en) - len(wr_en))]))
            v_wr_en += wr_en + [0 for _ in range(len(v_sel_port) - len(v_wr_en) - len(wr_en))]
            v_wr_addr += wr_addr + [0 for _ in range(len(v_sel_port) - len(v_wr_addr) - len(wr_addr))]
            v_wr_data += wr_data + [0 for _ in range(len(v_sel_port) - len(v_wr_data) - len(wr_data))]

    # Encajar el último elemento de la CONFIG_N+1 en el último ciclo de la CONFIG_N. Los 0 sacados se insertan en CONFIG_N+1
    v_wr_en_new = v_wr_en.copy()
    v_wr_addr_new = v_wr_addr.copy()
    v_wr_data_new = v_wr_data.copy()
    inicio = v_wr_en.index(0)
    fin = len(v_wr_en) - 1 - v_wr_en[::-1].index(1)
    limites = [inicio]
    for i in range(inicio + 1, fin + 1):
        if v_wr_en[i-1] == 1 and v_wr_en[i] == 0:
            limites.append(i)
    limites.append(fin + 1)
    for k in range(len(limites) - 1):
        ini = limites[k]
        end = limites[k+1]
        n_unos = sum(v_wr_en[ini:end])
        desplazamiento = n_unos + 1
        v_wr_en_new[ini:end] = v_wr_en[ini:end][desplazamiento:] + [0] * desplazamiento
        v_wr_addr_new[ini:end] = v_wr_addr[ini:end][desplazamiento:] + [0] * desplazamiento
        v_wr_data_new[ini:end] = v_wr_data[ini:end][desplazamiento:] + [0] * desplazamiento

    v_wr_en = v_wr_en_new
    v_wr_addr = v_wr_addr_new
    v_wr_data = v_wr_data_new

    # Añadir retrasos
    v_sel_port = ret + v_sel_port
    v_rd_addr = ret + v_rd_addr
    v_val = ret + v_val
    ultimo_ciclo = ret + ultimo_ciclo
    for _ in range(len(ret)):
        v_wr_en.insert(len(configs[0]),0)
        v_wr_addr.insert(len(configs[0]),0)
        v_wr_data.insert(len(configs[0]),0)

    # Retardo de 1 clk a la salida
    v_val = [0] + v_val[:-1]
            
    # print(f"WR_EN  : {v_wr_en}")
    # print(f"WR_ADDR: {v_wr_addr}")
    # print(f"WR_DATA: {v_wr_data}")
    # print(f"SEL_POR: {v_sel_port}")
    # print(f"RD_ADDR: {v_rd_addr}")
    # print(f"VAL    : {v_val}")
    # print(f"ult_cic: {ultimo_ciclo}")

    return v_wr_en, v_wr_addr, v_wr_data, v_sel_port, v_rd_addr, v_val


def gen_pwm_top (configs):
    """ Genera los vectores simples para PWM_TOP."""
    cfg_dict = {"config": [],
                "wr_en": [],
                "wr_addr": [],
                "wr_data": [],
                "n_addr": [],
                "init_pol": [],
                "sum_val": [],
                "pwm": [],
                }

    for i, config in enumerate(configs):
        cfg_dict["config"].append(config)
        (wr_en_i, wr_addr_i, wr_data_i) = gen_wr_config(config)
        cfg_dict["wr_en"].append(wr_en_i)
        cfg_dict["wr_addr"].append(wr_addr_i)
        cfg_dict["wr_data"].append(wr_data_i)
        cfg_dict["n_addr"].append(len(config))
        cfg_dict["init_pol"].append(random.choice([0,1]))
        cfg_dict["sum_val"].append(sum(config))
        (_, _, pwm_i) =  gen_io_vector(config, cfg_dict["init_pol"][i])
        cfg_dict["pwm"].append(pwm_i)

    return cfg_dict



# DEBUG
# for i in range(1):
    # configs = [[1,6], [2,5,1], [3,4,1,1], [3,1], [1,4,5,2], [1,2]]
    # configs = []
    # for _ in range(4):
    #     config = gen_random_config(5,5)["config"]
    #     print(config)
    #     configs.append(config)
    # (v_wr_en, v_wr_addr, v_wr_data, v_sel_port, v_rd_addr, v_val) = gen_pwm_bram_ctrlr(configs, 3)