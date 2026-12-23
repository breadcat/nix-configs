{ lib, pkgs, ... }: {

  environment.systemPackages = with pkgs; [
    # sort:start
    fastfetch
    ffmpeg
    file
    fish
    fzf
    git
    htop
    imagemagick
    jdupes
    killall
    lm_sensors
    mmv
    neovim
    rclone
    rsync
    syncthing
    tmux
    unzip
    # sort:end
  ];

  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    # sort:start
    "jocalsend"
    "libretro-genesis-plus-gx"
    "libretro-goosestation"
    "libretro-snes9x"
    "posy-cursors"
    "steam"
    "steam-unwrapped"
    "unrar"
    # sort:end
  ];

}
