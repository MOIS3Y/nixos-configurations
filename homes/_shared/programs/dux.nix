# █▀▄ █░█ ▀▄▀ ▀
# █▄▀ █▄█ █░█ ▄
# -- -- -- -- -
# Dux Shell configuration and theming.

{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  inherit (lib)
    escapeShellArg
    mkIf
    mkDefault
    mkOption
    types
    ;
  cfg = config.programs.dux;
  colors = cfg.theme.${config.matugen.mode};
  iconDir = "${config.xdg.dataHome}/icons/${config.gtk.iconTheme.name}";
  qtGlyph = ''
    <path fill-rule="evenodd" d="M1 13Q1 5 9 5Q17 5 17 13V18Q17 22 15 24L18 28H13L11 26Q1 27 1 18ZM5 13V18Q5 22 9 22Q13 22 13 18V13Q13 9 9 9Q5 9 5 13Z"/>
  '';

  # Icon overrides. Papirus values select foreground colors from the SVG.
  iconOverrides = {
    papirus = {
      "com.libretro.RetroArch" = "ffffff";
      steam = "ffffff";
      mattermost-desktop = "ffffff";
      yandexmusic = "fed42b";
      zed = "e4e4e4";
      vscode = "0072b0|008eda|1eacf8";
      htop = "d4d4d4|8bc34a|ff9800|ff5722";
      nix-snowflake = "3f77b7|6db9de";
    };

    adwaita = {
      cups = "printer";
      printer = "printer";
    };

    custom = {
      "qt5ct" = ''
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
          ${qtGlyph}
          <path d="M20 5H31V9H24V13H26Q32 13 32 19Q32 26 25 26H20V22H25Q28 22 28 19Q28 16.5 25 16.5H20Z"/>
        </svg>
      '';
      "qt6ct" = ''
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
          ${qtGlyph}
          <path fill-rule="evenodd" d="M30 5L25 13Q32 12 32 19Q32 26 25.5 26Q19 26 19 19Q19 15 22 10L25 5ZM23 19.5a2.5 3 0 1 0 5 0a2.5 3 0 1 0-5 0"/>
        </svg>
      '';
      "org.equeim.Tremotesf" = ''
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
          <path d="M2 7Q16 -4 30 7L27 10Q16 1.5 5 10ZM8 13Q16 6 24 13L21 16Q16 12 11 16ZM14 16H18V20H22L16 26L10 20H14ZM2 21H6V28H26V21H30V29Q30 32 27 32H5Q2 32 2 29Z"/>
        </svg>
      '';
      "kitty" = ''
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
          <path fill-rule="evenodd" d="M2 3L11 8Q16 7 21 8L30 3V19Q30 30 16 30Q2 30 2 19ZM7 15a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0M20 15a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0M9 21L12 23.5L9 26L11 28L16.5 23.5L11 19ZM18 25V27.5H24V25Z"/>
        </svg>
      '';
      "dux-vm-console" = ''
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
          <path fill-rule="evenodd" d="M1 5Q1 3 3 3H29Q31 3 31 5V23Q31 25 29 25H19V27H24V30H8V27H13V25H3Q1 25 1 23ZM4 6V22H28V6Z"/>
          <path d="M16 7L23 10.5L16 14L9 10.5ZM9 12L15 15V21L9 18ZM17 15L23 12V18L17 21Z"/>
        </svg>
      '';
      "io.github.ilya_zlobintsev.LACT" = ''
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
          <path fill-rule="evenodd" d="M1 6h5v2h23q2 0 2 2v12q0 2-2 2h-4v2H10v-2H6v3H3V9H1z
            M16 16a5 5 0 1 1-10 0 5 5 0 1 1 10 0 M28 16a5 5 0 1 1-10 0 5 5 0 1 1 10 0"/>
          <circle cx="11" cy="16" r="2.5"/><circle cx="23" cy="16" r="2.5"/>
        </svg>
      '';
    };
  };

  glyphCommands = lib.concatMapAttrsStringSep "\n";

  # Give Dux vector glyphs instead of raster cutouts. Keep these private
  # to the generator so they never override system symbolic icons.
  glyphs = pkgs.runCommand "dux-symbolic-icons" { } ''
    dir="$out/icons/hicolor/symbolic/apps"
    mkdir -p "$dir"
    cd ${pkgs.papirus-icon-theme}/share/icons/Papirus/64x64/apps

    extract_glyph() {
      local dest="$dir/$1-symbolic.svg"
      sed -nE "
        1s/width=\"64\" height=\"64\"/viewBox=\"0 0 64 64\"/p
        s/(style=\"fill:|fill=\")#($2)\"/fill=\"#000000\"/p
        \$p
      " "$1.svg" > "$dest"
      grep -q '<path ' "$dest"
    }

    ${glyphCommands (name: pattern: ''
      extract_glyph ${escapeShellArg name} ${escapeShellArg pattern}
    '') iconOverrides.papirus}

    devices=${pkgs.adwaita-icon-theme}/share/icons/Adwaita/symbolic/devices
    ${glyphCommands (name: icon: ''
      cp "$devices"/${escapeShellArg icon}-symbolic.svg "$dir"/${escapeShellArg name}-symbolic.svg
    '') iconOverrides.adwaita}

    ${glyphCommands (name: svg: ''
      cp ${pkgs.writeText "${name}.svg" svg} "$dir"/${escapeShellArg name}-symbolic.svg
    '') iconOverrides.custom}

    # Dux prefers its bundled virt-manager glyph over symbolic icons.
    # Render a private copy under a different ID, outside the user's menu.
    mkdir -p "$out/applications"
    cp "$dir/dux-vm-console-symbolic.svg" "$dir/dux-vm-console.svg"
    cat > "$out/applications/dux-vm-console.desktop" <<'EOF'
    [Desktop Entry]
    Type=Application
    Name=Virtual Machine Manager
    Icon=dux-vm-console
    Exec=virt-manager
    EOF
  '';

  # Qt samples embedded bitmaps poorly at dock sizes. Provide a smooth PNG
  # alongside those SVGs and leave purely vector icons alone.
  renderBitmaps = pkgs.writeShellScript "dux-render-bitmaps" ''
    set -eu
    cd "$1"
    for size in 16x16 22x22 24x24 scalable; do
      pixels="''${size%x*}"
      if [[ $size == scalable ]]; then pixels=256; fi
      while IFS= read -r -d "" svg; do
        ${pkgs.librsvg}/bin/rsvg-convert -w "$pixels" -h "$pixels" \
          -o "''${svg%.svg}.png" "$svg"
      done < <(${pkgs.gnugrep}/bin/grep -lZ 'data:image/' "$size"/apps/*.svg)
    done
  '';

  # Dux Shell 2.x still reads its settings from $XDG_CONFIG_HOME/dms.
  themePath = "${config.xdg.configHome}/dms/themes/${cfg.theme.id}/theme.json";
in
{
  options.programs.dux = {
    enable = mkOption {
      type = lib.types.bool;
      default = osConfig.programs.dux-shell.enable;
      description = "Enable Dux Shell theme generation.";
    };
    theme = mkOption {
      type = types.attrs;
      description = "Dux Shell theme attribute set.";
    };
  };

  config = mkIf cfg.enable {
    programs.dux.theme = mkDefault config.matugen.theme.custom.dux;

    # Scan installed apps after activation links the profile. Keep the name
    # stable so Dux Shell can follow the system theme without rewriting qtct.
    home.activation.duxIcons = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run env XDG_DATA_DIRS="${glyphs}:${config.home.path}/share:/run/current-system/sw/share" \
        ${pkgs.extra.dux-icons}/bin/dux-icons \
        --out "${iconDir}" \
        --app-style themed --shape squircle \
        --tile "${colors.primaryContainer}" --glyph "${colors.surfaceText}" \
        --no-gradient --no-shadow --no-highlight \
        --inherits Papirus,Adwaita,hicolor
      run ${renderBitmaps} "${iconDir}"
      for size in 16x16 22x22 24x24 scalable bare; do
        run ln -sfn dux-vm-console.svg "${iconDir}/$size/apps/virt-manager.svg"
      done
    '';

    xdg.configFile = {
      "dms/config.d/90-static-theme.json".text = builtins.toJSON {
        currentThemeName = "custom";
        customThemeFile = themePath;
      };
      "dms/themes/${cfg.theme.id}/theme.json".text = builtins.toJSON cfg.theme;
      "dms/themes/${cfg.theme.id}/preview-dark.svg".source = ../../../raw/catppuccino/preview-dark.svg;
      "dms/themes/${cfg.theme.id}/preview-light.svg".source = ../../../raw/catppuccino/preview-light.svg;
    };
  };
}
