vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true

-- Errors and warnings appear after the affected line in normal mode.
local diagnostic_virtual_text = {
  prefix = "",
  virt_text_pos = "eol",
  severity = {
    vim.diagnostic.severity.ERROR,
    vim.diagnostic.severity.WARN,
  },
}

vim.diagnostic.config({
  severity_sort = true,
  update_in_insert = false,
  virtual_lines = false,
  virtual_text = diagnostic_virtual_text,
})

local diagnostic_virtual_text_group =
  vim.api.nvim_create_augroup("diagnostic_virtual_text_mode", { clear = true })

vim.api.nvim_create_autocmd("InsertEnter", {
  group = diagnostic_virtual_text_group,
  callback = function()
    vim.diagnostic.config({ virtual_text = false })
  end,
})

vim.api.nvim_create_autocmd("InsertLeave", {
  group = diagnostic_virtual_text_group,
  callback = function()
    vim.diagnostic.config({ virtual_text = diagnostic_virtual_text })
  end,
})

