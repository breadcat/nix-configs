{
  programs.swayimg.enable = true;
  xdg.configFile."swayimg/init.lua".text = ''
    -- delete the current file from disk
    swayimg.viewer.on_key("Ctrl-Delete", function()
      local img = swayimg.viewer.get_image()
      if img then
        local ok, err = os.remove(img.path)
        if ok then
          swayimg.imagelist.remove(img.path)
        else
          swayimg.text.status = "Delete failed: " .. err
        end
      end
    end)

    -- quit with q in every mode
    for _, mode in ipairs({ swayimg.viewer, swayimg.slideshow, swayimg.gallery }) do
      mode.on_key("q", function()
        swayimg.exit()
      end)
    end
  '';
}
