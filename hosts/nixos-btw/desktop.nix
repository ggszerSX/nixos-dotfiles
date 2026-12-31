{ config, pkgs, lib, inputs, ... }:

let
  kernel = config.boot.kernelPackages.kernel;

  # Lid wake module for FX607VUR BIOS 340 (it refuses other hardware)
  fx607Wake = config.boot.kernelPackages.stdenv.mkDerivation {
    pname = "fx607-gpe02";
    version = "0.1.0";
    src = inputs.fx607-wake;
    nativeBuildInputs = kernel.moduleBuildDependencies;
    makeFlags = config.boot.kernelPackages.kernelModuleMakeFlags
      ++ [ "KDIR=${kernel.dev}/lib/modules/${kernel.modDirVersion}/build" ];
    buildFlags = [ "all" ];
    installPhase = ''
      install -Dm644 fx607_gpe02.ko $out/lib/modules/${kernel.modDirVersion}/extra/fx607_gpe02.ko
      # NixOS expects a certificate file beside each extra module; empty means unsigned
      touch $out/lib/modules/${kernel.modDirVersion}/extra/fx607_gpe02.ko.cer
    '';
  };

  # Login screen entry for Umbriel
  # umbrielSession = (pkgs.writeTextDir "share/wayland-sessions/umbriel.desktop" ''
  #   [Desktop Entry]
  #   Name=Umbriel
  #   Comment=Umbriel compositor
  #   Exec=env WLR_DRM_DEVICES=/dev/dri/card1 start-umbriel
  #   Type=Application
  #   DesktopNames=umbriel
  # '').overrideAttrs (_: { passthru.providedSessions = [ "umbriel" ]; });
in
{
  # imports = [ inputs.noctalia-greeter.nixosModules.default ];

  # services.displayManager.sessionPackages = [ umbrielSession ];
  # services.displayManager.noctalia-greeter = {
  #   enable = true;
  #   passwordless-sync-users = [ "hrittik" ];
  # };
  
  # services.greetd.settings.default_session.command =
  #   "env WLR_DRM_DEVICES=/dev/dri/card2 ${inputs.noctalia-greeter.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/noctalia-greeter-session";      
  

  nixpkgs.overlays = [ inputs.polymc.overlay ];

  environment.systemPackages = with pkgs; [
    noctalia
    kitty
    apple-cursor
    brightnessctl
    easyeffects
    git
    ripgrep
    fd
    unzip
    glib
    polymc
    jdk25
    adw-gtk3
    nwg-look
    papirus-icon-theme
  ]

  
  # Installed only if this nixpkgs release has them
  # Luciole is not in 26.11, so it comes from unstable
  ++ [ inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.luciole ]
  ++ lib.optional (pkgs ? brave-origin) pkgs.brave-origin;

  environment.etc."gtk-3.0/settings.ini".text = ''
    [Settings]
    gtk-font-name=CaskaydiaCove Nerd Font Propo 10
    gtk-theme-name=adw-gtk3
  '';

  environment.etc."gtk-4.0/settings.ini".text = ''
    [Settings]
    gtk-font-name=CaskaydiaCove Nerd Font Propo 10
  '';

  environment.etc."xdg/xdg-desktop-portal/umbriel.conf".text = ''
    [preferred]
    org.freedesktop.impl.portal.FileChooser=luciole;gtk
  '';   

  fonts.packages =
    (builtins.filter pkgs.lib.isDerivation (builtins.attrValues pkgs.nerd-fonts))
    ++ (with pkgs; [
      noto-fonts
      noto-fonts-color-emoji
    ]);

  # Used by Noctalia's control centre

  hardware.bluetooth.enable = true;
  services.upower.enable = true;
  services.cardwired = {
    enable = true;
    package = inputs.cardwire.packages.${pkgs.stdenv.hostPlatform.system}.default;
    settings = {
      experimental_nvidia_block = true;
    };
  };


  # Suspend and wake fixes
  boot.extraModulePackages = [ fx607Wake ];
  boot.kernelModules = [ "fx607_gpe02" ];

  boot.extraModprobeConfig = ''
    options nvidia NVreg_DynamicPowerManagement=0x03
    options nvidia NVreg_DynamicPowerManagementVideoMemoryThreshold=0
    options nvidia NVreg_PreserveVideoMemoryAllocations=1
  '';

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0b05", ATTR{power/wakeup}="enabled"
    ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10ec", ATTR{device}=="0xb852", ATTR{d3cold_allowed}="0"
    ACTION=="bind", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x030000", TEST=="power/control", ATTR{power/control}="auto"
    ACTION=="bind", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x030200", TEST=="power/control", ATTR{power/control}="auto"
  '';   
  
  # Reload Wi-Fi around sleep so it doesn't disappear
  powerManagement.powerDownCommands = "${pkgs.kmod}/bin/modprobe -r rtw89_8852be";
  powerManagement.resumeCommands = "${pkgs.kmod}/bin/modprobe rtw89_8852be";

systemd.user.services.umbriel.environment = {
  WLR_DRM_DEVICES = "/dev/dri/by-path/pci-0000:00:02.0-card";
  __GLX_VENDOR_LIBRARY_NAME = "mesa";
  __EGL_VENDOR_LIBRARY_FILENAMES = "/run/opengl-driver/share/glvnd/egl_vendor.d/50_mesa.json";
  VK_ICD_FILENAMES = "/run/opengl-driver/share/vulkan/icd.d/intel_icd.x86_64.json";
  LIBVA_DRIVER_NAME = "iHD";
  DRI_PRIME = "0";
};   
}