# Build goosestation libretro core from source
{ lib, pkgs }:

let
  # Pinned master as of 2026-12-21
  builderRev = "374e765ef7ef64e3af173239482ababc8674779f";
  upstreamSha256 = null;

  builderSrc = builtins.fetchGit {
    url = "https://codeberg.org/hueponik/goosestation-builder.git";
    rev = builderRev;
  };

  upstreamCommit = lib.trim (builtins.readFile "${builderSrc}/UPSTREAM_COMMIT");

  upstreamTarball = builtins.fetchurl ({
    url = "https://github.com/stenzek/duckstation/archive/${upstreamCommit}.tar.gz";
    name = "duckstation-${upstreamCommit}.tar.gz";
  } // lib.optionalAttrs (upstreamSha256 != null) { sha256 = upstreamSha256; });

  offlineCurl = pkgs.writeShellScriptBin "curl" ''
    out="" url="" remote=""
    while [ $# -gt 0 ]; do
      case "$1" in
        -o|--output|-[!-]*o) out="$2"; shift ;;
        -O|-[!-]*O|--remote-name) remote=1 ;;
        --retry|--retry-delay|--connect-timeout) shift ;;
        http://*|https://*) url="$1" ;;
      esac
      shift
    done
    case "$url" in
      *${upstreamCommit}*) ;;
      *) echo "offline curl: unexpected download: $url" >&2; exit 1 ;;
    esac
    [ -n "$remote" ] && out="''${url##*/}"
    if [ -n "$out" ] && [ "$out" != - ]; then
      mkdir -p "$(dirname "$out")"
      cp ${upstreamTarball} "$out"
      chmod u+w "$out"
    else
      cat ${upstreamTarball}
    fi
  '';

  goosestation = pkgs.clangStdenv.mkDerivation {
    pname = "libretro-goosestation";
    version = "0-unstable-2026-12-21";
    src = builderSrc;

    strictDeps = true;
    nativeBuildInputs = with pkgs; [
      offlineCurl
      cmake
      ninja
      pkg-config
      ed
      rsync
      git
      python3
      patchelf
      zstd
      llvmPackages.llvm
      llvmPackages.lld
    ];

    buildInputs = with pkgs; [
      zlib
      zstd
      libjpeg
      libpng
      libwebp
      cpuinfo
      systemd
      vulkan-headers
      shaderc
      spirv-cross
      libglvnd
    ];

    dontUseCmakeConfigure = true;
    dontUseNinjaBuild = true;
    dontUseNinjaInstall = true;
    dontUseNinjaCheck = true;
    dontConfigure = true;

    postPatch = "patchShebangs .";

    buildPhase = ''
      runHook preBuild
      export HOME="$TMPDIR"
      export CMAKE_BUILD_PARALLEL_LEVEL="$NIX_BUILD_CORES"
      # Skip the Makefile's "Linux extras" step, which clones from GitHub.
      # cpuinfo comes from nixpkgs (see buildInputs) instead.
      mkdir -p .cache/linux-x86_64/deps
      touch .cache/linux-x86_64/deps/.deps-ready
      make linux
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      install -Dm755 dist/linux-x86_64/goosestation_libretro.so \
        "$out/lib/retroarch/cores/goosestation_libretro.so"
      install -Dm644 goosestation_libretro.info \
        "$out/share/retroarch/cores/goosestation_libretro.info"
      runHook postInstall
    '';

    postFixup = ''
      patchelf --add-rpath ${lib.makeLibraryPath (with pkgs; [
        shaderc
        spirv-cross
        vulkan-loader
        libglvnd
        systemd
      ])} "$out/lib/retroarch/cores/goosestation_libretro.so"
    '';

    # Always build here
    preferLocalBuild = true;
    allowSubstitutes = false;

    passthru = {
      core = "goosestation";
      libretroCore = "/lib/retroarch/cores";
    };

    meta = {
      description = "GooseStation libretro core (patched DuckStation)";
      homepage = "https://codeberg.org/hueponik/goosestation-builder";
      license = lib.licenses.cc-by-nc-nd-40;
      platforms = [ "x86_64-linux" ];
    };
  };
in
goosestation
