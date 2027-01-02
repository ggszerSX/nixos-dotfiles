
# nixos-dotfiles

> **Disclaimer:** This repo is built entirely with the help of AI. I have created this repo for my private use. Anyone with the exact same laptop (ASUS FX607VUR) can clone this. The README doubles as a context prompt for your preferred AI.
>
> This has many ASUS-specific tools like `asusctl`, fixed suspend issues, and wakeup-after-suspend for ASUS specifically.
>
> I am not obligated in any way to keep this repo updated, but this can help fellow gaming laptop owners looking at how I fixed the problems I faced.

---

Declarative NixOS configuration and user dotfiles for an **ASUS TUF Gaming F16 (`FX607VU`)**, managed with NixOS Flakes, Home Manager, and out-of-store symlinks (`mkOutOfStoreSymlink`).

---

## 1. System Overview

* **Laptop:** ASUS TUF Gaming F16 (`FX607VU`)
* **OS:** NixOS (`26.11`, flake-based config in `~/nixos-dotfiles`)
* **Kernel:** Linux `7.4.0`
* **Bootloader:** Limine (UEFI)
* **Graphics Hardware:**
  * **iGPU:** Intel (`0000:00:02.0` → `/dev/dri/by-path/pci-0000:00:02.0-card`)
  * **dGPU:** NVIDIA GeForce RTX 4050 Laptop GPU (`0000:01:00.0` → `/dev/dri/by-path/pci-0000:01:00.0-card`)
* **Wayland Compositor:** `umbriel` (with Noctalia control centre)
* **Session:** TTY autologin (`services.getty.autologinUser`) → fish → `exec umbriel`
* **Primary Browser:** `brave-origin`
* **Shell:** Fish (rebuild via `nrs`)
* **Gaming:** Steam, Lutris, Heroic, GameMode, MangoHud, `nvidia-offload`

---

## 2. Repository Structure (`~/nixos-dotfiles`)

| Path | Purpose |
| :--- | :--- |
| `flake.nix` | Declares flake inputs (`nixpkgs`, `home-manager`, `fx607-wake`, `cardwire`, `umbriel`, `sonora`). |
| `flake.lock` | Pins exact revisions for all flake inputs. |
| `hosts/nixos-btw/configuration.nix` | Base NixOS config (Limine, NVIDIA prime/offload, Steam, GameMode, printing). |
| `hosts/nixos-btw/desktop.nix` | Desktop config: GTK settings, fonts, Bluetooth, UPower, `cardwired`, suspend/wake fixes, umbriel env. |
| `modules/home.nix` | Home Manager config using `mkOutOfStoreSymlink` for live-editable dotfiles. |
| `dotfiles/config/` | Symlinked user configs (`umbriel`, `fastfetch`, `kitty`, `luciole`, `fish`, `waybar`, `noctalia`, `Code/User`). |
| `dotfiles/state/noctalia/` | Symlinked Noctalia state/settings. |
| `dotfiles/boot/` | Limine wallpaper. |
| `.gitignore` | Ignores Noctalia runtime churn, plugin repos, `hardware-configuration.nix`. |

---

## 3. Quick Start / Fresh Install

### Prerequisites
- NixOS 26.11 installed (UEFI, GPT)
- `/etc/nixos/hardware-configuration.nix` generated (via `nixos-generate-config` or the installer)

### Pull and build
```fish
git clone https://github.com/ggszerSX/nixos-dotfiles.git ~/nixos-dotfiles
cd ~/nixos-dotfiles
sudo nixos-rebuild switch --impure --flake path:/home/hrittik/nixos-dotfiles#nixos-btw
```

### Roll back to a frozen baseline
```fish
cd ~/nixos-dotfiles
git checkout perfect-v2-preinstalled-apps-fixes
sudo nixos-rebuild switch --impure --flake path:/home/hrittik/nixos-dotfiles#nixos-btw
```

> **Note:** The `--impure` flag is required because `configuration.nix` imports `/etc/nixos/hardware-configuration.nix` (absolute path outside the flake). On a new drive/partition layout, regenerate `/etc/nixos/hardware-configuration.nix` before rebuilding. Ignored runtime files (Noctalia JSON churn, plugin repos) and app data outside `dotfiles/` (browser profiles, game saves) are not stored in Git.

