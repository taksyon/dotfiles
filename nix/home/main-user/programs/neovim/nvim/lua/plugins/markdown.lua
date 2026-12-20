-- nix/home/main-user/programs/neovim/nvim/lua/plugins/markdown.lua
-- render-markdown.nvim: renders headings, code blocks, tables, checkboxes etc.
-- in the buffer while in normal mode; raw markdown shows on the cursor line
-- and in insert mode. Terminal nvim only: vscode-neovim doesn't display
-- nvim's extmarks/virtual text, so this does nothing inside VS Code.
return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" },
    cond = not vim.g.vscode,
    opts = {
      code = { sign = false, width = "block", right_pad = 1 },
      heading = { sign = false },
    },
    keys = {
      { "<leader>um", "<cmd>RenderMarkdown toggle<cr>", ft = "markdown", desc = "Toggle Render Markdown" },
    },
  },
}
