{ config, inputs, repoRelPath, ... }:
let
  repoRoot = "${config.home.homeDirectory}/${repoRelPath}";

  configLinks = {
    "umbriel" = "dotfiles/config/umbriel";
    "fastfetch" = "dotfiles/config/fastfetch";
    "kitty" = "dotfiles/config/kitty";
    "luciole" = "dotfiles/config/luciole";
    "fish" = "dotfiles/config/fish";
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
}