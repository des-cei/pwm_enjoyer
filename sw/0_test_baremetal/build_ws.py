import os, vitis

ws  = os.path.abspath("ws")
xsa = os.path.abspath("../../bin/pwm_enjoyer_bd_wrapper.xsa")

client = vitis.create_client()
client.set_workspace(path=ws)

# Plataforma
platform = client.create_platform_component(
    name="platf_pynqz2", hw_design=xsa,
    os="standalone", cpu="ps7_cortexa9_0",
    domain_name="standalone_ps7_cortexa9_0")
platform.build()

# Aplicación (a partir de Hello World)
app_name = "test_baremetal_app"
app = client.create_app_component(
    name=app_name,
    platform=ws + "/platf_pynqz2/export/platf_pynqz2/platf_pynqz2.xpfm",
    domain="standalone_ps7_cortexa9_0",
    template="hello_world")

# Sustituir ficheros
os.remove(ws + "/" + app_name + "/src/helloworld.c")
app.import_files(from_loc=os.getcwd(),
                 files=["pwm_enjoyer_test.c", "mapa_reg.h"],
                 dest_dir_in_cmp="src")
app.build()

vitis.dispose()