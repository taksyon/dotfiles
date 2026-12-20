-- nix/home/main-user/programs/neovim/nvim/lua/plugins/colorscheme.lua
-- The criticality-shell's dark scheme (colors/criticality.lua) in place of
-- LazyVim's tokyonight. lualine's "auto" theme follows it.
return {
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "criticality" },
  },
}
