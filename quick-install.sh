#!/bin/bash

# Instalación Rápida DAMX para Acer AN515-54
# Versión simplificada - solo comandos esenciales

echo "=== Instalación Rápida DAMX para Acer AN515-54 ==="

# Instalar dependencias
sudo apt update
sudo apt install -y linux-headers-$(uname -r) linux-kbuild-$(uname -r) build-essential git

# Crear directorio y descargar
mkdir -p ~/acer-fan-control && cd ~/acer-fan-control
git clone https://github.com/PXDiv/Div-Acer-Manager-Max.git
cd Div-Acer-Manager-Max
git clone --depth=1 https://github.com/PXDiv/Div-Linuwu-Sense.git Linuwu-Sense

# Aplicar parche rápido para kernel 6.12
cd Linuwu-Sense/src
cp linuwu_sense.c linuwu_sense.c.backup

# Parche simple usando sed
sed -i '/^};$/,/^#endif$/ {
    /^#else$/ {
        a\
// Para kernel 6.12 - funciones wrapper\
static struct platform_profile_handler acer_platform_profile_handler;\
static int acer_platform_profile_get_wrapper(struct platform_profile_handler *pprof, enum platform_profile_option *profile) { return acer_predator_v4_platform_profile_get(NULL, profile); }\
static int acer_platform_profile_set_wrapper(struct platform_profile_handler *pprof, enum platform_profile_option profile) { return acer_predator_v4_platform_profile_set(NULL, profile); }
    }
}' linuwu_sense.c

# Parche para platform_profile_notify
sed -i 's/platform_profile_notify(platform_profile_device);/#if LINUX_VERSION_CODE >= KERNEL_VERSION(6,13,0)\
        platform_profile_notify(platform_profile_device);\
#else\
        platform_profile_notify();\
#endif/' linuwu_sense.c

# Compilar
cd ..
make clean && make

# Instalar
cd ..
echo "1" | sudo ./scripts/local-setup.sh

# Configurar parámetros
echo "options linuwu_sense nitro_v4=1" | sudo tee /etc/modprobe.d/linuwu_sense.conf
sudo systemctl stop damx-daemon
sudo rmmod linuwu_sense 2>/dev/null || true
sudo modprobe linuwu_sense nitro_v4=1
sudo systemctl start damx-daemon

# Crear alias
echo 'alias damx="/opt/damx/gui/DivAcerManagerMax"' >> ~/.zshrc
echo 'alias damx="/opt/damx/gui/DivAcerManagerMax"' >> ~/.bashrc

echo "¡Instalación completada! Ejecuta: damx"