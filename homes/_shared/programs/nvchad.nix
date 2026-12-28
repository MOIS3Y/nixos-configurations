# █▄░█ █░█ █▀▀ █░█ ▄▀█ █▀▄ ▀
# █░▀█ ▀▄▀ █▄▄ █▀█ █▀█ █▄▀ ▄
# -- -- -- -- -- -- -- -- --
# Configures the NvChad Neovim distribution.

{
  inputs,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    inputs.nix4nvchad.homeManagerModules.default
  ];
  programs.nvchad = {
    enable = lib.mkDefault true;
    extraPackages =
      with pkgs;
      lib.mkDefault [
        # LSP servers
        bash-language-server
        blueprint-compiler
        docker-compose-language-service
        dockerfile-language-server
        emmet-language-server
        vscode-langservers-extracted
        rust-analyzer
        typescript-language-server
        # TODO: Recheck after nixpkgs updates. Re-enable once the Vue LSP
        # drops insecure pnpm 11.27.0 (CVE-2026-151531, CVE-2026-151532).
        # vue-language-server
        vala-language-server
        nixd
        (python3.withPackages (
          ps: with ps; [
            python-lsp-server
            python-lsp-ruff
            flake8
          ]
        ))
        # formatters
        prettier
        nixfmt
        rustfmt
        shfmt
      ];
    hm-activation = true;
    backup = false;
  };
}
