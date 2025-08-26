#!/bin/bash

# Script de Instalación Automatizada de Control de Ventiladores
# Para Acer Nitro 5 AN515-54 en Kernel 6.12 (Kali Linux)
# Creado: 25 de Agosto 2024
# Incluye parches específicos para compatibilidad con kernel 6.12

set -e  # Salir si hay algún error

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}==========================================${NC}"
echo -e "${BLUE}  Instalador DAMX para Acer AN515-54    ${NC}"
echo -e "${BLUE}  Kernel 6.12 Compatible Version        ${NC}"
echo -e "${BLUE}==========================================${NC}"
echo ""

# Función para mostrar pasos
show_step() {
    echo -e "${BLUE}[PASO $1]${NC} $2"
}

# Verificar que estamos ejecutando como usuario normal
if [ "$EUID" -eq 0 ]; then
    echo -e "${RED}Error: No ejecutes este script como root.${NC}"
    echo "Ejecuta: ./install_acer_fan_control_AN515-54.sh"
    exit 1
fi

# Verificar kernel
KERNEL_VERSION=$(uname -r)
echo -e "${YELLOW}Kernel detectado: $KERNEL_VERSION${NC}"

show_step "1" "Verificando prerrequisitos..."

# Verificar e instalar headers del kernel
if ! dpkg -l | grep -q "linux-headers-$(uname -r)"; then
    echo -e "${YELLOW}Instalando headers del kernel...${NC}"
    sudo apt update
    sudo apt install -y linux-headers-$(uname -r) linux-kbuild-$(uname -r) build-essential git
else
    echo -e "${GREEN}Headers del kernel ya están instalados${NC}"
fi

show_step "2" "Descargando repositorios..."

# Crear directorio de trabajo
WORK_DIR="$HOME/acer-fan-control-install"
mkdir -p "$WORK_DIR"
cd "$WORK_DIR"

# Limpiar instalación anterior si existe
if [ -d "Div-Acer-Manager-Max" ]; then
    echo -e "${YELLOW}Removiendo instalación anterior...${NC}"
    rm -rf Div-Acer-Manager-Max
fi

# Clonar repositorio principal
git clone https://github.com/PXDiv/Div-Acer-Manager-Max.git
cd Div-Acer-Manager-Max

# Clonar drivers
git clone --depth=1 https://github.com/PXDiv/Div-Linuwu-Sense.git Linuwu-Sense

show_step "3" "Aplicando parches para kernel 6.12..."

# Aplicar parche para compatibilidad con kernel 6.12
cd Linuwu-Sense/src

# Backup del archivo original
cp linuwu_sense.c linuwu_sense.c.backup

# Aplicar los parches específicos
cat > ../kernel_6.12_patch.sh << 'EOF'
#!/bin/bash

# Parche 1: Agregar funciones wrapper después de la línea con platform_profile_ops
sed -i '/^};$/,/^#endif$/ {
    /^#else$/ {
        a\
// Para kernel 6.12 y anteriores, usamos la API antigua\
static struct platform_profile_handler acer_platform_profile_handler;\
\
// Funciones wrapper para compatibilidad con kernel 6.12\
static int acer_platform_profile_get_wrapper(struct platform_profile_handler *pprof,\
                                            enum platform_profile_option *profile)\
{\
    return acer_predator_v4_platform_profile_get(NULL, profile);\
}\
\
static int acer_platform_profile_set_wrapper(struct platform_profile_handler *pprof,\
                                            enum platform_profile_option profile)\
{\
    return acer_predator_v4_platform_profile_set(NULL, profile);\
}
    }
}' linuwu_sense.c

# Parche 2: Modificar la función acer_platform_profile_setup
sed -i '/#if LINUX_VERSION_CODE >= KERNEL_VERSION(6,13,0)/,/#endif/ {
    /#else$/ {
        N
        N
        N
        N
        N
        N
        N
        s|#else.*platform_profile_support = true;|#else\
            // Para kernel 6.12, usamos la API antigua\
            acer_platform_profile_handler.profile_get = acer_platform_profile_get_wrapper;\
            acer_platform_profile_handler.profile_set = acer_platform_profile_set_wrapper;\
            int err = platform_profile_register(\&acer_platform_profile_handler);\
            if (err == 0) {\
                platform_profile_device = \&device->dev;\
                platform_profile_support = true;\
#endif|
    }
}' linuwu_sense.c

