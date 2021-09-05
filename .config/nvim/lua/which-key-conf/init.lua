require("which-key").setup {
	plugins = {
		marks = true, -- shows a list of your marks on ' and `
		registers = true, -- shows your registers on " in normal or <C-r> in INSERT mode
		-- the presets plugin, adds help for a bunch of default keybindings in Neovim
		-- No actual key bindings are created
		presets = {
			operators = false, -- adds help for operators like d, y, ... and registers them for motion / text object completion
			motions = false, -- adds help for motions
			text_objects = false, -- help for text objects triggered after entering an operator
			windows = false, -- default bindings on <c-w>
			nav = false, -- misc bindings to work with windows
			z = true, -- bindings for folds, spelling and others prefixed with z
			g = true, -- bindings for prefixed with g
		},
	},
	window = {
		border = "none", -- none, single, double, shadow
		position = "bottom", -- bottom, top
		margin = { 0, 0, 0, 0 }, -- extra window margin [top, right, bottom, left]
		padding = { 1, 0, 1, 0 }, -- extra window padding [top, right, bottom, left]
	},
	layout = {
		height = { min = 1, max = 25 }, -- min and max height of the columns
		width = { min = 20, max = 50 }, -- min and max width of the columns
		spacing = 3, -- spacing between columns
		align = "left", -- align columns left, center or right
	},
	show_help = true, -- show help message on the command line when the popup is visible
	triggers = auto, -- automatically setup triggers

	require("which-key").register({ ["<Tab>"] = {
    	name = "Tabs",
    	c = "Close current tab",
    	e = "Fuzzy find file in new tab",
    	n = "New tab",
    	o = "Close all other tabs",
    	},
	}, { prefix = "<leader>" }),

	require("which-key").register({ b = {
    	name = "Bibliographies",
    	b = "LaTeX Bibliography",
    	r = "Groff Bibliography",
    	},
	}, { prefix = "<leader>" }),

	require("which-key").register({ f = {
    	name = "Telescope fuzzy finder",
    	b = "Open vim buffers",
    	f = "Files",
    	r = "Grep for string",
    	R = "Live grep",
    	e = "Edit vim config",
    	},
	}, { prefix = "<leader>" }),

	require("which-key").register({ l = {
    	name = "Layout",
    	t = "Switch horizontal-vertical",
    	},
	}, { prefix = "<leader>" }),

	require("which-key").register({ t = {
    	name = "Templates",
    	b = "Beamer",
    	g = "Groff",
    	h = "HTML",
    	l = "LaTeX",
    	},
	}, { prefix = "<leader>" }),

	require("which-key").register({ c = "Compile" },
	{ prefix = "<leader>" }),

	require("which-key").register({ z = "Distraction free mode" },
	{ prefix = "<leader>" }),

	require("which-key").register({ i = "which_key_ignore" },
	{ prefix = "<leader>" }),

	require("which-key").register({ g = {
    	name = "Manage git with Magit",
    	g = "Open Magit in a new tab",
    	},
	}, { prefix = "<leader>" }),

	require("which-key").register({ n = "Toggle file tree" },
	{ prefix = "<leader>" }),

	require("which-key").register({ N = "Focus current file in tree" },
	{ prefix = "<leader>" }),

	require("which-key").register({ o = "Toggle spellcheck" },
	{ prefix = "<leader>" }),

	require("which-key").register({ p = "Open compiled output" },
	{ prefix = "<leader>" }),

	-- require("which-key").register({ r = "Reload configuration" },
	-- { prefix = "<leader>" }),

	require("which-key").register({ s = "Shellcheck" },
	{ prefix = "<leader>" }),

	require("which-key").register({ u = "Toggle visual undo" },
	{ prefix = "<leader>" }),

	require("which-key").register({ W = "Word count" },
	{ prefix = "<leader>" }),

	require("which-key").register({ [""] = "which_key_ignore" },
	{ prefix = "w", mode = "c" }),

	require("which-key").register({ [""] = "which_key_ignore" },
	{ prefix = "h", mode = "c" }),
}
