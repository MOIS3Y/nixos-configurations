# █▄░█ █ ▀▄▀ █▀█ █▄▀ █▀▀ █▀ ▀
# █░▀█ █ █░█ █▀▀ █░█ █▄█ ▄█ ▄
# -- -- -- -- -- -- -- -- --
# Sets up nixpkgs overlays and unfree config.

{
  inputs,
  pkgs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  nixpkgs = {
    config = {
      allowUnfree = true;
    };
    overlays = [
      (final: prev: {
        extra = {
          aladdin-nix = inputs.aladdin-nix.packages.${system}.default;
          assets4nix = inputs.assets4nix.packages.${system}.default;
          dion-nix = inputs.dion-nix.packages.${system}.default;
          dux-plugins = inputs.dux-plugin-registry.packages.${system};
          dux-icons = prev.buildGoModule {
            pname = "dux-icons";
            version = "2.2.0";
            src = inputs.dux-icons;
            vendorHash = null;
            subPackages = [ "cmd/dux-icons" ];
            postInstall = "install -Dm644 NOTICE -t $out/share/doc/dux-icons";
          };
          nvchad = inputs.nix4nvchad.packages.${system}.default;
          mdgreet = inputs.mdgreet.packages.${system}.default;
          yandex-music-nix = inputs.yandex-music-nix.packages.${system}.default;
        };
      })
    ];
  };
}
