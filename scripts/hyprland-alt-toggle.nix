{ pkgs, ... }:

let
  hyprland-alt-toggle = pkgs.writeShellScriptBin "hyprland-alt-toggle" ''
    set -euo pipefail

    DRAG_KEY="mouse:272"
    RESIZE_KEY="mouse:273"
    DRAG_KEYS="ALT + $DRAG_KEY"
    RESIZE_KEYS="ALT + $RESIZE_KEY"

    hl_eval() {
        # Runs a Lua expression via hyprctl eval and surfaces errors.
        local expr="$1"
        local out
        if ! out="$(hyprctl eval "$expr" 2>&1)"; then
            echo "Error running: $expr" >&2
            echo "$out" >&2
            exit 1
        fi
        if [[ "$out" != "ok" ]]; then
            echo "Warning: unexpected response for: $expr" >&2
            echo "$out" >&2
        fi
    }

    # Succeeds if an ALT + <key> mouse bind is currently registered.
    # $1 = key, e.g. mouse:272. ALT is modmask 8.
    bound() {
        hyprctl binds -j | ${pkgs.jq}/bin/jq -e --arg k "$1" \
            'any(.[]; .mouse == true and .modmask == 8 and .key == $k)' \
            >/dev/null
    }

    do_unbind() {
        echo "Unbinding $DRAG_KEYS (drag) and $RESIZE_KEYS (resize)..."
        if bound "$DRAG_KEY"; then
            hl_eval "hl.unbind('$DRAG_KEYS')"
        fi
        if bound "$RESIZE_KEY"; then
            hl_eval "hl.unbind('$RESIZE_KEYS')"
        fi
        echo "Done. Alt+Click is now free for other apps."
    }

    do_rebind() {
        echo "Rebinding $DRAG_KEYS to window.drag and $RESIZE_KEYS to window.resize..."
        if ! bound "$DRAG_KEY"; then
            hl_eval "hl.bind('$DRAG_KEYS', hl.dsp.window.drag(), { mouse = true })"
        fi
        if ! bound "$RESIZE_KEY"; then
            hl_eval "hl.bind('$RESIZE_KEYS', hl.dsp.window.resize(), { mouse = true })"
        fi
        echo "Done. Hyprland's Alt+Click window drag/resize is restored."
    }

    case "''${1:-toggle}" in
        unbind)
            do_unbind
            ;;
        rebind)
            do_rebind
            ;;
        toggle)
            if ! bound "$DRAG_KEY"; then
                do_rebind
            else
                do_unbind
            fi
            ;;
        *)
            echo "Usage: $0 [unbind|rebind|toggle]" >&2
            exit 1
            ;;
    esac
  '';
in
{
  environment.systemPackages = [ hyprland-alt-toggle ];
}
