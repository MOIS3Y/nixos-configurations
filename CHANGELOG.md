# Changelog

All notable changes to this project will be documented in this file.

## [26.12.0] - 2026-12-28

### 🚀 Features

- *(desktop)* Add Handy dictation with a Niri shortcut
- *(scripts)* Add game launcher with optional DualSense touchpad suppression
- *(dux)* Generate Catppuccino icons for GTK and Qt

### 🐛 Bug Fixes

- *(scripts)* Detect DualSense touchpads over Bluetooth in game-launcher
- *(xray)* Migrate workstation VLESS settings and restrict config access
- *(nix)* Address Pywalfox and Vue LSP failures after updating inputs
- *(mattermost)* Match the Wayland app ID in Niri and desktop icons
- *(launcher)* Set Kitty as the default terminal for Yazi and other CLI apps
- *(xray)* Migrate laptop VLESS outbounds to flat settings

### 🛠️ Configuration

- *(hardware)* Disable OpenRazer pending Leviathan V2 X support
- *(desktop)* Prune unused packages, services and Niri window rules
- *(niri)* Use Dux Files for portal dialogs with a GTK fallback

### 🚜 Refactor

- *(flake)* Retire Gliese, Solar and the Nix-on-Droid target
- *(proxima)* Remove xraymgr and its flake input


## [26.11.1] - 2026-11-16

### 🚀 Features

- *(packages)* Add FreeCAD

### 🐛 Bug Fixes

- *(gamescope)* Return to greetd from Steam session


## [26.11.0] - 2026-11-03

### 🚀 Features

- *(dms)* Migrate configuration to Dux Shell 2.0
- *(dms)* Manage plugins declaratively
- *(calendar)* Add Dux Calendar integration
- *(laptop)* Enable fingerprint authentication with fprintd
- *(laptop)* Enable fingerprint in mdgreet
- *(files)* Default to Dux Files outside GNOME
- *(dms)* Enable the calculator plugin
- *(desktop)* Install Dux GOP
- *(scripts)* Add UPower battery charge limit toggle for laptop

### 🐛 Bug Fixes

- *(boot)* Remove obsolete initrd verbosity option
- *(packages)* Disable Amberol until sphinxHook is fixed
- *(qt)* Use Dux-generated palettes and portal dialogs
- *(laptop)* Blacklist tiny_power_button to prevent shutdown on resume
- *(nvim)* Update config to use IblIndent

### 🛠️ Configuration

- *(power)* Enable power profiles on desktop hosts
- *(display)* Enable 165 Hz and on-demand VRR
- *(laptop)* Configure Lenovo ThinkBook hardware
- *(desktop)* Retire GNOME account services
- *(polkit)* Use the Dux Shell agent
- *(gamescope)* Restore CAP_SYS_NICE
- *(media)* Restore Amberol
- *(storage)* Consolidate workstation volumes and clean /tmp on boot

### 🚜 Refactor

- *(hosts)* Replace custom host options with native NixOS settings
- *(nh)* Derive flake path from user home
- *(services)* Simplify shared declarations


## [26.10.0] - 2026-10-16

### 🐛 Bug Fixes

- *(boot)* Use removable EFI path on workstation

### 🛠️ Configuration

- *(hosts)* Update workstation and allsave after hardware changes
- *(home)* Add Yandex Music


## [26.08.0] - 2026-08-24

### 🚀 Features

- *(hosts)* Add lyra vps configuration

### 🐛 Bug Fixes

- *(secrets)* Add missing age key to proxima secrets

### 🛠️ Configuration

