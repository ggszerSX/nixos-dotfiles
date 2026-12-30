#source /usr/share/cachyos-fish-config/cachyos-config.fish

# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end

function umbrielconf
    code ~/.config/umbriel/config.toml
end

function fishconf
    code ~/.config/fish/config.fish
end

function noctaliaconf
    code ~/.local/state/noctalia/settings.toml
end

function home --description "Edit Home Manager config"
    code ~/nixos-dotfiles/modules/home.nix
end

function desktop
    code ~/nixos-dotfiles/hosts/nixos-btw/desktop.nix
end

function nixconf --description "Edit base NixOS config"
    code ~/nixos-dotfiles/hosts/nixos-btw/configuration.nix
end

function flakeconf --description "Edit NixOS flake"
    code ~/nixos-dotfiles/flake.nix
end

function ff
    fastfetch
end

function noturbo
    if test (cat /sys/devices/system/cpu/intel_pstate/no_turbo) -eq 0
        echo 1 | sudo tee /sys/devices/system/cpu/intel_pstate/no_turbo > /dev/null
        echo "Turbo OFF"
    else
        echo 0 | sudo tee /sys/devices/system/cpu/intel_pstate/no_turbo > /dev/null
        echo "Turbo ON"
    end
end

set -gx LANG en_IN.UTF-8

function fish_greeting
    nitch
end

function nrs --description "Rebuild and switch NixOS dotfiles flake"
    sudo nixos-rebuild switch --impure --flake path:/home/hrittik/nixos-dotfiles#nixos-btw $argv
end