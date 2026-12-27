{ pkgs, ... }:

let
  wipeout-launcher = pkgs.writeShellScriptBin "wipeout-launcher" ''
    set -u

    GAME_DIR="/tank/media/games"

    declare -a labels=()
    declare -a paths=()

    shopt -s nocasematch

    while IFS= read -r -d "" path; do
      filename="''${path##*/}"
      label=""

      case "$filename" in
        "WipEout 3 - Special Edition (Europe) (En,Fr,De,Es,It).chd")
          label="WipEout 3"
          ;;
        "WipEout Pure (Europe) (En,Fr,De,Es,It).chd")
          label="WipEout Pure"
          ;;
        "WipEout Pulse (Europe) (En,Fr,De,Es,It).iso")
          label="WipEout Pulse"
          ;;
        "WipEout HD Fury (Europe) (En,Fr,De,Es,It,Nl,Pt,Sv,No,Da,Fi,Ru).iso")
          label="WipEout HD Fury"
          ;;
        *)
          continue
          ;;
      esac

      labels+=("$label")
      paths+=("$path")

    done < <(
      find "$GAME_DIR" -maxdepth 2 -type f -print0
    )

    # Exit silently if no games were found.
    (( ''${#labels[@]} > 0 )) || exit 0

    declare -A seen=()
    declare -a menu=()

    for i in "''${!labels[@]}"; do
      label="''${labels[$i]}"

      if [[ -n "''${seen[$label]+yes}" ]]; then
        labels[$i]="$label - ''${paths[$i]##*/}"
      else
        seen["$label"]=1
      fi
    done

    menu=("''${labels[@]}")

    selected=$(
      printf '%s\n' "''${menu[@]}" |
        ${pkgs.tofi}/bin/tofi --prompt-text "Select game: "
    ) || exit 0

    [[ -n "$selected" ]] || exit 0

    for i in "''${!labels[@]}"; do
      if [[ "''${labels[$i]}" == "$selected" ]]; then
        path="''${paths[$i]}"

        case "''${path##*/}" in
          "WipEout 3 - Special Edition (Europe) (En,Fr,De,Es,It).chd")
            exec ship3out --preset remastered -f --disc-image "$path"
            ;;
          *)
            exec oag-game "$path"
            ;;
        esac
      fi
    done

    exit 0
  '';
in
{
  environment.systemPackages = [ wipeout-launcher ];
}
