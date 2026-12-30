{ config, repoRelPath, ... }:
let
  repoRoot = "${config.home.homeDirectory}/${repoRelPath}";

  configLinks = {
    "umbriel/config.toml" = "dotfiles/config/umbriel/config.toml";
  };

  stateLinks = {
    "noctalia/settings.toml" = "dotfiles/state/noctalia/settings.toml";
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