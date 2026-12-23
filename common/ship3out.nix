
{ pkgs, ... }:

let
  pname = "ship3out";
  version = "3";
  hash = "sha256-GtLQRnFglbzGgjOjCh9uQNjnpzZBRl2AjVs+VnC8eNE=";

  zip = pkgs.fetchurl {
    url = "https://codeberg.org/hueponik/ship3out/releases/download/v${version}/ship3out-v${version}-linux-x86_64-appimage.zip";
    inherit hash;
  };

  # The release is a zip with the AppImage inside.
  appimage = pkgs.runCommand "ship3out-${version}.AppImage" { nativeBuildInputs = [ pkgs.unzip ]; } ''
    unzip -q ${zip} -d unpacked
    mapfile -t found < <(find unpacked -type f -iname '*.AppImage')
    if [ "''${#found[@]}" -ne 1 ]; then
      echo "Expected exactly one AppImage in the zip. Contents:" >&2
      find unpacked >&2
      exit 1
    fi
    cp "''${found[0]}" $out
  '';

  contents = pkgs.appimageTools.extract { inherit pname version; src = appimage; };

  desktopItem = pkgs.makeDesktopItem {
    name = pname;
    desktopName = "Ship3out";
    comment = "WipEout 3: Special Edition, recovered";
    exec = pname;
    icon = pname;
    categories = [ "Game" ];
  };

  # Noncommercial license: https://codeberg.org/hueponik/ship3out/src/branch/master/LICENSE
  ship3out = pkgs.appimageTools.wrapType2 {
    inherit pname version;
    src = appimage;

    extraInstallCommands = ''
      mkdir -p $out/share
      cp -r ${desktopItem}/share/applications $out/share/
      if [ -e ${contents}/.DirIcon ]; then
        install -Dm644 "$(readlink -f ${contents}/.DirIcon)" $out/share/pixmaps/ship3out.png
      fi
    '';
  };
in
{
  environment.systemPackages = [ ship3out ];
}
