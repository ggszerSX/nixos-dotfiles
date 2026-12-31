- disclaimer: This repo is built entirely with the help of AI.
- I have created this repo for my private uage. Anyone with the exact same laptop ASUS FX607VUR can clone this. The README doubles as a context prompt for your preferred AI.

- This has many ASUS specific tools like asusctl, fixed suspend issue and wakeup after suspend for asus specifically.

- I am not obligated in any way to keep this repo updated but this can help fellow gaming laptop owners, looking at how I fixed the problems I faced.

##

# nixos-dotfiles

Declarative NixOS configuration and user dotfiles for an **ASUS TUF Gaming F16 (`FX607VU`)**, managed with NixOS Flakes, Home Manager, and out-of-store symlinks (`mkOutOfStoreSymlink`).





## 1. System Overview

* **Laptop:** ASUS TUF Gaming F16 (`FX607VU`)
* **OS:** NixOS (`unstable` / `26.11`, flake-based config in `~/nixos-dotfiles`)
* **Kernel:** Linux `7.4.0`
* **Graphics Hardware:**
  * **iGPU:** Intel (`0000:00:02.0` → `/dev/dri/card2` after modesetting disable, `/dev/dri/renderD128`)
  * **dGPU:** NVIDIA GeForce RTX 4050 Laptop GPU (`0000:01:00.0` → `/dev/dri/card1` after modesetting disable, `/dev/dri/renderD129`)
* **Wayland Compositor:** `umbriel` (with Noctalia control centre)
* **Greeter:** `noctalia-greeter` via `greetd`
* **Primary Browser:** `brave`
* **Shell:** Fish (rebuild via `nrs`)

---

## 2. Repository Structure (`~/nixos-dotfiles`)

| Path | Purpose |
| :--- | :--- |
| `flake.nix` | Declares flake inputs (`nixpkgs`, `home-manager`, `fx607-wake`, `cardwire`, `umbriel`, `noctalia-greeter`, `sonora`). |
| `flake.lock` | Pins exact revisions (e.g., `cardwire` at `af4e61e440d0dbe9884fe6502cc83988126b3793`). |
| `hosts/nixos-btw/configuration.nix` | Base NixOS config (NVIDIA prime/offload, Xserver modesetting, `asusd`). |
| `desktop.nix` | Desktop config: GTK 4.0 settings, fonts (`nerd-fonts`, `noto-fonts`, `noto-fonts-color-emoji`), Bluetooth, UPower, `services.cardwired`, suspend/wake fixes, `greetd`, and `umbriel` env vars. |
| `modules/home.nix` | Home Manager config using `mkOutOfStoreSymlink` for live-editable dotfiles and `sonora` module. |
| `dotfiles/config/` | Symlinked user configs (`umbriel`, `fastfetch`, `kitty`, `luciole`, `fish`). |
| `dotfiles/state/noctalia/` | Symlinked Noctalia state/settings (`settings.toml`, etc.). |
| `.gitignore` | Ignores Noctalia runtime churn and nested plugin repos. |

---

## 3. Quick Start / Fresh Install

### Pull the latest `main` branch
```fish
git clone [https://github.com/ggszerSX/nixos-dotfiles.git](https://github.com/ggszerSX/nixos-dotfiles.git) ~/nixos-dotfiles
cd ~/nixos-dotfiles
sudo nixos-rebuild switch --flake path:/home/hrittik/nixos-dotfiles#nixos-btw

```

### Roll back to the frozen `perfect` baseline

```fish
cd ~/nixos-dotfiles
git checkout perfect
sudo nixos-rebuild switch --flake path:/home/hrittik/nixos-dotfiles#nixos-btw

```

> **Note:** On a new drive/partition layout, copy the newly generated `/etc/nixos/hardware-configuration.nix` into `hosts/nixos-btw/` before rebuilding. Ignored runtime files (Noctalia JSON churn and plugin repos) and app data outside `dotfiles/` (browser profiles, logins, game saves) are not stored in Git.

---

## 4. Fish Shell Helpers (`~/.config/fish/config.fish`)

| Command | Action |
| --- | --- |
| `nrs` | Runs `sudo nixos-rebuild switch --flake path:/home/hrittik/nixos-dotfiles#nixos-btw $argv` |
| `home` | Opens `~/nixos-dotfiles/modules/home.nix` in VS Code |
| `desktop` | Opens `~/nixos-dotfiles/desktop.nix` in VS Code |
| `nixconf` | Opens `~/nixos-dotfiles/config.nix` in VS Code |
| `flakeconf` | Opens `~/nixos-dotfiles/flake.nix` in VS Code |
| `umbrielconf` | Opens `~/.config/umbriel/config.toml` in VS Code |
| `fishconf` | Opens `~/.config/fish/config.fish` in VS Code |
| `noctaliaconf` | Opens `~/.local/state/noctalia/settings.toml` in VS Code |
| `ff` | Runs `fastfetch` |
| `noturbo` | Toggles `/sys/devices/system/cpu/intel_pstate/no_turbo` |

