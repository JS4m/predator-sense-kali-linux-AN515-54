#!/bin/bash

# DAMX Uninstaller Script
# Removes DAMX installation and related components

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}DAMX Uninstaller${NC}"
echo -e "${BLUE}================${NC}"
echo ""
echo -e "${YELLOW}This will completely remove DAMX from your system.${NC}"
echo -e "${YELLOW}The following will be removed:${NC}"
echo "  • DAMX daemon and GUI"
echo "  • Linuwu-sense kernel module"
echo "  • System configuration files"
echo "  • Desktop integration"
echo ""

read -p "Are you sure you want to continue? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Uninstallation cancelled."
    exit 0
fi

echo ""
echo -e "${BLUE}Starting uninstallation...${NC}"

# Stop and disable daemon
echo -e "${YELLOW}Stopping DAMX daemon...${NC}"
sudo systemctl stop damx-daemon 2>/dev/null || echo "Daemon not running"
sudo systemctl disable damx-daemon 2>/dev/null || echo "Daemon not enabled"

# Remove systemd service file
echo -e "${YELLOW}Removing systemd service...${NC}"
sudo rm -f /etc/systemd/system/damx-daemon.service
sudo systemctl daemon-reload

# Unload kernel module
echo -e "${YELLOW}Unloading kernel module...${NC}"
sudo rmmod linuwu_sense 2>/dev/null || echo "Module not loaded"

# Remove module configuration
echo -e "${YELLOW}Removing module configuration...${NC}"
sudo rm -f /etc/modprobe.d/linuwu_sense.conf
sudo rm -f /etc/modules-load.d/linuwu_sense.conf

# Remove blacklist for acer_wmi (restore original driver)
echo -e "${YELLOW}Restoring original acer_wmi driver...${NC}"
sudo rm -f /etc/modprobe.d/blacklist-acer_wmi.conf
sudo modprobe acer_wmi 2>/dev/null || echo "Could not load acer_wmi"

# Remove tmpfiles configuration
echo -e "${YELLOW}Removing tmpfiles configuration...${NC}"
sudo rm -f /etc/tmpfiles.d/linuwu_sense.conf

# Remove DAMX installation directory
echo -e "${YELLOW}Removing DAMX installation...${NC}"
sudo rm -rf /opt/damx

# Remove desktop integration
echo -e "${YELLOW}Removing desktop integration...${NC}"
sudo rm -f /usr/share/applications/damx.desktop
sudo rm -f /usr/share/icons/hicolor/256x256/apps/damx.png
sudo rm -f /usr/local/bin/damx

# Remove user from linuwu_sense group
echo -e "${YELLOW}Removing user from linuwu_sense group...${NC}"
if getent group linuwu_sense >/dev/null 2>&1; then
    sudo gpasswd -d "$USER" linuwu_sense 2>/dev/null || echo "User not in group"
    sudo groupdel linuwu_sense 2>/dev/null || echo "Could not remove group"
fi

# Remove installed kernel module
echo -e "${YELLOW}Removing installed kernel modules...${NC}"
MODULE_DIR="/lib/modules/$(uname -r)/kernel/drivers/platform/x86"
sudo rm -f "$MODULE_DIR/linuwu_sense.ko"
sudo depmod -a

# Remove aliases from shell configs
echo -e "${YELLOW}Removing shell aliases...${NC}"
if [ -f "$HOME/.bashrc" ]; then
    sed -i '/alias damx=/d' "$HOME/.bashrc" 2>/dev/null || true
fi
if [ -f "$HOME/.zshrc" ]; then
    sed -i '/alias damx=/d' "$HOME/.zshrc" 2>/dev/null || true
fi

# Remove logs
echo -e "${YELLOW}Removing logs...${NC}"
sudo rm -f /var/log/DAMX_Daemon_Log.log

# Clean up source code (optional)
echo ""
read -p "Remove source code directories? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf "$HOME/acer-fan-control-install" 2>/dev/null || true
    rm -rf "$HOME/Div-Acer-Manager-Max" 2>/dev/null || true
    rm -rf "$HOME/predator-sense-kali-linux-AN515-54" 2>/dev/null || true
    echo "Source code directories removed"
fi

# Clean up installer files
read -p "Remove installer files and documentation? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -f "$HOME/install_acer_fan_control_AN515-54.sh" 2>/dev/null || true
    rm -f "$HOME/QUICK_INSTALL_ACER_AN515-54.sh" 2>/dev/null || true
    rm -f "$HOME/DAMX_AN515-54_INFO.txt" 2>/dev/null || true
    rm -f "$HOME/INSTALACION_ACER_FAN_CONTROL.md" 2>/dev/null || true
    rm -f "$HOME/DAMX_BACKUP_CONFIG.md" 2>/dev/null || true
    echo "Installer files removed"
fi

echo ""
echo -e "${GREEN}✓ DAMX uninstallation completed successfully!${NC}"
echo ""
echo -e "${BLUE}System status:${NC}"
echo "  • DAMX daemon: Stopped and removed"
echo "  • Kernel module: Unloaded and removed"  
echo "  • Configuration: Cleaned up"
echo "  • Desktop integration: Removed"
echo ""
echo -e "${YELLOW}Note:${NC} You may want to reboot to ensure all changes take effect."
echo -e "${YELLOW}The original acer_wmi driver should now be available.${NC}"
echo ""
echo "To reinstall in the future, run the installer script again."