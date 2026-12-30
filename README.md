# nixos-dotfiles

Declarative NixOS configuration and user dotfiles for an **ASUS TUF Gaming F16 (`FX607VU`)**, managed with NixOS Flakes, Home Manager, and out-of-store symlinks (`mkOutOfStoreSymlink`).

---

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