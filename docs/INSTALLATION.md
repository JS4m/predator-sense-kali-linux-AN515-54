# Guía de Instalación de Control de Ventiladores para Acer Nitro 5 AN515-54
## En Kernel 6.12 (Kali Linux)

### Fecha: 25 de Agosto 2024
### Sistema: Kali Linux con kernel 6.12.38+kali-amd64

---

## 📋 Resumen del Problema

El proyecto Div-Acer-Manager-Max (DAMX) requiere los drivers Linuwu-Sense que oficialmente necesitan kernel 6.13 o superior. Sin embargo, logramos parchear el código para hacerlo compatible con kernel 6.12.

## 🛠️ Pasos de Instalación

### 1. Prerrequisitos

Primero, verificamos que tengamos los headers del kernel instalados:

```bash
# Verificar versión del kernel
uname -r
# Salida: 6.12.38+kali-amd64

# Verificar headers instalados
dpkg -l | grep -E "linux-headers|linux-kbuild" | grep 6.12
```

Si no están instalados:
```bash
sudo apt update
sudo apt install linux-headers-$(uname -r) linux-kbuild-$(uname -r)
```

### 2. Clonar los Repositorios

```bash
# Directorio principal del proyecto
cd ~
git clone https://github.com/PXDiv/Div-Acer-Manager-Max.git

# Entrar al proyecto
cd Div-Acer-Manager-Max

# Clonar los drivers Linuwu-Sense (fork de Div)
git clone --depth=1 https://github.com/PXDiv/Div-Linuwu-Sense.git Linuwu-Sense
```

### 3. Parchear el Código para Kernel 6.12

El código original requiere kernel 6.13+ debido a cambios en la API `platform_profile`. Necesitamos hacer los siguientes cambios en el archivo `Linuwu-Sense/src/linuwu_sense.c`:

#### Cambio 1: Después de la línea 2459, agregar funciones wrapper para kernel 6.12

```c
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
#endif
```

#### Cambio 2: En la función `acer_platform_profile_setup` (alrededor de línea 2500)

Reemplazar el bloque de código para kernel <6.13:

```c
#else
            // Para kernel 6.12, usamos la API antigua
            acer_platform_profile_handler.profile_get = acer_platform_profile_get_wrapper;
            acer_platform_profile_handler.profile_set = acer_platform_profile_set_wrapper;
            int err = platform_profile_register(&acer_platform_profile_handler);
            if (err == 0) {
                platform_profile_device = &device->dev;
                platform_profile_support = true;
#endif
                pr_info("Platform profile registered successfully on attempt %d\n", retry + 1);
```

#### Cambio 3: En la función `acer_thermal_profile_change` (alrededor de línea 2634)

Reemplazar la llamada a `platform_profile_notify`:

```c
#if LINUX_VERSION_CODE >= KERNEL_VERSION(6,13,0)
        platform_profile_notify(platform_profile_device);
#else
        platform_profile_notify();
#endif
```

### 4. Compilar el Módulo

```bash
cd ~/Div-Acer-Manager-Max/Linuwu-Sense
make clean
make
```

Deberías ver algo como:
```
CC [M]  /home/ragsam/Div-Acer-Manager-Max/Linuwu-Sense/src/linuwu_sense.o
...
LD [M]  /home/ragsam/Div-Acer-Manager-Max/Linuwu-Sense/src/linuwu_sense.ko
BTF [M] /home/ragsam/Div-Acer-Manager-Max/Linuwu-Sense/src/linuwu_sense.ko
```

### 5. Instalar el Módulo y DAMX

```bash
cd ~/Div-Acer-Manager-Max

# Hacer el script ejecutable
chmod +x scripts/local-setup.sh

# Ejecutar la instalación (requiere sudo)
sudo ./scripts/local-setup.sh
```

Selecciona la opción 1 para instalar todo (drivers + DAMX).

### 6. Verificar la Instalación

```bash
# Verificar que el módulo esté cargado
lsmod | grep linuwu_sense

# Verificar el servicio
sudo systemctl status damx-daemon

# Verificar que el dispositivo fue detectado
dmesg | tail -20 | grep -i "acer\|linuwu"
```

### 7. Ejecutar DAMX

Después de reiniciar o cerrar sesión e iniciar de nuevo (para que el usuario sea agregado al grupo):

```bash
# Ejecutar desde el menú de aplicaciones o:
/opt/damx/DivAcerManagerMax
```

## 🔧 Solución de Problemas

### Si el módulo no se carga:

1. **Secure Boot habilitado**: Debes deshabilitarlo en la BIOS/UEFI
2. **Conflicto con acer_wmi**: El instalador debería blacklistearlo automáticamente

### Si DAMX muestra "Unknown Model":

Según el FAQ del proyecto, puedes intentar:
1. Abrir el Internals Manager en la GUI
2. Probar con parámetros: `nitro_v4` o `predator_v4`
3. Opcionalmente agregar `enable_all` para habilitar todas las características

### Si necesitas desinstalar:

```bash
cd ~/Div-Acer-Manager-Max
sudo ./scripts/local-setup.sh
# Seleccionar opción 3 (Uninstall)
```

## 📝 Notas Importantes

1. **Kernel 6.13+**: Cuando actualices a kernel 6.13 o superior, no necesitarás estos parches
2. **Actualizaciones**: Ten cuidado al actualizar el repositorio, podrías perder los parches
3. **Respaldo**: Guarda una copia del archivo parcheado `linuwu_sense.c`

## 🔗 Referencias

- [Div-Acer-Manager-Max](https://github.com/PXDiv/Div-Acer-Manager-Max)
- [Linuwu-Sense Original](https://github.com/0x7375646F/Linuwu-Sense)
- [Div-Linuwu-Sense Fork](https://github.com/PXDiv/Div-Linuwu-Sense)

## ⚠️ Advertencia

Este parche es una solución temporal para kernel 6.12. Los desarrolladores recomiendan usar kernel 6.13+ para soporte oficial completo.

---

### Creado durante la instalación el 25 de Agosto 2024
### Por: Usuario con asistencia de Claude AI