Greeting is set to `nitch`, and `LANG` is exported as `en_IN.UTF-8`.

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
* **Fix:** Added `cardwire.url = "github:OpenGamingCollective/cardwire";` to `flake.nix`, fixed `flake.lock` ownership (`sudo chown $USER:users ~/nixos-dotfiles/flake.lock`), pinned `cardwire` at `af4e61e440d0dbe9884fe6502cc83988126b3793`, and set `experimental_nvidia_block = true`.
* **Power profile conflict fix:** Set `services.power-profiles-daemon.enable = false;` so it does not race `services.asusd.enable = true` on ACPI `platform_profile`.

---

## 7. RTX 4050 D3cold Runtime Suspend & `umbriel` / Greeter Fixes

### Root Causes Fixed

| Problem | Cause | Fix |
| --- | --- | --- |
| Wrong `NVreg_DynamicPowerManagement` | `hardware.nvidia.powerManagement.finegrained = true` hardcodes `0x02` (Turing); Ada Lovelace (RTX 4050) requires `0x03`. | Set `powerManagement.finegrained = false` and write `0x03` via `boot.extraModprobeConfig`. |
| Xorg holding GPU at D0 | `services.xserver.videoDrivers = [ "nvidia" ]` kept the card active. | Changed to `[ "modesetting" ]`. |
| `nvidia-drm` framebuffer keeping dGPU awake | `hardware.nvidia.modesetting.enable = true` blocked D3cold. | Set `hardware.nvidia.modesetting.enable = false`. |
| Card numbering flipped | Disabling `nvidia-drm` modesetting shifted Intel from `card1` → `card2` and NVIDIA to `card1`. | Updated all `WLR_DRM_DEVICES` references to `/dev/dri/card2`. |
| Noctalia Greeter black screen | Without `WLR_DRM_DEVICES`, greetd probed `card1` (NVIDIA without KMS). | Wrapped greetd session command with `env WLR_DRM_DEVICES=/dev/dri/card2`. Removed duplicate custom `umbrielSession`. |

### Final NVIDIA & Desktop Config Snippets

**`configuration.nix`:**

```nix
services.xserver.enable = true;
services.xserver.videoDrivers = [ "modesetting" ];

hardware.graphics.enable = true;
hardware.nvidia = {
  modesetting.enable = false;
  powerManagement.enable = true;
  powerManagement.finegrained = false;
  open = true;
  package = config.boot.kernelPackages.nvidiaPackages.stable;
  prime = {
    offload.enable = true;
    enableOffloadCmd = true;
    intelBusId = "PCI:0:2:0";
    nvidiaBusId = "PCI:1:0:0";
  };
};

services.asusd.enable = true;
services.power-profiles-daemon.enable = false;

```

**`desktop.nix`:**

```nix
boot.extraModprobeConfig = ''
  options nvidia NVreg_DynamicPowerManagement=0x03
  options nvidia NVreg_DynamicPowerManagementVideoMemoryThreshold=0
  options nvidia NVreg_PreserveVideoMemoryAllocations=1
'';

services.greetd.settings.default_session.command =
  "env WLR_DRM_DEVICES=/dev/dri/card2 ${inputs.noctalia-greeter.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/noctalia-greeter-session";

systemd.user.services.umbriel.environment = {
  WLR_DRM_DEVICES = "/dev/dri/card2";
  __GLX_VENDOR_LIBRARY_NAME = "mesa";
  __EGL_VENDOR_LIBRARY_FILENAMES = "/run/opengl-driver/share/glvnd/egl_vendor.d/50_mesa.json";
  VK_ICD_FILENAMES = "/run/opengl-driver/share/vulkan/icd.d/intel_icd.x86_64.json";
  LIBVA_DRIVER_NAME = "iHD";
  DRI_PRIME = "0";
};

```

**`~/.config/umbriel/config.toml` autostart:**

```toml
[general]
autostart = [
  "sh -c 'dbus-update-activation-environment --systemd --all'",
  "noctalia",
  "sh -c 'sleep 5 && rog-control-center &'"
]

```

