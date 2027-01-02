{ config, pkgs, inputs, ... }:

{
  imports = [ /etc/nixos/hardware-configuration.nix inputs.umbriel.nixosModules.default ];

  # Bootloader & Kernel
  # boot.loader.systemd-boot.enable = true;
  # boot.loader.efi.canTouchEfiVariables = true;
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

  # Networking
  networking.hostName = "nixos-btw";
  networking.networkmanager.enable = true;

  # Time & Locale
  time.timeZone = "Asia/Kolkata";
  i18n.defaultLocale = "en_IN";

  # Flakes & Unfree
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
  };
  nixpkgs.config.allowUnfree = true;

  # Temporary Desktop (GNOME on Wayland) + Browser

  services.getty.autologinUser = "hrittik";   
  programs.umbriel.enable = true;
  # programs.firefox.enable = true;

    # Printing
  services.printing = {
    enable = true;
    drivers = [ pkgs.hplip ];
  };

  # For wireless discovery (if printer is on Wi-Fi)
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };   

  # services.xserver.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];

  # Graphics & NVIDIA RTX 4050 (Open module + PRIME hybrid offload)
  hardware.graphics.enable = true;
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;
    open = true;
    # nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # hardware.graphics.extraPackages = [ config.boot.kernelPackages.nvidiaPackages.stable ];
  # boot.kernelModules = [ "nvidia_uvm" ];

  # Audio (PipeWire)
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # ASUS laptop daemon & power profiles
  services.asusd.enable = true;
  services.power-profiles-daemon.enable = true;

  # User & Fish shell
  programs.fish.enable = true;
  users.users.hrittik = {
    isNormalUser = true;
    extraGroups = [ "networkmanager" "wheel" "video" "audio" ];
    shell = pkgs.fish;
  };

    # Steam
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    gamescopeSession.enable = true;
    extraCompatPackages = with pkgs; [
      proton-ge-bin
    ];
  };

  # Performance
  programs.gamemode.enable = true;

  # 32-bit graphics (many older games need this)
  hardware.graphics.enable32Bit = true;

  programs.obs-studio = {
    enable = true;
    package = pkgs.obs-studio.override { cudaSupport = true; };
  };   

  # Base system packages
  environment.systemPackages = with pkgs; [
    git
    vim
    nano
    wget
    curl
    kitty
    fastfetch
    btop
    pciutils
    brightnessctl
    vscode
    nitch
    vesktop    
    qview
    mpv
    waybar
    heroic
    mangohud
    lutris
    protonup-qt
    aria2

    # Languages & toolchains
    python3
    gcc        # C / C++
    nodejs     # JavaScript / npm
    jdk        # Java
    rustc      # Rust
    cargo
  ];

  #Localsend
  programs.localsend = {
    enable = true;
    openFirewall = true;
  };
  system.stateVersion = "26.11";
}
