return {
  {
    -- highlight colors
    "catgoose/nvim-colorizer.lua",
    cmd = { "ColorizerToggle" },
    opts = {
      user_default_options = {
        RRGGBBAA = true,
        css = true, -- names, RGB, RRGGBB, rgb_fn, hsl_fn
      },
    }
  },
}
