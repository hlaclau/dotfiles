-- Catppuccin Mocha
-- start screen colors (sakura pinks) on top of the colorscheme
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    local sakura = "#ffb7c5"
    local accent, text = "#cba6f7", "#cdd6f4" -- mauve, text
    local set = vim.api.nvim_set_hl
    set(0, "DashboardArt", { fg = sakura })
    set(0, "DashboardTitle", { fg = accent, bold = true })
    set(0, "SnacksDashboardIcon", { fg = accent })
    set(0, "SnacksDashboardKey", { fg = sakura, bold = true })
    set(0, "SnacksDashboardDesc", { fg = text })
    set(0, "SnacksDashboardFooter", { fg = sakura, italic = true })
  end,
})

return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = { flavour = "mocha" },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      -- "catppuccin" alone resolves to the built-in nvim theme, so use the full flavour name
      colorscheme = "catppuccin-mocha",
    },
  },
}
