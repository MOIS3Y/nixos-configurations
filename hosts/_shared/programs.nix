# █▀█ █▀█ █▀█ █▀▀ █▀█ ▄▀█ █▀▄▀█ █▀ ▀
# █▀▀ █▀▄ █▄█ █▄█ █▀▄ █▀█ █░▀░█ ▄█ ▄
# -- -- -- -- -- -- -- -- -- -- --
# Configures core system programs and their global states.

{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.desktop;
in
{
  assertions = [
    {
      assertion = ((cfg.compositors != [ ]) -> !config.services.desktopManager.gnome.enable);
      message = ''
        [Configuration Error] Dux Shell and GNOME are mutually exclusive!

        Problem detected:
        - Standalone compositors are requested in `desktop.compositors` (triggering Dux Shell).
        - GNOME is enabled via `services.desktopManager.gnome.enable`.

        Required action:
        Disable GNOME to use standalone compositors with Dux Shell.
      '';
    }
    {
      assertion = (lib.lists.elem "niri" cfg.compositors -> !config.services.desktopManager.gnome.enable);
      message = ''
        [Configuration Error] Niri and GNOME are mutually exclusive!

        Problem detected:
        - Niri is requested in `desktop.compositors`.
        - GNOME is enabled via `services.desktopManager.gnome.enable`.

        Required action:
        Disable GNOME to use Niri as a standalone compositor.
      '';
    }
  ];

  programs = {
    coolercontrol = {
      enable = lib.mkDefault (lib.elem config.networking.hostName [ "workstation" ]);
    };

    dconf = {
      enable = lib.mkDefault config.desktop.enable;
    };

    dux-shell = {
      enable = (cfg.compositors != [ ] && !config.services.desktopManager.gnome.enable);
      plugins = {
        calculator = {
          enable = true;
          src = pkgs.extra.dux-plugins.calculator;
        };
        dankActions = {
          enable = true;
          src = pkgs.extra.dux-plugins.dankActions;
        };
        quickCapture = {
          enable = true;
          src = pkgs.extra.dux-plugins.quickCapture;
        };
      };
    };

    gamescope = {
      enable = config.desktop.games.enable;
      capSysNice = true;
    };

    nh = {
      enable = true;
      flake = lib.mkDefault "${config.users.users.stepan.home}/.setup";
    };

    niri = {
      enable = lib.lists.elem "niri" cfg.compositors;
      useNautilus = false;
    };

    nix-ld = {
      enable = true;
    };

    ssh = {
      startAgent = !config.services.gnome.gnome-keyring.enable;
    };

    steam = {
      enable = config.desktop.games.enable;
      extest = {
        enable = config.desktop.enable;
      };
      gamescopeSession = {
        enable = true;
        steamArgs = [
          "-steamos3"
          "-gamepadui"
          "-pipewire-dmabuf"
        ];
      };
    };

    wireshark = {
      enable = true;
      package = pkgs.wireshark;
    };

    zsh = {
      enable = true;
    };
  };
}