# Parche 3: Corregir platform_profile_notify
sed -i 's/platform_profile_notify(platform_profile_device);/#if LINUX_VERSION_CODE >= KERNEL_VERSION(6,13,0)\
        platform_profile_notify(platform_profile_device);\
#else\
        platform_profile_notify();\
#endif/' linuwu_sense.c

EOF

chmod +x ../kernel_6.12_patch.sh

# Aplicar los parches manualmente usando sed más simple
echo -e "${YELLOW}Aplicando parches específicos...${NC}"

# Parche directo en el archivo
python3 << 'EOF'
import re

# Leer el archivo
with open('linuwu_sense.c', 'r') as f:
    content = f.read()

# Parche 1: Agregar funciones wrapper
pattern1 = r'(static const struct platform_profile_ops acer_predator_v4_platform_profile_ops = \{[^}]+\};)\n(#else[^#]*)(static struct platform_profile_handler acer_platform_profile_handler;)\n(#endif)'

replacement1 = r'''\1
#else
// Para kernel 6.12 y anteriores, usamos la API antigua
static struct platform_profile_handler acer_platform_profile_handler;

// Funciones wrapper para compatibilidad con kernel 6.12
static int acer_platform_profile_get_wrapper(struct platform_profile_handler *pprof,
                                            enum platform_profile_option *profile)
{
    return acer_predator_v4_platform_profile_get(NULL, profile);
}

static int acer_platform_profile_set_wrapper(struct platform_profile_handler *pprof,
                                            enum platform_profile_option profile)
{
    return acer_predator_v4_platform_profile_set(NULL, profile);
}
#endif'''

# Aplicar parche 1
content = re.sub(pattern1, replacement1, content, flags=re.DOTALL)

# Parche 2: Corregir platform_profile_notify
content = re.sub(
    r'platform_profile_notify\(platform_profile_device\);',
    '''#if LINUX_VERSION_CODE >= KERNEL_VERSION(6,13,0)
        platform_profile_notify(platform_profile_device);
#else
        platform_profile_notify();
#endif''',
    content
)

# Parche 3: Corregir la función de setup (buscar el patrón específico y reemplazarlo)
setup_pattern = r'(#if LINUX_VERSION_CODE >= KERNEL_VERSION\(6,13,0\))(.*?)(#else)(.*?)(if \(err == 0\) \{.*?platform_profile_support = true;)(.*?)(#endif)'

setup_replacement = r'''\1\2#else
            // Para kernel 6.12, usamos la API antigua
            acer_platform_profile_handler.profile_get = acer_platform_profile_get_wrapper;
            acer_platform_profile_handler.profile_set = acer_platform_profile_set_wrapper;
            int err = platform_profile_register(&acer_platform_profile_handler);
            if (err == 0) {
                platform_profile_device = &device->dev;
                platform_profile_support = true;
#endif'''

content = re.sub(setup_pattern, setup_replacement, content, flags=re.DOTALL)

# Escribir el archivo modificado
with open('linuwu_sense.c', 'w') as f:
    f.write(content)

print("Parches aplicados exitosamente")
EOF

show_step "4" "Compilando módulo del kernel..."

cd ..  # Volver al directorio Linuwu-Sense
make clean
make

if [ $? -eq 0 ]; then
    echo -e "${GREEN}Módulo compilado exitosamente${NC}"
else
    echo -e "${RED}Error al compilar el módulo${NC}"
    exit 1
fi

show_step "5" "Instalando DAMX y drivers..."

cd ..  # Volver al directorio principal
sudo ./scripts/local-setup.sh << EOF
1
EOF

show_step "6" "Configurando parámetros específicos para AN515-54..."

# Crear configuración para cargar el módulo con parámetros correctos
echo "options linuwu_sense nitro_v4=1" | sudo tee /etc/modprobe.d/linuwu_sense.conf

# Recargar módulo con parámetros correctos
sudo systemctl stop damx-daemon
sudo rmmod linuwu_sense 2>/dev/null || true
sudo modprobe linuwu_sense nitro_v4=1

# Verificar que se cargó correctamente
if [ "$(cat /sys/module/linuwu_sense/parameters/nitro_v4)" = "Y" ]; then
    echo -e "${GREEN}Módulo cargado correctamente con parámetros nitro_v4${NC}"
