# █░█ █▀ █▀▀ █▀█   █▀█ ▄▀█ █▀▀ █▄▀ ▄▀█ █▀▀ █▀▀ █▀ ▀
# █▄█ ▄█ ██▄ █▀▄   █▀▀ █▀█ █▄▄ █░█ █▀█ █▄█ ██▄ ▄█ ▄
# -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -
# Aggregates common user packages across various categories.

{ pkgs, ... }:
{
  imports = [
    ./scripts.nix
  ];

  home.packages = with pkgs; [
    # AI tools:
    codex
    handy
    opencode

    # Development Languages:
    (lua.withPackages (ps: with ps; [ luarocks ]))
    nodejs_26
    (python3.withPackages (ps: with ps; [ pip ]))
    uv

    # Development Rust Env (for quick use without nix develop or shell):
    cargo
    clippy
    rust-analyzer
    rustc
    rustfmt

    # Development Tools:
    gimp
    gnumake
    inkscape

    # Media:
    amberol
    celluloid
    delfin
    extra.yandex-music-nix
    imv
    transmission_4-gtk
    tremotesf
    vlc

    # Network:
    google-chrome
    system-config-printer
    wireguard-tools

    # Security:
    age
    extra.aladdin-nix
    sops
    totp-cli

    # Society / Communication:
    extra.dion-nix
    mattermost-desktop
    telegram-desktop
  ];
}
