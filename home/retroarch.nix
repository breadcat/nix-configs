{ lib, pkgs, ... }:

    # Frontends: pegasus-frontend
    # Game engines: corsix-th, eduke32, openra, openrct2, openttd
    # Tools: mame-tools, moonlight-qt
    # Waiting: cemu, gopher64, rpcs3, xemu

let
  cores = [
    # sort:start
    "dolphin"
    "flycast"
    "genesis-plus-gx"
    "melondsds"
    "mesen"
    "mgba"
    "parallel-n64"
    "pcsx2"
    "ppsspp"
    "sameboy"
    "snes9x"
    # sort:end
    ];

  # Build goosestation from source
  goosestation = import ../common/goosestation.nix { inherit lib pkgs; };
  coreInfo = pkgs.symlinkJoin {
    name = "libretro-core-info-with-goosestation";
    paths = [ pkgs.libretro-core-info goosestation ];
  };
in

{
  programs.retroarch = {
    enable = true;
    cores = lib.genAttrs cores (_: { enable = true; }) // {
      goosestation = { enable = true; package = goosestation; };
    };
    settings = {
      # sort:start
      audio_driver = "pipewire";
      audio_enable_menu = "true";
      audio_enable_menu_bgm = "true";
      audio_enable_menu_cancel = "true";
      audio_enable_menu_notice = "true";
      audio_enable_menu_ok = "true";
      audio_enable_menu_scroll = "true";
      audio_mixer_mute_enabled = "false";
      content_show_favorites = "false";
      content_show_images = "false";
      content_show_netplay = "false";
      content_show_playlists = "false";
      content_show_video = "false";
      input_driver = "wayland";
      libretro_info_path = "${coreInfo}/share/retroarch/cores";
      menu_driver = "xmb";
      rgui_browser_directory = "/tank/media/games";
      savefile_directory = "~/vault/saves";
      savestate_directory = "~/vault/saves/states";
      system_directory = "/tank/media/games/.firmware";
      video_driver = "vulkan";
      video_fullscreen = "true";
      xmb_menu_color_theme = "21";
      xmb_theme = "1";
      # sort:end
    };
  };
}
