-- Minimal Neovim config. Plugins: Catppuccin, mini.statusline, Telescope (+ plenary), installed by Neovim's built-in vim.pack.

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.o.termguicolors = true -- 24-bit colors, which the Catppuccin theme needs

-- Basics
vim.o.number = true
vim.o.relativenumber = true
vim.o.mouse = 'a'
vim.o.clipboard = 'unnamedplus' -- yank and paste with the macOS clipboard
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = 'yes'
vim.o.cursorline = true
vim.o.scrolloff = 10

-- Visual settings from kickstart.nvim
vim.o.showmode = false -- the statusline below shows the mode
vim.o.breakindent = true -- wrapped lines keep their indent
vim.o.list = true -- show tabs, trailing spaces and non-breaking spaces
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.o.inccommand = 'split' -- preview :s substitutions live
vim.o.timeoutlen = 300 -- key sequences time out sooner
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.undofile = true
vim.o.updatetime = 250
vim.o.confirm = true -- ask to save instead of failing on :q with changes
vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.smartindent = true
vim.o.wrap = false

-- Keys
vim.keymap.set('n', '<Esc>', '<Cmd>nohlsearch<CR>') -- clear search highlight
vim.keymap.set('n', '<leader>w', '<Cmd>write<CR>', { desc = 'Save' })
vim.keymap.set('n', '<C-h>', '<C-w>h')
vim.keymap.set('n', '<C-j>', '<C-w>j')
vim.keymap.set('n', '<C-k>', '<C-w>k')
vim.keymap.set('n', '<C-l>', '<C-w>l')

-- Highlight what was just yanked
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function() vim.hl.on_yank() end,
})

-- Plugins
vim.pack.add {
  { src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' },
  'https://github.com/nvim-mini/mini.statusline',
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/nvim-telescope/telescope.nvim',
}

-- Theme: Catppuccin Mocha, the same palette as Ghostty. It also colors Telescope and the statusline.
require('catppuccin').setup { flavour = 'mocha' }
vim.cmd.colorscheme 'catppuccin'

-- Statusline as in kickstart: mode, git branch, diagnostics, file, LINE:COLUMN
local statusline = require 'mini.statusline'
statusline.setup { use_icons = true } -- Ghostty falls back to JetBrainsMono Nerd Font for icons
---@diagnostic disable-next-line: duplicate-set-field
statusline.section_location = function() return '%2l:%-2v' end

-- Telescope. find_files shows hidden files and follows symlinks (dotfiles are mostly both);
-- .gitignore and .ignore files still hide what they list.
require('telescope').setup {
  pickers = {
    find_files = {
      find_command = { 'fd', '--type', 'f', '--hidden', '--follow', '--exclude', '.git', '--color', 'never' },
    },
  },
}
local builtin = require 'telescope.builtin'
vim.keymap.set('n', '<leader><leader>', builtin.find_files, { desc = 'Find files' })
vim.keymap.set('n', '<leader>/', builtin.live_grep, { desc = 'Search text (ripgrep)' })
vim.keymap.set('n', '<leader>b', builtin.buffers, { desc = 'Open buffers' })
vim.keymap.set('n', '<leader>r', builtin.oldfiles, { desc = 'Recent files' })
vim.keymap.set('n', '<leader>h', builtin.help_tags, { desc = 'Help' })
