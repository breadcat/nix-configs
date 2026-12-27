
{ pkgs, ... }:

{
    imports = [ ../scripts/wipeout-launcher.nix ];

    environment.systemPackages = [
    (pkgs.stdenvNoCC.mkDerivation rec {
      pname = "openantigrav";
      version = "20261207-8e331fb";

      src = pkgs.fetchurl {
        url = "https://github.com/topaxi/OpenAntiGrav/releases/download/nightly/OpenAntiGrav-nightly-${version}-linux-x86_64.tar.gz";
        hash = "sha256-LxI43JniUz9XDHo+PCqbmjbH4C5d4QO5JLkOJVALZWo=";
      };

      nativeBuildInputs = [
        pkgs.autoPatchelfHook
        pkgs.makeWrapper
      ];

      buildInputs = with pkgs; [
        stdenv.cc.cc.lib
        alsa-lib
        libxkbcommon
        wayland
        wayland-protocols
        libGL
        vulkan-loader
        systemd
        pipewire
      ];

      dontBuild = true;

      installPhase = ''
        runHook preInstall

        mkdir -p $out/share/openantigrav
        cp -r . $out/share/openantigrav

        mkdir -p $out/bin
        chmod +x $out/share/openantigrav/oag-game
        makeWrapper $out/share/openantigrav/oag-game $out/bin/oag-game \
          --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath buildInputs}

        runHook postInstall
      '';

      meta = {
        description = "OpenAntiGrav nightly release";
        homepage = "https://github.com/topaxi/OpenAntiGrav";
        license = pkgs.lib.licenses.mit;
        platforms = [ "x86_64-linux" ];
      };
    })
  ];
}
