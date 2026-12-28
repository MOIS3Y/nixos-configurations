# █▀ █▀▀ █▀█ █ █▀█ ▀█▀ █▀ ▀
# ▄█ █▄▄ █▀▄ █ █▀▀ ░█░ ▄█ ▄
# -- -- -- -- -- -- -- -- --
# Custom user scripts managed by Nix.

{
  pkgs,
  lib,
  osConfig,
  ...
}:
{
  home.packages =
    lib.optionals osConfig.programs.coolercontrol.enable [
      (pkgs.writeShellScriptBin "cct" ''
        set -euo pipefail

        # Configuration
        ADDR="http://localhost:11987"
        # Credentials from Sops
        U_PATH="${osConfig.sops.secrets."coolercontrol/username".path}"
        P_PATH="${osConfig.sops.secrets."coolercontrol/password".path}"
        USER=$(cat "$U_PATH")
        PASS=$(cat "$P_PATH")

        SILENT_NAME="Silent"
        AUTO_NAME="Auto"
        COOKIE_FILE=$(mktemp /tmp/cc_cookie.XXXXXX)

        # Colors for feedback
        G="\033[0;32m"
        R="\033[0m"
        B="\033[1m"

        cleanup() { rm -f "$COOKIE_FILE"; }
        trap cleanup EXIT

        login() {
          ${pkgs.curl}/bin/curl -s -u "$USER:$PASS" -c "$COOKIE_FILE" \
            -X POST "$ADDR/login" > /dev/null
        }

        get_status() {
          login
          local current_mode=$(${pkgs.curl}/bin/curl -s -b "$COOKIE_FILE" \
            "$ADDR/modes-active" | ${pkgs.jq}/bin/jq -r '.current_mode_uid')

          local silent_uid=$(${pkgs.curl}/bin/curl -s -b "$COOKIE_FILE" \
            "$ADDR/modes" | ${pkgs.jq}/bin/jq -r --arg n "$SILENT_NAME" \
            '.modes[] | select(.name == $n) | .uid')

          if [ "$current_mode" = "$silent_uid" ]; then
            echo "true"
          else
            echo "false"
          fi
        }

        toggle_mode() {
          login
          local current_status=$(get_status)
          local modes=$(${pkgs.curl}/bin/curl -s -b "$COOKIE_FILE" "$ADDR/modes")

          local s_uid=$(echo "$modes" | ${pkgs.jq}/bin/jq -r \
            --arg n "$SILENT_NAME" '.modes[] | select(.name == $n) | .uid')
          local a_uid=$(echo "$modes" | ${pkgs.jq}/bin/jq -r \
            --arg n "$AUTO_NAME" '.modes[] | select(.name == $n) | .uid')

          local target_uid=""
          local target_name=""

          if [ "$current_status" = "true" ]; then
            target_uid="$a_uid"
            target_name="$AUTO_NAME"
          else
            target_uid="$s_uid"
            target_name="$SILENT_NAME"
          fi

          local res=$(${pkgs.curl}/bin/curl -s -w "%{http_code}" \
            -b "$COOKIE_FILE" -X POST "$ADDR/modes-active/$target_uid")
          local http_code="''${res: -3}"

          if [ "$http_code" -eq 200 ]; then
            echo -e "''${B}CoolerControl:''${R} Switched to ''${G}$target_name''${R}"
          else
            echo "Error: Failed to switch to $target_name mode" >&2
            exit 1
          fi
        }

        case "''${1:-}" in
          -t|--toggle) toggle_mode ;;
          -s|--status) get_status ;;
          *)
            echo "Usage: cct [--toggle|-t] [--status|-s]"
            echo "  --toggle, -t    Switch between $SILENT_NAME and $AUTO_NAME"
            echo "  --status, -s    Check if $SILENT_NAME is active"
            exit 1
            ;;
        esac
      '')
    ]
    ++ lib.optionals (
      (osConfig.services.upower.enable or false) && osConfig.networking.hostName == "laptop"
    ) [
      (pkgs.writeShellApplication {
        name = "bct";
        runtimeInputs = [ pkgs.systemd ];
        text = ''
          service="org.freedesktop.UPower"
          device="/org/freedesktop/UPower/devices/battery_BAT0"
          interface="org.freedesktop.UPower.Device"

          get_property() {
            local result
            result=$(busctl --system get-property "$service" "$device" "$interface" "$1")
            case "$result" in
              "b true") echo true ;;
              "b false") echo false ;;
              *) echo "Unexpected UPower response: $result" >&2; return 1 ;;
            esac
          }

          set_limit() {
            if [[ $(get_property ChargeThresholdSupported) != true ]]; then
              echo "Battery charge limiting is not supported by UPower." >&2
              return 1
            fi
            busctl --system call "$service" "$device" "$interface" \
              EnableChargeThreshold b "$1"
          }

          if (( $# != 1 )); then
            echo "Usage: bct [--toggle|-t|--status|-s|--on|--off]" >&2
            exit 1
          fi

          case "$1" in
            -s|--status)
              current=$(get_property ChargeThresholdEnabled)
              if [[ "$current" == true ]]; then
                echo ON
              else
                echo OFF
              fi
              ;;
            -t|--toggle)
              current=$(get_property ChargeThresholdEnabled)
              if [[ "$current" == true ]]; then
                set_limit false
              else
                set_limit true
              fi
              ;;
            --on) set_limit true ;;
            --off) set_limit false ;;
            -h|--help)
              echo "Usage: bct [--toggle|-t|--status|-s|--on|--off]"
              echo "Toggle battery charge limiting via UPower (BAT0)."
              ;;
            *) echo "Unknown option: $1" >&2; exit 1 ;;
          esac
        '';
      })
    ]
    ++ lib.optionals osConfig.programs.steam.enable [
      (pkgs.writeShellApplication {
        name = "game-launcher";
        bashOptions = [
          "nounset"
          "pipefail"
        ];
        text = ''
          unit=""
          child_pid=""
          app='Game launcher'

          # Everything after -- belongs to the command.
          usage() {
            ${pkgs.coreutils}/bin/cat <<'HELP'
          Usage: game-launcher [--ps5 | --xbox] -- COMMAND [ARG...]
                 game-launcher --help

            --xbox  Pass through input unchanged (default).
            --ps5   Grab the first Sony touchpad until COMMAND exits.
                    Requires a user systemd session and input device access.

          Examples:
            game-launcher -- pengvin gui
            game-launcher --ps5 -- pengvin gui --profile default
            game-launcher --ps5 -- %command%     (Steam launch options)

          Report failures on stderr and via desktop notifications.
          Return the command exit status.
          HELP
          }

          # Report a failure without relying on a running notification server.
          # Arguments: a plain text message.
          report() {
            printf '%s: %s\n' "$app" "$1" >&2
            ${pkgs.coreutils}/bin/timeout 3s \
              ${pkgs.libnotify}/bin/notify-send \
              --app-name="Game launcher" --icon=input-gaming \
              -- "$app" "$1" 2>/dev/null || true
          }

          # Print the first Sony touchpad event node or return 1.
          find_touchpad() {
            local event
            for event in /sys/class/input/event*; do
              # Bluetooth names can omit Sony. The vendor ID is stable.
              [[ -r "$event/device/name" ]] || continue
              [[ $(<"$event/device/name") == *Touchpad* ]] || continue
              [[ -r "$event/device/id/vendor" ]] || continue
              [[ $(<"$event/device/id/vendor") == 054c ]] || continue
              printf '/dev/input/%s\n' "''${event##*/}"
              return 0
            done
            return 1
          }

          # Grab input outside the Steam runtime.
          # Globals: unit identifies the service started by this invocation.
          grab_touchpad() {
            local device candidate
            device=$(find_touchpad) || {
              report 'Connect a DualSense controller or use Xbox mode.'
              return 1
            }
            candidate="game-touchpad-$$-$RANDOM.service"
            if ! ${pkgs.systemd}/bin/systemd-run --user --quiet --collect \
                --unit="$candidate" \
                --property=Type=exec --property=StandardOutput=null \
                ${pkgs.evtest}/bin/evtest --grab "$device"; then
              report 'Touchpad service failed. Check the user session.'
              return 1
            fi
            unit=$candidate
            ${pkgs.coreutils}/bin/sleep 0.2
            if ! ${pkgs.systemd}/bin/systemctl --user is-active \
                --quiet "$unit"; then
              report 'Touchpad grab failed. Check permissions and other grabs.'
              return 1
            fi
          }

          # Release our grab before sending any command failure notification.
          release_touchpad() {
            if [[ -n "$unit" ]]; then
              ${pkgs.systemd}/bin/systemctl --user stop "$unit" \
                2>/dev/null || true
              unit=""
            fi
          }

          # Forward a signal to the command and exit through the cleanup trap.
          # Arguments: signal name and conventional shell exit status.
          on_signal() {
            if [[ -n "$child_pid" ]]; then
              kill -s "$1" "$child_pid" 2>/dev/null || true
            fi
            exit "$2"
          }

          # Preserve arguments, stdin and the command exit status.
          run_command() {
            local status=0
            "$@" <&0 &
            child_pid=$!
            wait "$child_pid" || status=$?
            child_pid=""
            release_touchpad
            if (( status != 0 )); then
              report "Command exited with status $status."
            fi
            return "$status"
          }

          # Validate wrapper options before grabbing input.
          main() {
            local mode=xbox
            case "''${1-}" in
              -h|--help) usage; return 0 ;;
              --ps5|--xbox) mode=''${1#--}; shift ;;
            esac
            if [[ ''${1-} != -- || $# -lt 2 || -z ''${2-} ]]; then
              usage >&2
              return 2
            fi
            shift
            app=''${1##*/}
            trap release_touchpad EXIT
            trap 'on_signal TERM 143' TERM
            trap 'on_signal INT 130' INT
            trap 'on_signal HUP 129' HUP
            if [[ "$mode" == ps5 ]]; then grab_touchpad || return 1; fi
            run_command "$@"
          }

          main "$@"
        '';
      })
    ];
}