- *(server-allsave)* Configure fail2ban for gitea and ssh
- *(hosts)* Add Proxima VPS configuration
- *(sops)* Add Proxima age key for decryption
- *(ssh)* Add lyra host keys and configuration
- *(vps-gliese)* Migrate to Nuremberg datacenter
- *(vps-gliese)* Update sops age key and re-encrypt secrets
- *(vps-solar)* Migrate to Helsinki datacenter
- *(vps-solar)* Update sops age key and re-encrypt secrets
- *(vps-proxima)* Migrate to Moscow datacenter
- *(vps-proxima)* Update sops age key and re-encrypt secrets
- *(vps-polaris)* Migrate to new datacenter
- Update flake inputs and shared configurations
- *(ai)* Add Codex CLI and Zed ACP integration
- *(inputs)* Adapt shared packages and nvchad to updated inputs
- *(allsave)* Enable firewall and update SMTP endpoint
- *(android)* Track nix-on-droid master
- *(mdgreet)* Enable Cachix binary substitutions
- *(flake)* Add aladdin-nix and dion-nix inputs
- *(home)* Add Aladdin and Dion packages

### ⚙️ Miscellaneous Tasks

- Accept flake cache configuration


## [26.06.1] - 2026-06-14

### 🚀 Features

- *(vps-gliese)* Integrate dsb backup tool and restic

### 🛠️ Configuration

- *(gemini-cli)* Replace gemini-cli with antigravity-cli
- *(vps-solar)* Migrate to new datacenter and update network settings
- *(vps-gliese)* Migrate to new datacenter and sync host settings
- *(server-allsave)* Update hardware configuration and mount points
- *(ssh)* Enable IdentitiesOnly for all hosts to prevent agent auth exhaustion
- *(secrets)* Update xray credentials for desktop devices
- *(vps-gliese)* Automate docker backups with dsb and systemd
- *(vps-gliese)* Update dsb configuration and ssh known hosts
- *(vps-solar)* Automate docker backups with dsb and configure host secrets
- Update dsb input to fix container parsing bug
- *(vps)* Add xraymgr to all hosts and fix polaris overlay

### ⚙️ Miscellaneous Tasks

- *(vps-gliese)* Update dsb input to include missing runtime deps
- *(vps-gliese)* Set up host secrets and update backup repository paths


## [26.06.0] - 2026-06-05

### 🚀 Features

- *(hosts/polaris)* Add new Polaris VPS configuration and secrets
- *(vps-polaris)* Add xraymgr utility

### 🐛 Bug Fixes

- *(steam)* Disable gamescope capSysNice to resolve bubblewrap error
- *(flake)* Use correct polaris host configuration path
- *(ssh)* Remove legacy nix-on-droid matchers

### 🛠️ Configuration

- *(xdg)* Set Nautilus as primary file manager for directories
- *(yazi)* Implement dynamic matugen theme and update config syntax
- *(secrets)* Update host-specific encrypted values
- *(ssh)* Update hosts and manage secrets

### 🚜 Refactor

- *(ssh)* Migrate from deprecated matchBlocks to settings

### ⚙️ Miscellaneous Tasks

- *(docs)* Trigger docs deployment on CHANGELOG.md changes
- *(secrets)* Update desktop secrets


## [26.05.1] - 2026-05-16

### 🛠️ Configuration

- *(niri)* Migrate to brightnessctl and refine touchpad settings
- *(niri)* Migrate media and brightness controls to dms IPC

### 📚 Documentation

- *(style)* Add docstrings and clean up ASCII headers


## [26.05.0] - 2026-05-15

### Changed
- **nix**: Transitioned to formal versioning (`YY.MM.Patch`) for stable configurations.
- **nix**: Optimized build reliability by removing global Cachix substituters.
- **nix**: Refactored Flake inputs to strictly follow system `nixpkgs`.

### Added
- **dev**: Integrated `git-cliff` for automated changelog management.
- **docs**: Linked the project changelog directly into the `mdbook` documentation.

### Project State (Initial Versioning)
- **WM/Compositor**: Niri (Wayland tiling compositor).
- **Desktop Shell**: Dank Material Shell (DMS) with Material Design 3.
- **Login**: greetd + custom `mdgreet` (Material Design greeter).
- **Theming**: Unified Catppuccin Mocha aesthetic powered by `matugen`.
- **Secrets**: Encrypted data management via `sops-nix`.
- **Infrastructure**: Modular NixOS & Home Manager setup for multiple devices.