---

## 4. Fish Shell Helpers (`~/.config/fish/config.fish`)

| Command | Action |
| :--- | :--- |
| `nrs` | Runs `sudo nixos-rebuild switch --impure --flake path:/home/hrittik/nixos-dotfiles#nixos-btw $argv` |
| `home` | Opens `~/nixos-dotfiles/modules/home.nix` in VS Code |
| `desktop` | Opens `~/nixos-dotfiles/hosts/nixos-btw/desktop.nix` in VS Code |
| `nixconf` | Opens `~/nixos-dotfiles/hosts/nixos-btw/configuration.nix` in VS Code |
| `flakeconf` | Opens `~/nixos-dotfiles/flake.nix` in VS Code |
| `umbrielconf` | Opens `~/.config/umbriel/config.toml` in VS Code |
| `fishconf` | Opens `~/.config/fish/config.fish` in VS Code |
| `noctaliaconf` | Opens `~/.local/state/noctalia/settings.toml` in VS Code |
| `ff` | Runs `fastfetch` |
| `noturbo` | Toggles `/sys/devices/system/cpu/intel_pstate/no_turbo` |

Autologin block (top of `config.fish`):
```fish
if test -z "$WAYLAND_DISPLAY"
  and test "$XDG_VTNR" = "1"
  and not pgrep -x umbriel >/dev/null
  exec umbriel
end
```

---

## 5. System Suspend & Wake Fixes (`FX607VU`)

* **Custom kernel module:** `fx607_gpe02` via `boot.extraModulePackages = [ fx607Wake ];` and `boot.kernelModules = [ "fx607_gpe02" ];`.
* **Udev rules (`services.udev.extraRules`):**
```nix
ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0b05", ATTR{power/wakeup}="enabled"
ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10ec", ATTR{device}=="0xb852", ATTR{d3cold_allowed}="0"
ACTION=="bind", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x030000", TEST=="power/control", ATTR{power/control}="auto"
ACTION=="bind", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x030200", TEST=="power/control", ATTR{power/control}="auto"
```
* **Wi-Fi reload around sleep (`rtw89_8852be`):**
```nix
powerManagement.powerDownCommands = "${pkgs.kmod}/bin/modprobe -r rtw89_8852be";
powerManagement.resumeCommands = "${pkgs.kmod}/bin/modprobe rtw89_8852be";
```

---

## 6. `cardwired` & Kernel 7.4.0 BPF Fix

* **Why `cardwire`:** Replaces `supergfxctl` on NixOS (`asus-linux`) using eBPF LSM hooks instead of unbinding PCI devices.
* **Kernel 7.4.0 crash:** `cardwire-0.12.3` from `nixpkgs` failed with a BPF verifier error (`access beyond struct mnt_idmap at off 296 size 8`).
* **Fix:** Added `cardwire.url = "github:OpenGamingCollective/cardwire";` to `flake.nix`, pinned `cardwire` at `af4e61e440d0dbe9884fe6502cc83988126b3793`, and set `experimental_nvidia_block = true`.

---

## 7. NVIDIA Driver Loading (Root Cause & Fix)

### What broke:
`nvidia-smi` disappeared and the RTX 4050 fell back to nouveau because `services.xserver.videoDrivers` was changed to `[ "modesetting" ]` and later commented out. In NixOS, `hardware.nvidia` only installs the NVIDIA kernel module and `nvidia-smi` when `"nvidia"` is in `services.xserver.videoDrivers`.

