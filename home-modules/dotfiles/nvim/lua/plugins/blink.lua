return {
  {
    "saghen/blink.cmp",
    version = "1.*",
    dependencies = {
      "rafamadriz/friendly-snippets", -- ready-to-use snippets for most languages
    },
    opts = {
      -- Keymap presets:
      -- "default"   -> <C-y> accepts, <C-n>/<C-p> navigates
      -- "super-tab" -> <Tab> accepts & jumps through snippets
      -- "enter"     -> <Enter> accepts, <Tab>/<S-Tab> navigates
      keymap = { preset = "enter" },

      appearance = {
        nerd_font_variant = "mono",
      },

      completion = {
        documentation = {
          auto_show = true, -- automatically show docs popup next to menu
          auto_show_delay_ms = 200,
        },
      },

      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },

      fuzzy = {
        implementation = "prefer_rust_with_warning",
      },
    },
  },
}

