
{ pkgs, lib, ... }:

let
  abogen-cli = pkgs.writeShellApplication {
    name = "abogen-cli";

    runtimeInputs = [
      pkgs.uv
      pkgs.python312
      pkgs.espeak-ng
      pkgs.ffmpeg
    ];

    text = ''
      export UV_PYTHON="${pkgs.python312}/bin/python3.12"
      export UV_PYTHON_DOWNLOADS=never

      export LD_LIBRARY_PATH="${lib.makeLibraryPath [
        pkgs.stdenv.cc.cc.lib
      ]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

      exec uv tool run \
        --python "$UV_PYTHON" \
        --no-managed-python \
        --from abogen \
        abogen-cli "$@"
    '';
  };
in
{
  environment.systemPackages = [
    abogen-cli
  ];
}