### What works:
- `services.xserver.videoDrivers = [ "nvidia" ];` (works for Wayland without needing Xorg enabled — XWayland handles X11 apps inside umbriel).
- `open = true;` (uses NVIDIA's official open kernel modules with proprietary GSP firmware and CUDA/Vulkan/DLSS libraries — recommended for RTX 40-series).
- No need for `hardware.graphics.extraPackages` or `boot.kernelModules = [ "nvidia_uvm" ]` when `videoDrivers = [ "nvidia" ]` is set.

---

## 8. Hybrid GPU D3cold Runtime Suspend (Working Config)

### What works:
Enabling `modesetting.enable = true;`, `powerManagement.enable = true;`, and `powerManagement.finegrained = true;` inside `hardware.nvidia` (alongside the `NVreg_DynamicPowerManagement=0x03` modprobe rules in `desktop.nix`) gives both `nvidia-smi` and D3cold suspend.

**`configuration.nix`:**
```nix
services.xserver.videoDrivers = [ "nvidia" ];

hardware.graphics.enable = true;
hardware.nvidia = {
  modesetting.enable = true;
  powerManagement.enable = true;
  powerManagement.finegrained = true;
  open = true;
  package = config.boot.kernelPackages.nvidiaPackages.stable;
  prime = {
    offload.enable = true;
    enableOffloadCmd = true;
    intelBusId = "PCI:0:2:0";
    nvidiaBusId = "PCI:1:0:0";
  };
};
```

**`desktop.nix`:**
```nix
boot.extraModprobeConfig = ''
  options nvidia NVreg_DynamicPowerManagement=0x03
  options nvidia NVreg_DynamicPowerManagementVideoMemoryThreshold=0
  options nvidia NVreg_PreserveVideoMemoryAllocations=1
'';
```

**Why `0x03`:** `hardware.nvidia.powerManagement.finegrained = true` writes `0x02` (Turing-era). The `boot.extraModprobeConfig` is read after the NixOS-generated file, so `0x03` (Ampere+/Ada) wins.

---

## 9. Autologin & DRM Card Numbering (Final Fix)

### What broke autologin (2 causes):
1. **X11 Display Manager override:** Having `services.xserver.enable = true;` caused NixOS to start a display manager on TTY1, overriding `services.getty.autologinUser`.
2. **DRM card node shift:** Toggling `nvidia-drm` modesetting shifts the Intel iGPU and NVIDIA dGPU card numbers (e.g. Intel goes from `card1` → `card2`), breaking hardcoded `WLR_DRM_DEVICES` paths.

### Final fixes:
- **`configuration.nix`:** Keep `services.xserver.enable = true;` **commented out** while keeping `services.xserver.videoDrivers = [ "nvidia" ];`.
- **`desktop.nix`:** Use the persistent by-path symlink instead of a fixed card number:
```nix
systemd.user.services.umbriel.environment = {
  WLR_DRM_DEVICES = "/dev/dri/by-path/pci-0000:00:02.0-card";
  __GLX_VENDOR_LIBRARY_NAME = "mesa";
  __EGL_VENDOR_LIBRARY_FILENAMES = "/run/opengl-driver/share/glvnd/egl_vendor.d/50_mesa.json";
  VK_ICD_FILENAMES = "/run/opengl-driver/share/vulkan/icd.d/intel_icd.x86_64.json";
  LIBVA_DRIVER_NAME = "iHD";
  DRI_PRIME = "0";
};
```

The `by-path` symlink is stable regardless of card numbering changes.

---

## 10. Gaming Setup

| Tool | Purpose |
| :--- | :--- |
| `nvidia-offload` | Wrapper that sets `__NV_PRIME_RENDER_OFFLOAD=1` + NVIDIA env vars. Prefix any command: `nvidia-offload steam` |
| `programs.gamemode.enable` | CPU performance mode (`gamemoderun`) |
| `mangohud` | FPS/GPU temp overlay |
| `hardware.graphics.enable32Bit` | 32-bit OpenGL/Vulkan for older games |
| `programs.steam` + `proton-ge-bin` | Steam + GE-Proton |
| `lutris` / `heroic` | Non-Steam launchers (Epic, GOG, etc.) |

**Lutris:** Use **Wine 11 WoW 64** runner (handles 32-bit apps without `i686` libs on NixOS). Enable "NVIDIA Prime Render Offload" in System Options.

**Steam launch options:**
```
nvidia-offload %command%
```

---

## 11. Limine Bootloader

```nix
boot.loader.limine = {
  enable = true;
  efiSupport = true;
  maxGenerations = 10;
  style = {
    wallpapers = [ "/home/hrittik/nixos-dotfiles/dotfiles/boot/1993410.png" ];
    backdrop = "1e1e2e";
    graphicalTerminal = {
      palette = "45475a;f38ba8;a6e3a1;f9e2af;89b4fa;f5c2e7;94e2d5;cdd6f4";
      brightPalette = "585b70;f38ba8;a6e3a1;f9e2af;89b4fa;f5c2e7;94e2d5;cdd6f4";
      foreground = "cdd6f4";
      brightForeground = "cdd6f4";
      background = "991e1e2e";
      brightBackground = "991e1e2e";
    };
  };
};
```

If the NixOS module fails to install Limine automatically (known ASUS issue):
```fish
sudo limine --install /dev/nvme0n1
```

Remove the old systemd-boot UEFI entry:
```fish
efibootmgr -b 0000 -B   # adjust number to match your systemd-boot entry
```

---

## 12. Printing (HP Smart Tank 580)

```nix
services.printing = {
  enable = true;
  drivers = [ pkgs.hplip ];
};

services.avahi = {
  enable = true;
  nssmdns4 = true;
  openFirewall = true;
};
```

CUPS web UI: `http://localhost:631`

---

## 13. Verification Checklist

```fish
# GPU runtime PM (in hybrid mode, after ~10s idle)
cat /sys/bus/pci/devices/0000:01:00.0/power/control        # → auto
cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_status  # → suspended

# Driver params
cat /proc/driver/nvidia/params | grep DynamicPower
# → DynamicPowerManagement: 3
# → DynamicPowerManagementVideoMemoryThreshold: 0

# Card identity (by-path is stable)
cat /sys/class/drm/card1/device/vendor   # → 0x10de (NVIDIA)
cat /sys/class/drm/card2/device/vendor   # → 0x8086 (Intel)

# Nothing holding dGPU open
sudo lsof /dev/nvidia* /dev/dri/card1 /dev/dri/renderD129

# cardwire status
cardwire list   # → ID 0: Intel (DEFAULT), ID 1: NVIDIA (DISCRETE)

# Symlink checks
readlink -f ~/.config/fish ~/.config/kitty ~/.config/umbriel

# Bootloader
sudo ls /boot/efi/limine/   # → BOOTx64.EFI, limine.so, etc.
```

---

## 14. Changelog

### January 2, 2027
- **Limine bootloader:** Replaced systemd-boot. Catppuccin Mocha theme, custom wallpaper.
- **TTY autologin:** Replaced noctalia-greeter. Boot → TTY1 → fish → `exec umbriel`. No password at boot.
- **NVIDIA driver fix:** `videoDrivers = [ "nvidia" ]` + `modesetting.enable = true` + `finegrained = true` (restores `nvidia-smi` AND D3cold).
- **By-path DRM symlink:** `WLR_DRM_DEVICES` now uses `/dev/dri/by-path/pci-0000:00:02.0-card` (immune to card numbering shifts).
- **Gaming stack:** Steam, Lutris, Heroic, GameMode, MangoHud, `nvidia-offload`, 32-bit graphics.
- **Printing:** CUPS + `hplip` + Avahi for HP Smart Tank 580.
- **VS Code config:** Symlinked `Code/User` (settings, keybindings) + `extensions.txt`.
- **Fish word navigation:** Ctrl+Backspace/Delete kill one word (path-aware), Ctrl+Left/Right move one word.
- **`nix flake update`** — all inputs current as of Jan 1, 2027.

### December 30, 2026
- **GPU D3cold fixed:** `NVreg_DynamicPowerManagement=0x03` via `boot.extraModprobeConfig`, udev `power/control=auto` on bind.
- **Cardwire BPF fix:** Pinned to flake input (bypasses broken nixpkgs 0.12.3).
- **`perfect-v2-preinstalled-apps-fixes` tag:** Frozen working baseline.
- **Noctalia `.gitignore` cleanup.**
- **Sonora** integrated via flake input.
- **Expanded symlinked configs:** `fastfetch`, `kitty`, `luciole`, `fish`.
- **Hardware config:** Moved to `/etc/nixos/` (imported with `--impure`), gitignored from repo.
```

To commit:
```fish
cd ~/nixos-dotfiles
git add README.md
git commit -m "README: full update with Limine, autologin, gaming, NVIDIA fixes"
git push
```

