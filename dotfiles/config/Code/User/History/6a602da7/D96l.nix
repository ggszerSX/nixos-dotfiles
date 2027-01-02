{ config, inputs, repoRelPath, ... }:
let
  repoRoot = "${config.home.homeDirectory}/${repoRelPath}";

  configLinks = {
    "umbriel" = "dotfiles/config/umbriel";
    "fastfetch" = "dotfiles/config/fastfetch";
    "kitty" = "dotfiles/config/kitty";
    "luciole" = "dotfiles/config/luciole";
    "fish" = "dotfiles/config/fish";
    "waybar" = "dotfiles/config/waybar";
    "noctalia" = "dotfiles/config/noctalia";
    "Code/User" = "dotfiles/config/Code/User";
    "rogcc" = "dotfiles/config/rog";
  };

  stateLinks = {
    "noctalia" = "dotfiles/state/noctalia";
  };
in {
  imports = [
    inputs.sonora.homeModules.default
  ];

  home.stateVersion = "26.11";

  programs.sonora = {
    enable = true;
    # Optional declarative settings:
    # settings = {
    #   general.provider = "youtube";
    #   playback.gapless = true;
    #   appearance.theme = "dark";
    # };
  };

  xdg.configFile = builtins.mapAttrs (_: relPath: {
    source = config.lib.file.mkOutOfStoreSymlink "${repoRoot}/${relPath}";
  }) configLinks;

  xdg.stateFile = builtins.mapAttrs (_: relPath: {
    source = config.lib.file.mkOutOfStoreSymlink "${repoRoot}/${relPath}";
  }) stateLinks;

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = [ "brave-origin.desktop" ];
      "x-scheme-handler/http" = [ "brave-origin.desktop" ];
      "x-scheme-handler/https" = [ "brave-origin.desktop" ];
      "x-scheme-handler/about" = [ "brave-origin.desktop" ];
      "x-scheme-handler/unknown" = [ "brave-origin.desktop" ];

      "application/pdf" = [ "brave-origin.desktop" ];

      "video/*" = [ "mpv.desktop" ];
      "audio/*" = [ "mpv.desktop" ];

      "image/*" = [ "com.interversehq.qView.desktop" ];

      "inode/directory" = [ "dev.noctalia.luciole.desktop" ];   
    };
  };  
}