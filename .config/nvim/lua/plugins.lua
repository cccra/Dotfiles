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
use {'junegunn/fzf.vim', cmd = {'Files', 'GFiles', 'Buffers', 'Rg'}}
use {'junegunn/fzf'}
-- Manage git within Vim (:Neogit)
-- use {'jreybert/vimagit', ft = 'magit', cmd = {'Magit', 'MagitOnly'}}
use {'TimUntersberger/neogit', cmd = 'Neogit'}
-- Vim for note-taking (similar to Org mode in Emacs) (<leader>ww or `nvim -c VimwikiIndex` from terminal)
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
use {'tpope/vim-surround', 	keys = {'ys', 'cs', 'ds'}}
-- Synchronised cursors at multiple locations. I use this with some snippets
use {'terryma/vim-multiple-cursors', cmd = 'MultipleCursorsFind'}
-- Extends Vim's ability to recognise matching parentheses
use {'RRethy/vim-illuminate', event = 'BufRead'}
-- Language server linting and fixing
use {'neovim/nvim-lspconfig',
	ft = {'python', 'sh', 'tex'},
	config = function()
		require('nvim-lspconfig')
	end }
-- Autocompletion
use {'hrsh7th/nvim-compe',
	event = 'InsertEnter',
	config = function()
		require('nvim-compe')
	end }
-- File tree
use {
	'kyazdani42/nvim-tree.lua',
	cmd = {'NvimTreeToggle', 'NvimTreeFindFile'},
	config = function()
	    require('nvim-tree-conf')
	end }
-- Lots of useful LaTeX things
use {'lervag/vimtex', ft = 'tex'}
-- Extended python syntax highlighting
use {'numirias/semshi', run = ':UpdateRemotePlugins', ft = 'python'}
-- Distraction-free mode (<leader>g)
use {'folke/zen-mode.nvim',
	cmd = 'ZenMode',
	config = function()
		require('zen-mode').setup {
			window = {
				backdrop = 1, -- shade the backdrop of the Zen window. Set to 1 to keep the same as Normal
				width = 110, -- width of the Zen window
				height = .8, -- height of the Zen window
				options = {
					signcolumn = 'no', -- disable signcolumn
					number = false, -- disable number column
					relativenumber = false, -- disable relative numbers
					-- cursorline = false, -- disable cursorline
					-- cursorcolumn = false, -- disable cursor column
					-- foldcolumn = '0', -- disable fold column
					-- list = false, -- disable whitespace characters
				},
			},
			plugins = {
				-- disable some global vim options (vim.o...)
				-- comment the lines to not apply the options
				options = {
					enabled = true,
					ruler = false, -- disables the ruler text in the cmd line area
					showcmd = false, -- disables the command in the last line of the screen
				},
				gitsigns = { enabled = false }, -- disables git signs
			},
			-- callback where you can add custom code when the Zen window opens
			on_open = function(win)
			end,
			-- callback where you can add custom code when the Zen window closes
			on_close = function()
			end }
	end }
-- Briefly highlight yanked text for reassurance
use {'machakann/vim-highlightedyank', keys = 'y'}
-- Highlight colour codes in the colour that they represent
use {'norcalli/nvim-colorizer.lua',
	event = 'BufRead',
	config = function()
		require('colorizer').setup({'css';})
	end }
-- Visual indentation guide
use {'lukas-reineke/indent-blankline.nvim',
	event = 'BufRead',
	keys = {'i', '<Tab>'},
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
