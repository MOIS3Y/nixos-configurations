# █░█ ▄▀█ █▀█ █▀▄ █░█░█ ▄▀█ █▀█ █▀▀ ▀
# █▀█ █▀█ █▀▄ █▄▀ ▀▄▀▄▀ █▀█ █▀▄ ██▄ ▄
# -- -- -- -- -- -- -- -- -- -- -- --
# Configures core hardware features like GPU, Bluetooth, and peripherals.

{
  config,
  lib,
  ...
}:
{
  hardware = {
    amdgpu.overdrive.enable = lib.mkDefault false;
    bluetooth = {
      enable = lib.mkDefault true;
      powerOnBoot = true;
    };
    graphics = {
      enable = lib.mkDefault true;
      enable32Bit = lib.mkDefault true;
    };
    # TODO: Periodically check https://github.com/openrazer/openrazer/pull/2903
    # Re-enable once nixpkgs ships support for Razer Leviathan V2 X (1532:054a).
    # openrazer = {
    #   enable = lib.elem config.networking.hostName [ "workstation" ];
    #   users = [ "stepan" ];
    # };
    xone = {
      #? fix last firmware update Xbox One Wireless Controller (bluetooth rumble)
      enable = config.desktop.games.xpadneo.enable;
    };
    xpadneo = {
      enable = config.desktop.games.xpadneo.enable;
    };
  };
}
