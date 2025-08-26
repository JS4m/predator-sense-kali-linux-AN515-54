#!/bin/bash

# DAMX System Backup Script
# Creates a complete backup of DAMX installation and configuration

set -e

BACKUP_DIR="$HOME/DAMX_BACKUP_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo "Creating DAMX system backup in: $BACKUP_DIR"

# Backup configuration files
echo "Backing up configuration files..."
sudo cp /etc/modprobe.d/linuwu_sense.conf "$BACKUP_DIR/" 2>/dev/null || echo "No modprobe config found"
sudo cp /etc/systemd/system/damx-daemon.service "$BACKUP_DIR/" 2>/dev/null || echo "No systemd service found"
sudo cp /usr/share/applications/damx.desktop "$BACKUP_DIR/" 2>/dev/null || echo "No desktop file found"
sudo cp /etc/tmpfiles.d/linuwu_sense.conf "$BACKUP_DIR/" 2>/dev/null || echo "No tmpfiles config found"

# Backup installation directory
echo "Backing up DAMX installation..."
if [ -d "/opt/damx" ]; then
    sudo cp -r /opt/damx "$BACKUP_DIR/opt_damx_backup/"
else
    echo "No DAMX installation found in /opt/damx"
fi

# Backup source code if available
echo "Backing up source code..."
if [ -d "$HOME/acer-fan-control-install" ]; then
    cp -r "$HOME/acer-fan-control-install" "$BACKUP_DIR/source_code/"
elif [ -d "$HOME/Div-Acer-Manager-Max" ]; then
    cp -r "$HOME/Div-Acer-Manager-Max" "$BACKUP_DIR/source_code/"
else
    echo "No source code directory found"
fi

# Create system information file
echo "Gathering system information..."
cat > "$BACKUP_DIR/system_info.txt" << EOF
Backup Date: $(date)
Hostname: $(hostname)
Kernel Version: $(uname -a)
Distribution: $(cat /etc/os-release | grep PRETTY_NAME | cut -d'=' -f2 | tr -d '"')
Hardware: $(dmidecode -s system-product-name 2>/dev/null || echo "Unknown")
EOF

# Module information
lsmod | grep -E "linuwu|acer" > "$BACKUP_DIR/loaded_modules.txt" 2>/dev/null || echo "No relevant modules loaded" > "$BACKUP_DIR/loaded_modules.txt"

# Module parameters
if [ -f "/sys/module/linuwu_sense/parameters/nitro_v4" ]; then
    cat /sys/module/linuwu_sense/parameters/nitro_v4 > "$BACKUP_DIR/nitro_v4_param.txt"
else
    echo "N/A" > "$BACKUP_DIR/nitro_v4_param.txt"
fi

# Daemon status
sudo systemctl status damx-daemon --no-pager > "$BACKUP_DIR/daemon_status.txt" 2>/dev/null || echo "Daemon not found" > "$BACKUP_DIR/daemon_status.txt"

# Recent logs
if [ -f "/var/log/DAMX_Daemon_Log.log" ]; then
    tail -100 /var/log/DAMX_Daemon_Log.log > "$BACKUP_DIR/recent_logs.txt"
else
    echo "No logs found" > "$BACKUP_DIR/recent_logs.txt"
fi

# Create restore script
cat > "$BACKUP_DIR/restore.sh" << 'EOF'
#!/bin/bash
echo "DAMX Restore Script"
echo "==================="
echo "This will restore DAMX from backup."
echo "Make sure you have the predator-sense-kali-linux-AN515-54 installer first!"
echo ""
read -p "Continue with restore? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    exit 1
fi

# Restore configuration files
echo "Restoring configuration files..."
[ -f "linuwu_sense.conf" ] && sudo cp linuwu_sense.conf /etc/modprobe.d/
[ -f "damx-daemon.service" ] && sudo cp damx-daemon.service /etc/systemd/system/
[ -f "damx.desktop" ] && sudo cp damx.desktop /usr/share/applications/
[ -f "linuwu_sense.conf" ] && sudo cp linuwu_sense.conf /etc/tmpfiles.d/

# Restore installation if available
if [ -d "opt_damx_backup" ]; then
    echo "Restoring DAMX installation..."
    sudo cp -r opt_damx_backup /opt/damx
    sudo chown -R root:root /opt/damx
    sudo chmod +x /opt/damx/gui/DivAcerManagerMax /opt/damx/daemon/DAMX-Daemon
fi

# Reload systemd and try to start services
sudo systemctl daemon-reload
sudo systemctl enable damx-daemon 2>/dev/null || echo "Could not enable daemon"
sudo systemctl start damx-daemon 2>/dev/null || echo "Could not start daemon"

echo "Restore completed! You may need to:"
echo "1. Reload the linuwu_sense module: sudo modprobe -r linuwu_sense && sudo modprobe linuwu_sense nitro_v4=1"
echo "2. Restart the daemon: sudo systemctl restart damx-daemon"
echo "3. Run DAMX: /opt/damx/gui/DivAcerManagerMax"
EOF

chmod +x "$BACKUP_DIR/restore.sh"

# Create archive
echo "Creating compressed archive..."
tar -czf "$BACKUP_DIR.tar.gz" -C "$HOME" "$(basename "$BACKUP_DIR")"

echo ""
echo "✓ Backup completed successfully!"
echo "  Location: $BACKUP_DIR"
echo "  Archive: $BACKUP_DIR.tar.gz"
echo ""
echo "To restore after formatting:"
echo "  1. Extract: tar -xzf DAMX_BACKUP_*.tar.gz"
echo "  2. Run: ./DAMX_BACKUP_*/restore.sh"
echo "  3. Or use the main installer: ./install.sh"