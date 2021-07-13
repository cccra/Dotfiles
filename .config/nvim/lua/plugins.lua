local execute = vim.api.nvim_command
local fn = vim.fn

local install_path = fn.stdpath('data')..'/site/pack/packer/start/packer.nvim'

if fn.empty(fn.glob(install_path)) > 0 then
  execute('!git clone https://github.com/wbthomason/packer.nvim '..install_path)
  execute 'packadd packer.nvim'
end

return require('packer').startup(function()
use 'wbthomason/packer.nvim'
use 'nvim-lua/plenary.nvim'
-- Fuzzy find files (<leader>ff)
use {'junegunn/fzf.vim',
	cmd = {'Files', 'GFiles', 'Buffers', 'Rg'},
	config = function()
		require('fzf-conf')
	end }
use {'junegunn/fzf'}
-- Manage git within Vim (:Neogit)
-- use {'TimUntersberger/neogit', cmd = 'Neogit'}
use {'jreybert/vimagit', cmd = 'Magit'}
-- Vim for note-taking (similar to Org mode in Emacs) (<leader>ww or `nvim -c VimwikiIndex` from terminal)
use {'vimwiki/vimwiki', ft = 'markdown', branch = 'dev'}
use {'vhyrro/neorg',
	event = 'Bufread,BufNewFile *.norg',
	after = 'plenary.nvim',
    config = function()
        require('neorg').setup {
            -- Tell Neorg what modules to load
            load = {
                ['core.defaults'] = {}, -- Load all the default modules
				['core.keybinds'] = { -- Configure core.keybinds
                    config = {
                        default_keybinds = true, -- Generate the default keybinds
                        neorg_leader = '<Leader>w'
                    }
                },
                ['core.norg.concealer'] = {}, -- Allows for use of icons
                ['core.norg.dirman'] = { -- Manage your directories with Neorg
                    config = {
                        workspaces = {
                            my_workspace = '~/dox/.notes'
                        }
                    }
                }
            },
        }
    end }
-- Filetype-aware automatic commenting (gcc)
use {'terrortylor/nvim-comment',
	keys = 'gc',
	cmd = 'CommentToggle',
	config = function()
	    require('nvim_comment').setup()
	end }
-- Quickly surround text objects with parentheses, quotation marks, etc
use {'machakann/vim-sandwich', 	keys = {'sa', 'sd', 'sr'}}
-- Synchronised cursors at multiple locations. I use this with some snippets
use {'terryma/vim-multiple-cursors', cmd = 'MultipleCursorsFind'}
-- Extends Vim's ability to recognise matching parentheses
use {'RRethy/vim-illuminate',
	config = function()
		require('illuminate-conf')
	end }
-- Language server linting and fixing
use {'neovim/nvim-lspconfig',
	ft = {'python', 'sh', 'tex'},
	config = function()
		require('lspconfig-conf')
	end }
-- Autocompletion
use {'hrsh7th/nvim-compe',
	event = 'InsertEnter',
	config = function()
		require('compe-conf')
	end }
-- File tree
use { 'kyazdani42/nvim-tree.lua',
	cmd = {'NvimTreeToggle', 'NvimTreeFindFile'},
	config = function()
	    require('tree-conf')
	end }
-- Lots of useful LaTeX things
use {'lervag/vimtex',
	ft = 'tex',
	config = function()
		require('vimtex-conf')
	end }
-- Extended syntax highlighting
use { 'nvim-treesitter/nvim-treesitter',
	run = ':TSUpdate',
	config = function()
		require'nvim-treesitter.configs'.setup {
			highlight = {
				enable = true,
			},
			indent = {
				enable = false,
			},
		}
	end }
-- Distraction-free mode (<leader>g)
use {'folke/zen-mode.nvim',
	cmd = 'ZenMode',
	config = function()
		require('zen-mode-conf')
	end }
-- Briefly highlight yanked text for reassurance
-- use {'machakann/vim-highlightedyank', keys = 'y'}
-- Highlight colour codes in the colour that they represent
use {'norcalli/nvim-colorizer.lua',
	ft = 'css',
	config = function()
		require('colorizer').setup{'css';}
	end }
-- Visual indentation guide
use {'lukas-reineke/indent-blankline.nvim',
	event = 'BufRead',
	keys = {'i', '<Tab>'},
	config = function()
		require('indent-blankline-conf')
	end }
-- Graphical undo
use {'simnalamburt/vim-mundo',
	ft = 'mundo',
	cmd = 'MundoToggle',
	config = function()
		require('mundo-conf')
	end }
-- Key binding hints
use {'folke/which-key.nvim',
	config = function()
		require('which-key-conf')
	end }
end)
