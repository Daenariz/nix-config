{
  lib,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    inputs.synix.homeModules.hyprland
    inputs.synix.homeModules.stylix
    inputs.synix.homeModules.virtualisation

    ./flatpak.nix
    ./programs.nix
    ./services.nix
    ./hypr.nix
    ./ssh.nix
    ./opencode.nix
  ];
  programs.mpv.enable = lib.mkForce false;
  # for bypassing the error message
  programs.rbw.settings.email = "test@example.com";

  nixpkgs.config.permittedInsecurePackages = [
    "electron-39.8.10"
  ];

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "castlabs-electron"
      "zoom"
      "ltspice"
      "discord"
    ];

  services.gnome-keyring = {
    enable = true;
    components = [ "secrets" ];
  };

  stylix = {
    enable = true;
    scheme = "dracula";
  };

  wayland.windowManager.hyprland = {
    enable = true;
    autostart = true;
    settings = import ./settings/hyprland.nix { inherit pkgs lib; };
  };

  home.packages = import ./packages.nix { inherit pkgs inputs; };
  home.sessionVariables = lib.mkAfter {
    AQ_NO_MODIFIERS = "1"; # for DisplayLink monitors
  };

  home.shellAliases = {
    edgerrb = "nixos-rebuild switch --sudo --ask-sudo-password --target-host edge --flake .#edge";
    vmware-x11 = "GDK_BACKEND=x11 vmware";
    t2c = "sh ~/Desktop/projects/repos/soku_tango/tango2csv.sh ";
    search-store = "find /nix/store -maxdepth 1 -type d | rg -i ";

    go2config = "cd ~/.config/nixos/";
    go2hyprland = "cd ~/.config/nixos/users/susagi/home/hyprland/";
    go2core = "cd ~/Desktop/repos/nix-core/";
  };
}
