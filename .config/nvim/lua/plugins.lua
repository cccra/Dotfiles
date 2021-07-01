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
use {'jreybert/vimagit', ft = 'magit', cmd = {'Magit', 'MagitOnly'}}
-- Vim for note-taking (similar to Org mode in Emacs) (<leader>ww or `nvim -c VimwikiIndex` from terminal)
use {'vimwiki/vimwiki', branch = 'dev', ft = 'markdown'}
-- Filetype-aware automatic commenting (gcc)
use { "terrortylor/nvim-comment",
	keys = 'gc',
	cmd = "CommentToggle",
	config = function()
	    require('nvim_comment').setup()
	end }
-- Quickly surround text objects with parentheses, quotation marks, etc
use { "blackCauldron7/surround.nvim",
	keys = {'ys', 'cs', 'ds'},
	config = function()
    require "surround".setup {}
  end }
-- Synchronised cursors at multiple locations. I use this with some snippets
use {'terryma/vim-multiple-cursors', cmd = 'MultipleCursorsFind'}
-- Extends Vim's ability to recognise matching parentheses
use 'RRethy/vim-illuminate'
-- Language server linting and fixing
use {'neovim/nvim-lspconfig',
	config = function()
		require('nvim-lspconfig')
	end }
-- Autocompletion
use {'hrsh7th/nvim-compe',
	event = "InsertEnter",
	config = function()
		require('nvim-compe')
	end }
-- File tree
use {
	"kyazdani42/nvim-tree.lua",
	cmd = {"NvimTreeToggle", "NvimTreeFindFile"},
	config = function()
	    require('nvim-tree-conf')
	end }
-- Lots of useful LaTeX things
use {'lervag/vimtex', ft = 'tex'}
-- Extended python syntax highlighting
use {'numirias/semshi', run = ':UpdateRemotePlugins', ft = 'python'}
-- Distraction-free mode (<leader>g)
use {'junegunn/goyo.vim', cmd = 'Goyo'}
-- Briefly highlight yanked text for reassurance
use {'machakann/vim-highlightedyank', keys = 'y'}
-- Highlight colour codes in the colour that they represent
use { "norcalli/nvim-colorizer.lua",
        event = "BufRead",
        config = function()
            require("colorizer").setup({'css';})
        end }
-- Visual indentation guide
use {'lukas-reineke/indent-blankline.nvim',
	event = "BufRead",
	branch = 'lua',
	config = function()
		require('indent-blankline-config')
	end }
-- Graphical undo
use {'simnalamburt/vim-mundo', ft = 'mundo', cmd = 'MundoToggle'}
-- Key binding hints
use {'folke/which-key.nvim',
	config = function()
		require('which-key-conf')
	end }
end)
