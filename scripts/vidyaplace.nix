{ vars, pkgs, ... }:

let
  vidyaplace-fhs = pkgs.buildFHSEnv {
    name = "vidyaplace-fhs";
    targetPkgs = pkgs: [
      pkgs.jdk8
      pkgs.curl
      pkgs.gnused
    ];
    runScript = pkgs.writeShellScript "vidyaplace-inner" ''
      # variables
      launcher_uri="https://vidyaplace.org/files/client/vidyaplace.jar"
      config_file="$HOME/.vscape2/settings.ini"
      declare -a configs=(
        "username=${vars.user.vidya}"
        "dropPosition=2"
        "enabled=true"
        "hideAfter=3"
        "legacyNpcs=false"
        "legacyObjects=true"
        "displayPing=true"
        "loginMusic=false"
        "lowDetail=false"
        "modernRendering=true"
        "orbsOnRight=false"
        "pixelScaling=1"
        "preferredWorld=2"
        "rememberCredentials=true"
        "rememberWorld=true"
        "sizeMode=RESIZABLE"
        "disableLoginResize=false"
      )

      # launcher binary
      if [ -f "/tmp/$(basename $launcher_uri)" ]; then
         echo "Launcher exists, skipping"
      else
         echo "Launcher doesn't exist, downloading."
         curl -s -o "/tmp/$(basename $launcher_uri)" "$launcher_uri"
      fi

      # config file
      if [ -f "$config_file" ]; then
        for kv in "''${configs[@]}"; do
          key=''${kv%%=*}
          value=''${kv#*=}
          # Replace key value if exists
          sed -i -E "s|^([[:space:]]*$key[[:space:]]*=[[:space:]]*).*|\1$value|" "$config_file"
        done
      else
        echo "Config doesn't exist so will not be patched until next run."
      fi

      # launch game
      echo "Launching game..."
      export _JAVA_AWT_WM_NONREPARENTING=1
      export MALLOC_ARENA_MAX=2
      exec java -Xmx2g -XX:MaxDirectMemorySize=512m \
           -XX:+ExitOnOutOfMemoryError \
           -XX:NativeMemoryTracking=summary \
           -jar "/tmp/$(basename $launcher_uri)"
    '';
  };

  vidyaplace = pkgs.writeShellScriptBin "vidyaplace" ''
    exec ${pkgs.systemd}/bin/systemd-run --user --scope --quiet --collect \
      -p MemoryHigh=3G \
      -p MemoryMax=4G \
      -p MemorySwapMax=0 \
      ${vidyaplace-fhs}/bin/vidyaplace-fhs "$@"
  '';

in {
  imports = [ ./vidyaplace-tears.nix ];
  environment.systemPackages = [ vidyaplace ];
}