else
    echo -e "${RED}Error: El módulo no se cargó con los parámetros correctos${NC}"
    exit 1
fi

# Reiniciar daemon
sudo systemctl start damx-daemon
sleep 3

show_step "7" "Verificando instalación..."

# Verificar daemon
if sudo systemctl is-active --quiet damx-daemon; then
    echo -e "${GREEN}✓ Daemon DAMX activo${NC}"
else
    echo -e "${RED}✗ Error: Daemon DAMX no está activo${NC}"
    exit 1
fi

# Verificar detección del modelo
if grep -q "Detected laptop type: NITRO" /var/log/DAMX_Daemon_Log.log; then
    echo -e "${GREEN}✓ Laptop detectado como NITRO${NC}"
    echo -e "${GREEN}✓ Características disponibles:${NC}"
    grep "Available features:" /var/log/DAMX_Daemon_Log.log | tail -1 | cut -d':' -f2
else
    echo -e "${YELLOW}! Laptop no detectado como NITRO, pero puede funcionar${NC}"
fi

show_step "8" "Creando alias y accesos directos..."

# Crear alias para fácil acceso
if ! grep -q "alias damx=" ~/.zshrc 2>/dev/null; then
    echo 'alias damx="/opt/damx/gui/DivAcerManagerMax"' >> ~/.zshrc
    echo -e "${GREEN}✓ Alias 'damx' creado en ~/.zshrc${NC}"
fi

if ! grep -q "alias damx=" ~/.bashrc 2>/dev/null; then
    echo 'alias damx="/opt/damx/gui/DivAcerManagerMax"' >> ~/.bashrc
    echo -e "${GREEN}✓ Alias 'damx' creado en ~/.bashrc${NC}"
fi

show_step "9" "Creando documentación..."

# Crear documentación de la instalación
cat > "$HOME/DAMX_AN515-54_INFO.txt" << EOF
====================================================
DAMX - Control de Ventiladores para Acer AN515-54
Instalado: $(date)
====================================================

COMANDOS ÚTILES:
===============
# Ejecutar DAMX GUI
damx
# O directamente:
/opt/damx/gui/DivAcerManagerMax

# Ver estado del daemon
sudo systemctl status damx-daemon

# Ver logs en tiempo real
tail -f /var/log/DAMX_Daemon_Log.log

# Reiniciar daemon si hay problemas
sudo systemctl restart damx-daemon

CARACTERÍSTICAS DISPONIBLES:
===========================
$(grep "Available features:" /var/log/DAMX_Daemon_Log.log | tail -1 | cut -d':' -f2)

ARCHIVOS IMPORTANTES:
====================
- Configuración módulo: /etc/modprobe.d/linuwu_sense.conf
- Logs: /var/log/DAMX_Daemon_Log.log
- Instalación: /opt/damx/
- Código fuente: $WORK_DIR/Div-Acer-Manager-Max/

REINSTALACIÓN:
==============
Para reinstalar en el futuro, simplemente ejecuta:
$HOME/install_acer_fan_control_AN515-54.sh

DESINSTALACIÓN:
===============
cd $WORK_DIR/Div-Acer-Manager-Max
sudo ./scripts/local-setup.sh
# Seleccionar opción 3 (Uninstall)
EOF

echo ""
echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}  ¡INSTALACIÓN COMPLETADA EXITOSAMENTE! ${NC}"
echo -e "${GREEN}=========================================${NC}"
echo ""
echo -e "${BLUE}Para ejecutar DAMX:${NC}"
echo -e "  1. Desde terminal: ${YELLOW}damx${NC}"
echo -e "  2. Desde menú de aplicaciones: busca 'DAMX'"
echo -e "  3. Ruta completa: ${YELLOW}/opt/damx/gui/DivAcerManagerMax${NC}"
echo ""
echo -e "${BLUE}Información guardada en:${NC} ~/DAMX_AN515-54_INFO.txt"
echo -e "${BLUE}Script de instalación:${NC} ~/install_acer_fan_control_AN515-54.sh"
echo ""
echo -e "${YELLOW}Nota:${NC} Es recomendable reiniciar o cerrar sesión para que todos los cambios surtan efecto."
echo ""