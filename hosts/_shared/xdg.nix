# ▀▄▀ █▀▄ █▀▀ ▀
# █░█ █▄▀ █▄█ ▄
# -- -- -- -- -
# Portal preferences for Niri sessions.

{ config, lib, ... }:
{
  xdg.portal.config.niri = lib.mkIf config.programs.niri.enable {
    # Override Niri's GTK chooser while keeping it as a fallback.
    "org.freedesktop.impl.portal.FileChooser" = lib.mkForce "dfiles;gtk";
    "org.freedesktop.impl.portal.Secret" = lib.mkIf (!config.services.gnome.gnome-keyring.enable) (
      lib.mkForce "none"
    );
  };
}
