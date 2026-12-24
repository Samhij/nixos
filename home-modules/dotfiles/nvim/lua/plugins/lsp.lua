return {
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "neovim/nvim-lspconfig",
      "saghen/blink.cmp",
    },
    config = function()
      local capabilities = require("blink.cmp").get_lsp_capabilities()

      -- Apply blink.cmp capabilities to all LSP servers
      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            diagnostics = {
              globals = { "vim" },
            },
          },
        },
      })

      vim.lsp.config("clangd", {
        cmd = {
          "clangd",
          "--query-driver=/run/current-system/sw/bin/clang,/run/current-system/sw/bin/gcc",
        },
      })

      require("mason-lspconfig").setup({
        ensure_installed = { "lua_ls" },
      })
    end,
  },
}