*(Known limitation: `rog-control-center` tray icon polls NVML periodically, which can prevent D3cold until upstream PR #384 lands.)*

---

## 8. Changelog — December 30, 2026

* **Noctalia `.gitignore` cleanup:** Added runtime churn and nested plugin repos to `.gitignore` and untracked them from Git (keeping local files intact on disk):
* `dotfiles/state/noctalia/screen_time.json`
* `dotfiles/state/noctalia/recently_used.json`
* `dotfiles/state/noctalia/usage_counts.json`
* `dotfiles/state/noctalia/plugins/sources/community/repo`
* `dotfiles/state/noctalia/plugins/sources/official/repo`


* **Created frozen `perfect` Git tag:** Committed the working baseline (`"Perfect"` / tag `perfect`, `"Working"`) and pushed it to `origin` as a permanent rollback point.
* **Installed `sonora`:** Integrated `sonora` via flake input and Home Manager module.
* **Expanded symlinked configs (`mkOutOfStoreSymlink`):** Added `fastfetch`, `kitty`, `luciole`, and `fish` under `dotfiles/config/` and wired them into `modules/home.nix`. Removed Home Manager's leftover `~/.config/fish.backup` after verifying the symlink.
* **Updated Fish config:** Cleaned up duplicate `nrs` definition and added helper functions (`home`, `desktop`, `nixconf`, `flakeconf`).
* **Compositor tweak:** Committed change disabling blur and pushed all commits to `origin/main`.

---

## 9. Verification Checklist

```fish
# GPU runtime PM (in hybrid mode, after ~10s idle)
cat /sys/bus/pci/devices/0000:01:00.0/power/control        # → auto
cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_status  # → suspended

# Driver params
cat /proc/driver/nvidia/params | grep DynamicPower
# → DynamicPowerManagement: 3
# → DynamicPowerManagementVideoMemoryThreshold: 0

# Card identity
cat /sys/class/drm/card1/device/vendor   # → 0x10de (NVIDIA)
cat /sys/class/drm/card2/device/vendor   # → 0x8086 (Intel)

# Nothing holding dGPU open
sudo lsof /dev/nvidia* /dev/dri/card1 /dev/dri/renderD129

# cardwire status
cardwire list   # → ID 0: Intel (DEFAULT), ID 1: NVIDIA (DISCRETE)

# Symlink & git checks
readlink -f ~/.config/fish ~/.config/fastfetch ~/.config/kitty ~/.config/luciole
git log --oneline --decorate -n 5

```

```

To commit it:
```fish
cd ~/nixos-dotfiles
git add README.md
git commit -m "Add README with FX607VU setup and changelog"
git push

```

## 10. NVIDIA Driver Loading & nvidia-smi (Root Cause & Fix)

### What broke: 
- nvidia-smi disappeared and the RTX 4050 fell back to nouveau because services.xserver.videoDrivers was changed to [ "modesetting" ] and later commented out. In NixOS, hardware.nvidia only installs the NVIDIA kernel module and nvidia-smi when "nvidia" is in services.xserver.videoDrivers.
### What worked:
- Setting services.xserver.videoDrivers = [ "nvidia" ]; (which works for Wayland without needing Xorg enabled).
- Keeping open = true; (uses NVIDIA's official open kernel modules with proprietary GSP firmware and CUDA/Vulkan/DLSS libraries—recommended for RTX 40-series).
- Removing redundant hardware.graphics.extraPackages and boot.kernelModules = [ "nvidia_uvm" ] lines.

## 11. Hybrid GPU D3cold Runtime Suspend (Worked)

- What worked: Enabling modesetting.enable = true;, powerManagement.enable = true;, and powerManagement.finegrained = true; inside hardware.nvidia (alongside your NVreg_DynamicPowerManagement=0x03 modprobe rules in desktop.nix) restored both nvidia-smi and D3cold suspend (suspended in /sys/bus/pci/devices/0000:01:00.0/power/runtime_status).

## 12. Autologin & DRM Card Numbering (What Broke & How to Fix)

### What broke autologin (2 causes):
1. X11 Display Manager override: Having services.xserver.enable = true; in hosts/nixos-btw/configuration.nix caused NixOS to start LightDM on TTY1, overriding services.getty.autologinUser = "hrittik";.
2. DRM card node shift: Re-enabling NVIDIA modesetting shifted the Intel iGPU (0000:00:02.0) from /dev/dri/card2 to /dev/dri/card1 (and NVIDIA 0000:01:00.0 to /dev/dri/card0), causing umbriel to fail when looking for the old /dev/dri/card2 path in desktop.nix.
### Exact final fixes:
- In hosts/nixos-btw/configuration.nix: Keep services.xserver.enable = true; commented out while keeping services.xserver.videoDrivers = [ "nvidia" ];.
- In hosts/nixos-btw/desktop.nix: Replace WLR_DRM_DEVICES = "/dev/dri/card2"; with the persistent symlink WLR_DRM_DEVICES = "/dev/dri/by-path/pci-0000:00:02.0-card"; so card numbering swaps never break Wayland again.
