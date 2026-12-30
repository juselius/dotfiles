return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostic = {
        virtual_text = false,
        underline = true,
      },
      inlay_hints = { enabled = false, },
      servers = {
        bacon_ls = {
          enabled = diagnostics == "bacon-ls",
        },
        rust_analyzer = { enabled = false },
      },
    },
  },
}
