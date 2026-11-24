{ pkgs, ... }:

{
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    # sort:start
    alsa-lib
    libGL
    libglvnd
    libpulseaudio
    libxkbcommon
    mesa
    pipewire
    SDL2
    stdenv.cc.cc.lib
    vulkan-loader
    wayland
    zlib
    # sort:end
  ];
}
