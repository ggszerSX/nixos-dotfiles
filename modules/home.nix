{ config, repoRelPath, ... }:
let
  repoRoot = "${config.home.homeDirectory}/${repoRelPath}";

  configLinks = {
    "umbriel" = "dotfiles/config/umbriel";
  };

 stateLinks = {
    "noctalia" = "dotfiles/state/noctalia";
  };
in {
  home.stateVersion = "26.11";

  xdg.configFile = builtins.mapAttrs (_: relPath: {
    source = config.lib.file.mkOutOfStoreSymlink "${repoRoot}/${relPath}";
  }) configLinks;

  xdg.stateFile = builtins.mapAttrs (_: relPath: {
    source = config.lib.file.mkOutOfStoreSymlink "${repoRoot}/${relPath}";
  }) stateLinks;
}