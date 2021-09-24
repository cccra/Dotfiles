local install_path = vim.fn.stdpath('data')..'/site/pack/packer/start/packer.nvim'

if vim.fn.empty(vim.fn.glob(install_path)) > 0 then
  vim.cmd('!git clone https://github.com/wbthomason/packer.nvim '..install_path)
  vim.cmd('packadd packer.nvim')
end

return require('packer').startup(function()
use 'wbthomason/packer.nvim'
use {'nvim-telescope/telescope.nvim',-- Fuzzy find files
	event = 'CmdlineEnter',
	ft = 'norg',
	config = function()
		require('telescope-conf')
	end,
	after = {'plenary.nvim', 'popup.nvim'},
	requires = {'nvim-lua/plenary.nvim', 'nvim-lua/popup.nvim'}
}
use {'TimUntersberger/neogit',-- Manage git within Vim
	cmd = 'Neogit',
	config = function()
		require('neogit-conf')
	end
}
-- use {'vimwiki/vimwiki',-- Vim for note-taking
-- 	ft = 'markdown'
-- }
use {'terrortylor/nvim-comment',-- Filetype-aware automatic commenting (gcc)
	keys = 'gc',
	cmd = 'CommentToggle',
	config = function()
	    require('nvim_comment').setup()
	end
}
use {'machakann/vim-sandwich',-- Quickly surround text objects with parentheses, etc.
	keys = 's'
}
use {'RRethy/vim-illuminate',-- Extends Vim's ability to recognise matching parentheses
	config = function()
		require('illuminate-conf')
	end
}
use {'neovim/nvim-lspconfig',-- Language server linting and fixing
	ft = {'python', 'sh', 'bash', 'tex', 'lua'},
	cmd = {'LspInstall', 'LspUninstall'},
}
use {'kabouzeid/nvim-lspinstall',
	cmd = {'LspInstall', 'LspUninstall'},
	after = 'nvim-lspconfig',
	config = function()
		require('nvim-lspinstall-conf')
	end
}
use {'hrsh7th/nvim-cmp',-- Autocompletion
	event = 'InsertEnter',
	ft = 'norg',
	config = function()
		require('cmp-conf')
	end
}
use {'hrsh7th/cmp-buffer', after = 'nvim-cmp'}
use {'hrsh7th/cmp-nvim-lsp', after = 'nvim-cmp'}
use {'hrsh7th/cmp-nvim-lua', after = 'nvim-cmp'}
use {'hrsh7th/cmp-path', after = 'nvim-cmp'}
use {'kyazdani42/nvim-tree.lua',-- File tree
	cmd = {'NvimTreeToggle', 'NvimTreeFindFile'},
	config = function()
	    require('nvim-tree-conf')
	end
}
use {'nvim-treesitter/nvim-treesitter',-- Extended syntax highlighting
	run = ':TSUpdate',
	-- ft = {'python', 'sh', 'bash', 'tex', 'lua', 'c', 'bib', 'html', 'css', 'norg'},
	config = function()
		require('treesitter-conf')
	end
}
use {'folke/zen-mode.nvim',-- Distraction-free mode (<leader>g)
	cmd = 'ZenMode',
	config = function()
		require('zen-mode-conf')
	end
}
use {'norcalli/nvim-colorizer.lua',-- Highlight colour codes
	ft = 'css',
	cmd = 'ColorizerAttachToBuffer',
	config = function()
		require('colorizer').setup{'css'}
	end
}
use {'lukas-reineke/indent-blankline.nvim',-- Visual indentation guide
	event = 'BufReadPre',
	config = function()
		require('indent-blankline-conf')
	end
}
use {'simnalamburt/vim-mundo',-- Graphical undo
	cmd = 'MundoToggle',
	config = function()
		require('mundo-conf')
	end
}
use {'folke/which-key.nvim',-- Key binding hints
	keys = {'<leader>', '`', "'", '"', 'z', 'g'},
	config = function()
		require('which-key-conf')
	end
}
use {'nvim-neorg/neorg',
    config = function()
		require('neorg-conf')
    end,
    requires = {'nvim-lua/plenary.nvim', 'vhyrro/neorg-telescope'},
	after = {'nvim-treesitter', 'nvim-cmp', 'telescope.nvim'},
}
end)
