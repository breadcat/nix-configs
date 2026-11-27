
{ pkgs, ... }:

{
    imports = [ ../scripts/oag-launcher.nix ];

    environment.systemPackages = [
    (pkgs.stdenvNoCC.mkDerivation rec {
      pname = "openantigrav";
      version = "20261127-7449788";

      src = pkgs.fetchurl {
        url = "https://github.com/topaxi/OpenAntiGrav/releases/download/nightly/OpenAntiGrav-nightly-${version}-linux-x86_64.tar.gz";
        hash = "sha256-iYbF4Ss/ldgG7BVfxNzyfp4EPkiad4IYp4qVKJ5Te5c=";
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
