# 📦 Backup de Configuración DAMX - Acer AN515-54

## 📋 Archivos Críticos a Respaldar

### 1. Configuraciones del Sistema
```bash
# Configuración del módulo
/etc/modprobe.d/linuwu_sense.conf

# Servicio systemd
/etc/systemd/system/damx-daemon.service

# Archivos de aplicación
/usr/share/applications/damx.desktop

# Configuración de permisos
/etc/tmpfiles.d/linuwu_sense.conf
```

### 2. Binarios y Código
```bash
# Instalación principal
/opt/damx/

# Código fuente con parches
~/acer-fan-control-install/Div-Acer-Manager-Max/
```

### 3. Scripts de Instalación
```bash
~/install_acer_fan_control_AN515-54.sh     # Script completo
~/QUICK_INSTALL_ACER_AN515-54.sh           # Script rápido
~/DAMX_AN515-54_INFO.txt                   # Documentación
```

## 🔧 Comando de Backup Completo

```bash
# Crear directorio de backup
mkdir -p ~/DAMX_BACKUP_$(date +%Y%m%d)
cd ~/DAMX_BACKUP_$(date +%Y%m%d)

# Backup de archivos de configuración
sudo cp /etc/modprobe.d/linuwu_sense.conf ./ 2>/dev/null || echo "No modprobe config"
sudo cp /etc/systemd/system/damx-daemon.service ./ 2>/dev/null || echo "No systemd service"
sudo cp /usr/share/applications/damx.desktop ./ 2>/dev/null || echo "No desktop file"
sudo cp /etc/tmpfiles.d/linuwu_sense.conf ./ 2>/dev/null || echo "No tmpfiles config"

# Backup de instalación
sudo cp -r /opt/damx ./opt_damx_backup/ 2>/dev/null || echo "No DAMX installation"

# Backup de código fuente
cp -r ~/acer-fan-control-install ./source_code/ 2>/dev/null || echo "No source code"

# Backup de scripts
cp ~/install_acer_fan_control_AN515-54.sh ./ 2>/dev/null || echo "No install script"
cp ~/QUICK_INSTALL_ACER_AN515-54.sh ./ 2>/dev/null || echo "No quick install script"
cp ~/DAMX_AN515-54_INFO.txt ./ 2>/dev/null || echo "No info file"

# Información del sistema
uname -a > system_info.txt
lsmod | grep -E "linuwu|acer" > loaded_modules.txt
cat /sys/module/linuwu_sense/parameters/nitro_v4 > nitro_v4_param.txt 2>/dev/null || echo "N/A"
sudo systemctl status damx-daemon --no-pager > daemon_status.txt 2>/dev/null || echo "Not running"

echo "Backup creado en: $(pwd)"
```

## 🚀 Restauración Rápida Después de Formateo

### Opción 1: Usar Script de Instalación
```bash
# Simplemente ejecutar el script guardado
./install_acer_fan_control_AN515-54.sh
```

### Opción 2: Restauración Manual
```bash
# 1. Instalar dependencias
sudo apt update
sudo apt install -y linux-headers-$(uname -r) linux-kbuild-$(uname -r) build-essential git

# 2. Restaurar código fuente
cp -r source_code/Div-Acer-Manager-Max ~/acer-fan-control-install/
cd ~/acer-fan-control-install/Div-Acer-Manager-Max

# 3. Instalar desde código restaurado
sudo ./scripts/local-setup.sh

# 4. Restaurar configuraciones
sudo cp linuwu_sense.conf /etc/modprobe.d/
sudo systemctl daemon-reload

# 5. Cargar módulo con parámetros
sudo modprobe linuwu_sense nitro_v4=1
sudo systemctl start damx-daemon
```

## 📝 Lista de Verificación Post-Restauración

- [ ] Kernel headers instalados
- [ ] Módulo `linuwu_sense` compilado y cargado
- [ ] Parámetro `nitro_v4=1` activo
- [ ] Daemon `damx-daemon` ejecutándose
- [ ] Laptop detectado como "NITRO" en logs
- [ ] GUI DAMX ejecutable
- [ ] Control de ventiladores funcional

## 🔍 Comandos de Verificación
```bash
# Verificar módulo
lsmod | grep linuwu_sense
cat /sys/module/linuwu_sense/parameters/nitro_v4

# Verificar daemon
sudo systemctl status damx-daemon
tail -20 /var/log/DAMX_Daemon_Log.log | grep -E "NITRO|features"

# Verificar GUI
/opt/damx/gui/DivAcerManagerMax --version 2>/dev/null || echo "GUI ready"
```

---
*Backup creado: $(date)*
*Sistema: Kali Linux - Kernel 6.12.38*
*Hardware: Acer Nitro 5 AN515-54*