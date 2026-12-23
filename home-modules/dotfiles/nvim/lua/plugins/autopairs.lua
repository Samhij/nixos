return {
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
      check_ts = true, -- use Treesitter to avoid pairing inside strings/comments
    },
  },
}

