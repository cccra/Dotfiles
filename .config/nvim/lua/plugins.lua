local execute = vim.api.nvim_command
local fn = vim.fn

local install_path = fn.stdpath('data')..'/site/pack/packer/start/packer.nvim'

if fn.empty(fn.glob(install_path)) > 0 then
  execute('!git clone https://github.com/wbthomason/packer.nvim '..install_path)
  execute 'packadd packer.nvim'
end

return require('packer').startup(function()
use 'wbthomason/packer.nvim'
-- Fuzzy find files (<leader>ff)
use 'junegunn/fzf.vim'
-- Manage git within Vim (:Magit)
use 'jreybert/vimagit'
-- Vim for note-taking (similar to Org mode in Emacs) (<leader>ww or `nvim -c VimwikiIndex` from terminal)
use 'vimwiki/vimwiki'
-- Filetype-aware automatic commenting (gcc)
use 'tpope/vim-commentary'
-- Quickly surround text objects with parentheses, quotation marks, etc
use 'tpope/vim-surround'
-- Synchronised cursors at multiple locations. I use this with some snippets
use 'terryma/vim-multiple-cursors'
-- Extends Vim's ability to highlight matching parentheses
use {'andymass/vim-matchup', event = 'VimEnter'}
-- File tree
use 'kyazdani42/nvim-tree.lua'
-- Linting and fixing
use {'dense-analysis/ale',
	ft = {'sh', 'zsh', 'bash', 'c', 'cpp', 'cmake', 'html', 'python'},
	cmd = 'ALEEnable',
	config = 'vim.cmd[[ALEEnable]]'}
use 'neovim/nvim-lspconfig'
-- Autocompletion
use 'hrsh7th/nvim-compe'
-- Lots of useful LaTeX things
use {'lervag/vimtex', ft = 'tex'}
-- Extended python syntax highlighting
use {'numirias/semshi', run = ':UpdateRemotePlugins'}
-- Distraction-free mode (<leader>g)
use 'junegunn/goyo.vim'
-- Briefly highlight yanked text for reassurance
use 'machakann/vim-highlightedyank'
-- Highlight colour codes in the colour that they represent
use 'ap/vim-css-color'
-- Visual indentation guide (<leader>ig)
use 'nathanaelkane/vim-indent-guides'
end)
