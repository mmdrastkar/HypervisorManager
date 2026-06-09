# HypervisorManager

![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?logo=windows&logoColor=white)
![Version](https://img.shields.io/badge/Version-2.0-brightgreen)
![License](https://img.shields.io/badge/License-MIT-green)
![Type](https://img.shields.io/badge/Type-Batch%20Script-blue)
![Admin](https://img.shields.io/badge/Requires-Administrator-orange)

> A lightweight Windows batch utility to toggle the Hypervisor Platform (VT-x) between **Local AI mode** and **VMware Workstation / PNETLab mode** — no rebooting into BIOS required.

---

## The Problem

**Windows Hypervisor Platform (Hyper-V)** and **VMware Workstation** both need exclusive access to CPU virtualization extensions (VT-x / VT-d). They cannot run at the same time on the same boot.

| Scenario | Requirement |
|---|---|
| Running Ollama, LM Studio, Docker, WSL2 | Hyper-V must be **ON** |
| Running PNETLab or GNS3 on VMware Workstation | Hyper-V must be **OFF** |

Switching between these modes normally means manually running `bcdedit` in an admin terminal every time and remembering the exact syntax. **HypervisorManager** wraps that into a clean, menu-driven tool.

---

## Preview

```
  ================================================================

    H Y P E R V I S O R   M A N A G E R
    v2.0  |  github.com/mmdrastkar/HypervisorManager
    Toggle VT-x : AI Mode <-> VMware / PNETLab Mode

  ================================================================

    System  :  Windows 11 Pro  (Build 22631)

    Mode    :  [ ## AI MODE ## ]       Hypervisor ENABLED

  ────────────────────────────────────────────────────────────

    [1]  Enable Hypervisor     -  Local AI  /  WSL2  /  Docker
    [2]  Disable Hypervisor    -  PNETLab   /  VMware Workstation
    [3]  Status and Details
    [4]  About
    [0]  Exit

  ────────────────────────────────────────────────────────────
```

---

## Features

- **Auto UAC Elevation** — no need to right-click; prompts automatically
- **Live Mode Display** — shows current state (AI Mode / VMware Mode) on every load
- **ANSI Color Output** — color-coded status, success, and error messages
- **Windows Info Header** — displays your Windows edition and build number
- **Change Logging** — every switch is timestamped to `HVM_changes.log`
- **Safe Restart Prompt** — 10-second countdown with key-press cancel
- **About Page** — built-in explanation of why the tool exists and how it works

---

## Compatibility

| Feature | Hypervisor ON (AI Mode) | Hypervisor OFF (VMware Mode) |
|---|:---:|:---:|
| WSL2 | ✅ | ❌ |
| Docker Desktop | ✅ | ❌ |
| Ollama / LM Studio / Jan AI | ✅ | ❌ |
| Android Emulator (AVD) | ✅ | ❌ |
| Hyper-V Virtual Machines | ✅ | ❌ |
| VMware Workstation | ⚠️ Compatibility mode | ✅ Full VT-x |
| PNETLab on VMware | ❌ | ✅ |
| GNS3 with VMware backend | ❌ | ✅ |
| EVE-NG | ❌ | ✅ |

---

## Requirements

- Windows 10 or Windows 11
- Administrator privileges (auto-prompted via UAC)
- No third-party dependencies

---

## Usage

1. Download `HypervisorManager.bat`
2. Double-click it — UAC will prompt automatically
3. Choose your mode from the menu
4. Restart when prompted

> **No installation needed.** The script and its log file (`HVM_changes.log`) live in the same folder.

---

## How It Works

HypervisorManager calls `bcdedit` — Windows' built-in Boot Configuration Data editor — to change the hypervisor launch type in the active boot entry:

**Enable (AI Mode)**
```
bcdedit /set hypervisorlaunchtype auto
```

**Disable (VMware Mode)**
```
bcdedit /set hypervisorlaunchtype off
```

The change is written to the BCD store and takes effect on the **next system restart**. The script does not modify any registry keys, install any drivers, or make any other system changes.

---

## Change Log

| Version | Changes |
|---|---|
| 2.0 | Auto UAC elevation, ANSI inline colors, Windows build info, change logging, cancel-restart countdown, About page |
| 1.0 | Initial release — basic menu, enable/disable/status |

---

## FAQ

**Q: Do I need to be an administrator?**  
Yes. Writing to the BCD store requires elevated privileges. HypervisorManager handles the UAC prompt automatically when you double-click it.

**Q: Will this affect my other boot entries?**  
No. The script targets `{current}` — only the currently active boot entry.

**Q: Can I run this inside a VM?**  
The script will run but `bcdedit` changes inside a VM don't affect the host's hypervisor state. Run it on your physical Windows host.

**Q: I switched mode but VMware still won't work.**  
Make sure you restarted after applying the change. A full shutdown and power-on is recommended over a fast restart.

**Q: Where is the log file saved?**  
In the same folder as `HypervisorManager.bat`, as `HVM_changes.log`.

---

## Disclaimer

This tool modifies Windows Boot Configuration Data using the built-in `bcdedit` utility. While the change is easily reversible, use it on your own system responsibly. Always ensure you have a known-good restart path before applying changes.

---

## License

MIT © Mohammad Rastkar  
See [LICENSE](LICENSE) for details.
