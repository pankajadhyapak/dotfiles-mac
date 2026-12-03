-- Minimal Neovim config. Plugins: Telescope (+ plenary), installed by Neovim's built-in vim.pack.

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Theme: the terminal's own 16 colors (Ghostty's Catppuccin Mocha) instead of Neovim's palette
vim.o.termguicolors = false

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
  'https://github.com/nvim-mini/mini.statusline',
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/nvim-telescope/telescope.nvim',
}

-- Statusline as in kickstart: mode, git branch, diagnostics, file, LINE:COLUMN
local statusline = require 'mini.statusline'
statusline.setup { use_icons = true } -- Ghostty falls back to JetBrainsMono Nerd Font for icons
---@diagnostic disable-next-line: duplicate-set-field
statusline.section_location = function() return '%2l:%-2v' end

-- Statusline colors from Ghostty's palette (Catppuccin Mocha): the numbers are the terminal's 16 colors.
-- Mode blocks use `reverse`, so their text takes the terminal background color.
local function hl(group, opts) vim.api.nvim_set_hl(0, group, opts) end
hl('MiniStatuslineModeNormal', { ctermfg = 4, cterm = { reverse = true, bold = true } }) -- blue
hl('MiniStatuslineModeInsert', { ctermfg = 2, cterm = { reverse = true, bold = true } }) -- green
hl('MiniStatuslineModeVisual', { ctermfg = 5, cterm = { reverse = true, bold = true } }) -- pink
hl('MiniStatuslineModeReplace', { ctermfg = 1, cterm = { reverse = true, bold = true } }) -- red
hl('MiniStatuslineModeCommand', { ctermfg = 3, cterm = { reverse = true, bold = true } }) -- yellow
hl('MiniStatuslineModeOther', { ctermfg = 6, cterm = { reverse = true, bold = true } }) -- teal
hl('MiniStatuslineDevinfo', { ctermfg = 7, ctermbg = 0 }) -- git branch and diagnostics
hl('MiniStatuslineFileinfo', { ctermfg = 7, ctermbg = 0 }) -- file type, encoding, size
hl('MiniStatuslineFilename', { ctermfg = 7, ctermbg = 'NONE' })
hl('StatusLine', { ctermfg = 7, ctermbg = 'NONE' })
hl('StatusLineNC', { ctermfg = 8, ctermbg = 'NONE' })
hl('MiniStatuslineInactive', { ctermfg = 8, ctermbg = 'NONE' })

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
