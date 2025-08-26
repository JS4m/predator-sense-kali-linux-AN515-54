# 🎮 Predator Sense for Kali Linux - Acer Nitro 5 AN515-54

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
[![Kernel Support](https://img.shields.io/badge/Kernel-6.12+-green.svg)](https://kernel.org/)
[![Hardware](https://img.shields.io/badge/Hardware-Acer_AN515--54-red.svg)](https://www.acer.com/)

**Automated installer for DAMX (Div Acer Manager Max) with fan control on Acer Nitro 5 AN515-54 running Kali Linux with kernel 6.12.**

This project provides a complete solution to install and configure advanced laptop controls including fan speed, thermal profiles, battery management, and more on Acer Nitro 5 AN515-54 laptops running Kali Linux.

![DAMX Screenshot](https://github.com/user-attachments/assets/a60898a6-a2b8-432e-b5a2-8d0a45c63484)

## ✨ Features

- 🌡️ **Manual & Automatic Fan Control** - Full control over CPU and GPU fans
- 🔋 **Thermal Profiles** - Eco, Silent, Balanced, Performance, Turbo modes
- ⚡ **Performance Management** - Automatic profile switching based on power source
- 🔌 **Battery Controls** - Battery charge limiter and calibration
- 💡 **Backlight Control** - Keyboard backlight timeout settings
- 🎵 **Boot Settings** - Control boot animations and sounds
- 📊 **Real-time Monitoring** - Live system information display
- 🖥️ **Modern GUI** - Clean Avalonia-based interface

## 🖥️ System Requirements

- **OS**: Kali Linux (tested on 2024.x)
- **Kernel**: 6.12+ (includes compatibility patches for 6.12.x)
- **Hardware**: Acer Nitro 5 AN515-54
- **Dependencies**: Build tools, kernel headers (auto-installed)

## 🚀 Quick Installation

### One-Line Install
```bash
curl -fsSL https://raw.githubusercontent.com/[YOUR_USERNAME]/predator-sense-kali-linux-AN515-54/main/install.sh | bash
```

### Manual Installation
```bash
git clone https://github.com/[YOUR_USERNAME]/predator-sense-kali-linux-AN515-54.git
cd predator-sense-kali-linux-AN515-54
chmod +x install.sh
./install.sh
```

### Quick Install (Minimal)
```bash
chmod +x quick-install.sh
./quick-install.sh
```

## 📦 What Gets Installed

1. **Linuwu-Sense Drivers** - Custom kernel module with kernel 6.12 compatibility patches
2. **DAMX Daemon** - Background service for hardware communication
3. **DAMX GUI** - Modern desktop application for control
4. **System Integration** - Systemd services, desktop entries, and permissions

## 🔧 Usage

After installation, you can run DAMX in several ways:

```bash
# Using the created alias
damx

# From applications menu
# Search for "DAMX" or "Div Acer Manager"

# Direct execution
/opt/damx/gui/DivAcerManagerMax
```

## 🛠️ Troubleshooting

### Daemon Issues
```bash
# Check daemon status
sudo systemctl status damx-daemon

# View real-time logs
tail -f /var/log/DAMX_Daemon_Log.log

# Restart daemon
sudo systemctl restart damx-daemon
```

### Module Issues
```bash
# Check if module is loaded
lsmod | grep linuwu_sense

# Check module parameters
cat /sys/module/linuwu_sense/parameters/nitro_v4

# Manually reload module
sudo rmmod linuwu_sense
sudo modprobe linuwu_sense nitro_v4=1
```

### Unknown Model Detection
If your laptop shows as "Unknown Model":
1. Open DAMX GUI
2. Go to Internals Manager
3. Try parameters: `nitro_v4` or `predator_v4`
4. Optionally add `enable_all` for all features

## 🔄 Kernel Compatibility

This installer includes custom patches for kernel 6.12 compatibility:

- **Kernel 6.13+**: Uses native platform_profile_ops API
- **Kernel 6.12**: Uses compatibility wrapper with platform_profile_handler
- **Secure Boot**: Must be disabled for unsigned module loading

## 📁 Project Structure

```
predator-sense-kali-linux-AN515-54/
├── install.sh                 # Main installer script
├── quick-install.sh           # Quick installer (minimal checks)
├── patches/                   # Kernel compatibility patches
│   ├── kernel-6.12-compat.py # Python patcher for kernel 6.12
│   └── README.md             # Patch documentation
├── config/                   # Configuration files
│   └── linuwu_sense.conf     # Module parameters
├── docs/                     # Documentation
│   ├── INSTALLATION.md       # Detailed installation guide
│   ├── BACKUP.md             # Backup and restore guide
│   └── TROUBLESHOOTING.md    # Common issues and solutions
└── scripts/                  # Utility scripts
    ├── backup.sh             # Create system backup
    ├── restore.sh            # Restore from backup
    └── uninstall.sh          # Remove installation
```

## 🗂️ Backup & Restore

### Create Backup
```bash
./scripts/backup.sh
```

### Restore After Format
```bash
./scripts/restore.sh /path/to/backup
```

## 🚫 Uninstallation

```bash
./scripts/uninstall.sh
```

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Test your changes on Acer AN515-54
4. Submit a pull request

## 📄 License

This project is licensed under the GPL v3 License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Div Sharp](https://github.com/PXDiv) - Original DAMX project
- [0x7375646F](https://github.com/0x7375646F) - Original Linuwu-Sense drivers
- [Acer Community](https://community.acer.com/) - Hardware specifications and support

## ⚠️ Disclaimer

This software modifies kernel modules and system settings. While tested on Acer AN515-54, use at your own risk. Always backup your system before installation.

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/[YOUR_USERNAME]/predator-sense-kali-linux-AN515-54/issues)
- **Discussions**: [GitHub Discussions](https://github.com/[YOUR_USERNAME]/predator-sense-kali-linux-AN515-54/discussions)
- **Wiki**: [Project Wiki](https://github.com/[YOUR_USERNAME]/predator-sense-kali-linux-AN515-54/wiki)

---

<div align="center">

**⭐ If this helped you, please star the repository! ⭐**

Made with ❤️ for the Acer Gaming Community

</div>