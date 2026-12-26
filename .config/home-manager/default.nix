{ config, pkgs, lib, osConfig ? null, ... }:
let
  # The host's conf.* options: lib/mkUser.nix in the NixOS flake hands the host's configuration
  # to Home Manager as osConfig. Outside that flake osConfig is null and these read as disabled,
  # so machines that share these dotfiles without a desktop, or with sway, get no Hyprland files.
  desktop = osConfig.conf.desktop or { };
  hyprland = desktop.environments.hyprland or { };
  desktopEnabled = desktop.enable or false;
  hyprlandEnabled = desktopEnabled && (hyprland.enable or false);
  shell = hyprland.shell or "none";
in
{
  home.packages = with pkgs; [
    dconf-editor
    pandoc
    wmctrl
    google-cloud-sdk
    traceroute
    arp-scan
    net-tools
    sops
    age
    gh
    yubikey-manager
    yubioath-flutter
  ];

  # One UI font for GTK3, GTK4 and libadwaita apps (and Chromium's GTK UI), which all read it
  # from here; keep font rules out of ~/.config/gtk-*/gtk.css so this stays the single source
  dconf.settings = lib.mkIf desktopEnabled {
    "org/gnome/desktop/interface".font-name = "NotoSans Nerd Font 12";
  };

  # Terminal themes for the Hyprland config's palettes (ui.color.terminals), used when the shell
  # supplies no terminal theme of its own
  xdg.dataFile = lib.mkIf hyprlandEnabled {
    "alacritty/themes".source = "${pkgs.alacritty-theme}/share/alacritty-theme";
    "kitty/themes".source = "${pkgs.kitty-themes}/share/kitty-themes/themes";
  };

  services.ssh-agent.enable = true;

  wayland.windowManager.hyprland = lib.mkIf hyprlandEnabled {
    enable = true;
    package = null;
    portalPackage = null;
    settings = {};
    extraConfig = ''
      -- The shell this host's flake sets up (conf.desktop.environments.hyprland.shell); the
      -- Hyprland config's default for ui.customShells.variant, which runtime.lua can override
      HYPR_SHELL = "${shell}"
    '' + lib.optionalString (shell == "noctalia") ''

      -- Noctalia's colors, require("noctalia"), are loaded by customisations/noctalia, per
      -- ui.customShells.control. Naming them here stops Noctalia's hyprland template appending
      -- that line to this file, which Home Manager generates read-only.
    '' + ''

      -- GSettings schemas, so GTK apps can read the theme and color scheme from dconf. Added
      -- only once: every config reload runs this again, in the environment it changed.
      local schemas = "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
      local data_dirs = os.getenv("XDG_DATA_DIRS") or ""
      if not data_dirs:find(schemas, 1, true) then
        hl.env("XDG_DATA_DIRS", schemas .. ":" .. data_dirs)
      end

      require('init')
    '';
    plugins = with pkgs; [
      # hyprlandPlugins.hyprspace
    ];
  };
}
