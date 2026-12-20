_:

{
  catppuccin = {
    enable = true;
    autoEnable = true;
    flavor = "frappe";
    accent = "teal";
    # catppuccin-nvim is configured by the Lua config.
    nvim.enable = false;
    # Its palette is never referenced because the prompt format is hex-coded.
    starship.enable = false;
    # Pulled in only by the global enable; no Foliate here.
    foliate.enable = false;
  };
}
