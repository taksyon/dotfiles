-- nix/home/main-user/programs/neovim/nvim/lua/plugins/extras.lua
-- LazyVim extras are imported in config/lazy.lua (import order matters) or
-- toggled with :LazyExtras (recorded in lazyvim.json). Overrides go here.
return {
  -- nil comes from Nix (programs.neovim.extraPackages), not Mason
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { nil_ls = { mason = false } } },
  },
}
