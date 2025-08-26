# 🔧 Troubleshooting Guide

Common issues and solutions for DAMX on Acer Nitro 5 AN515-54.

## 🚨 Common Issues

### 1. Laptop Shows as "Unknown Model"

**Symptoms:**
- DAMX GUI shows "Unknown Model"
- Limited or no fan control functionality
- Missing features in the interface

**Solutions:**

**Option A: Use Internals Manager**
1. Open DAMX GUI
2. Go to "Internals Manager"
3. Try these parameters:
   - `nitro_v4`
   - `predator_v4`
   - `enable_all` (for all features)

**Option B: Manual Module Reload**
```bash
# Stop daemon
sudo systemctl stop damx-daemon

# Reload module with correct parameters
sudo rmmod linuwu_sense
sudo modprobe linuwu_sense nitro_v4=1 enable_all=1

# Start daemon
sudo systemctl start damx-daemon
```

**Option C: Check Module Parameters**
```bash
# Verify current parameters
cat /sys/module/linuwu_sense/parameters/nitro_v4
cat /sys/module/linuwu_sense/parameters/enable_all

# Should show "Y" for enabled
```

### 2. Daemon Won't Start

**Symptoms:**
- `systemctl status damx-daemon` shows failed
- "linuwu_sense module not found" error
- No response from DAMX GUI

**Solutions:**

**Check Module Status:**
```bash
# Verify module is loaded
lsmod | grep linuwu_sense

# If not loaded, load it
sudo modprobe linuwu_sense nitro_v4=1
```

**Check Daemon Logs:**
```bash
# View recent logs
tail -50 /var/log/DAMX_Daemon_Log.log

# Monitor in real-time
tail -f /var/log/DAMX_Daemon_Log.log
```

**Manual Daemon Restart:**
```bash
sudo systemctl stop damx-daemon
sudo systemctl start damx-daemon
sudo systemctl status damx-daemon
```

### 3. Module Compilation Errors

**Symptoms:**
- Build fails with compilation errors
- "platform_profile_ops" related errors
- Missing kernel headers

**Solutions:**

**Install Kernel Headers:**
```bash
sudo apt update
sudo apt install linux-headers-$(uname -r) linux-kbuild-$(uname -r) build-essential
```

**Verify Kernel Version:**
```bash
uname -r
# Should be 6.12+ for compatibility patches
```

**Clean Rebuild:**
```bash
cd ~/acer-fan-control-install/Div-Acer-Manager-Max/Linuwu-Sense
make clean
make
```

### 4. Secure Boot Issues

**Symptoms:**
- "Key was rejected by service" error
- Module loading fails
- modprobe returns error code 1

**Solutions:**

**Disable Secure Boot:**
1. Reboot and enter BIOS/UEFI
2. Navigate to Security settings
3. Disable Secure Boot
4. Save and reboot

**Alternative - Sign Module (Advanced):**
```bash
# This requires creating and enrolling MOK keys
# Not recommended for beginners
```

### 5. Permission Issues

**Symptoms:**
- Cannot control fans or settings
- "Permission denied" errors
- Features not working despite detection

**Solutions:**

**Check User Groups:**
```bash
groups $USER
# Should include 'linuwu_sense'
```

**Add User to Group:**
```bash
sudo usermod -aG linuwu_sense $USER
# Log out and log back in
```

**Check sysfs Permissions:**
```bash
ls -la /sys/module/linuwu_sense/drivers/platform:acer-wmi/acer-wmi/*/
# Files should be accessible to linuwu_sense group
```

### 6. GUI Won't Launch

**Symptoms:**
- Command not found
- Application crashes on startup
- No GUI window appears

**Solutions:**

**Check Installation:**
```bash
ls -la /opt/damx/gui/DivAcerManagerMax
# Should exist and be executable
```

**Check Dependencies:**
```bash
# Try running with verbose output
/opt/damx/gui/DivAcerManagerMax --help
```

**Reset GUI Settings:**
```bash
# Remove cached settings
rm -rf ~/.config/DAMX/ 2>/dev/null || true
```

### 7. Fan Control Not Working

**Symptoms:**
- Fans always at auto speed
- Manual control has no effect
- Temperature readings missing

**Solutions:**

**Check Available Features:**
```bash
grep "Available features" /var/log/DAMX_Daemon_Log.log
# Should include "fan_speed"
```

**Verify Hardware Paths:**
```bash
find /sys/module/linuwu_sense/ -name "*fan*" -o -name "*thermal*"
```

**Test Manual Control:**
```bash
# Test setting fan to 50%
echo "50" | sudo tee /sys/module/linuwu_sense/drivers/platform:acer-wmi/acer-wmi/nitro_sense/fan_speed
```

## 🔍 Diagnostic Commands

### System Information
```bash
# Hardware info
dmidecode -s system-product-name
dmidecode -s bios-version

# Kernel info
uname -a
cat /proc/version
```

### Module Diagnostics
```bash
# Module information
modinfo linuwu_sense

# Module parameters
find /sys/module/linuwu_sense/parameters/ -type f -exec basename {} \; -exec cat /sys/module/linuwu_sense/parameters/{} \;

# Hardware detection paths
find /sys/module/linuwu_sense/drivers/platform:acer-wmi/acer-wmi/ -type d
```

### Service Diagnostics
```bash
# Service status
systemctl status damx-daemon --no-pager -l

# Service logs
journalctl -u damx-daemon --no-pager -l

# Application logs
cat /var/log/DAMX_Daemon_Log.log | tail -100
```

## 🚑 Emergency Recovery

### Complete Reset
```bash
# Stop everything
sudo systemctl stop damx-daemon
sudo rmmod linuwu_sense 2>/dev/null || true

# Clean install
cd ~/predator-sense-kali-linux-AN515-54
./scripts/uninstall.sh
./install.sh
```

### Restore Original Driver
```bash
# Remove linuwu_sense
sudo rmmod linuwu_sense 2>/dev/null || true
sudo rm -f /etc/modprobe.d/blacklist-acer_wmi.conf

# Load original acer_wmi
sudo modprobe acer_wmi
```

### Kernel Module Debug Mode
```bash
# Load module with debug output
sudo modprobe linuwu_sense nitro_v4=1 debug=1

# Check kernel messages
dmesg | tail -50 | grep -i "linuwu\|acer"
```

## 📞 Getting Help

If none of these solutions work:

1. **Gather System Info:**
   ```bash
   ./scripts/backup.sh  # Creates diagnostic info
   ```

2. **Create GitHub Issue:**
   - Include system information
   - Attach relevant logs
   - Describe exact symptoms
   - Steps already tried

3. **Check Project Wiki:**
   - Known compatibility issues
   - Hardware-specific solutions
   - Community fixes

## ⚠️ Known Limitations

- **Kernel Requirements:** Must be 6.12+ with compatibility patches
- **Secure Boot:** Must be disabled for unsigned modules
- **Hardware Variations:** Some AN515-54 variants may need different parameters
- **Power Management:** Some features may conflict with other power management tools

---

*Last Updated: $(date)*