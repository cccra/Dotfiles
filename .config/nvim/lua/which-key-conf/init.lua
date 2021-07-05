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
			windows = true, -- default bindings on <c-w>
			nav = true, -- misc bindings to work with windows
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

	require("which-key").register({ b = {
    	name = "Bibliographies",
    	b = "LaTeX Bibliography",
    	r = "Groff Bibliography",
    	},
	}, { prefix = "<leader>" }),

	require("which-key").register({ f = {
    	name = "Fuzzy-search",
    	b = "Buffers",
    	f = "Files",
    	r = "All file contents",
    	g = "Tracked with git",
    	},
	}, { prefix = "<leader>" }),

	require("which-key").register({ l = {
    	name = "Layout",
    	b = "Switch horizontal-vertical",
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

	require("which-key").register({ g = "Toggle Goyo" },
	{ prefix = "<leader>" }),

	require("which-key").register({ i = "which_key_ignore" },
	{ prefix = "<leader>" }),

	require("which-key").register({ G = "Manage git with Neogit" },
	{ prefix = "<leader>" }),

	require("which-key").register({ n = "Toggle file tree" },
	{ prefix = "<leader>" }),

	require("which-key").register({ N = "Focus current file in tree" },
	{ prefix = "<leader>" }),

	require("which-key").register({ o = "Toggle spellcheck" },
	{ prefix = "<leader>" }),

	require("which-key").register({ p = "Open compiled output" },
	{ prefix = "<leader>" }),

	require("which-key").register({ r = "Reload configuration" },
	{ prefix = "<leader>" }),

	require("which-key").register({ s = "Shellcheck" },
	{ prefix = "<leader>" }),

	require("which-key").register({ u = "Toggle visual undo" },
	{ prefix = "<leader>" }),

	require("which-key").register({ W = "Word count" },
	{ prefix = "<leader>" }),

-- SNIPPETS

	-- LaTeX

		-- sections
		require("which-key").register({ ["1"] = "New section" }, { prefix = ";", mode = "i" }),
		require("which-key").register({ ["2"] = "New subsection" }, { prefix = ";", mode = "i" }),
		require("which-key").register({ ["3"] = "New subsubsection" }, { prefix = ";", mode = "i" }),
		require("which-key").register({ ["4"] = "New subsubsubsection" }, { prefix = ";", mode = "i" }),
		require("which-key").register({ ["5"] = "New subsubsubsubsection" }, { prefix = ";", mode = "i" }),
		require("which-key").register({ ["6"] = "New subsubsubsubsubsection" }, { prefix = ";", mode = "i" }),

		-- styles
		require("which-key").register({ s = {
			name = "Text Styles",
			e = "Emphasis",
			i = "Italic",
			b = "Bold",
			u = "Underline",
			s = "Small caps",
			c = "Code",
			["^"] = "Superscript",
			},
		}, { prefix = ";", mode = 'i' }),

		-- environments
		require("which-key").register({ e = {
			name = "Environments",
			n = "New Environment",
			p = "New Environment around para",
			o = "Numbered list",
			u = "Bullet-point list",
			f = "Figure",
			w = "Wrapfigure",
			t = "Table",
			c = "Columns",
			i = "Inline equation",
			e = "Equation",
			a = "Aligned",
			},
		}, { prefix = ";", mode = 'i' }),
		require("which-key").register({ e = {
			name = "Environments",
			p = "New Environment around para",
			},
		}, { prefix = ";" }),

		-- packages
		require("which-key").register({ p = {
			name = "Packages",
			a = "Add new package",
			},
		}, { prefix = ";", mode = 'i' }),
		require("which-key").register({ p = {
			name = "Packages",
			a = "New Environment around para",
			b = "Add bibliography",
			},
		}, { prefix = ";" }),

		-- lists
		require("which-key").register({ l = {
			name = "Lists",
			i = "Add list item",
			},
		}, { prefix = ";", mode = 'i' }),
		require("which-key").register({ l = {
			name = "Lists",
			i = "Add list item",
			},
		}, { prefix = ";" }),

		-- maths
		require("which-key").register({ m = {
			name = "Maths",
			m = "Matrix",
			e = "Equivalent",
			x = "Times",
			s = "Subset",
			[">"] = "Maps to",
			t = "Therefore",
			I = "Implies",
			v = "Vector",
			h = "Hat ^",
			i = "Dotless 'i'",
			j = "Dotless 'j'",
			d = "Maths over-dot",
			D = "Mathe over-double-dot",
			b = "Last-ditch bold",
			["["] = "Left and right square brackets",
			["("] = "Left and right round brackets",
			},
		}, { prefix = ";", mode = 'i' }),
		require("which-key").register({ t = {
			name = "Trigonometry",
			s = "sin",
			S = "arcsin",
			c = "cos",
			C = "arccos",
			t = "tan",
			T = "arctan",
			},
		}, { prefix = ";m", mode = 'i' }),
		require("which-key").register({ n = {
			name = "Number Sets",
			N = "Natural number",
			Z = "Integer",
			Q = "Rational number",
			R = "Real number",
			C = "Complex number",
			I = "Imaginary number",
			},
		}, { prefix = ";m", mode = 'i' }),

		-- logic
		require("which-key").register({ l = {
			name = "Logical Symbols",
			n = "Not",
			o = "Or",
			["&"] = "And",
			i = "Implies",
			b = "Is implied by",
			f = "Iff",
			a = "For all",
			e = "There Exists",
			},
		}, { prefix = ";", mode = 'i' }),

		-- beamer
		require("which-key").register({ b = {
			name = "Beamer",
			f = "New frame",
			p = "Add pause",
			c = "New column",
			C = "double columns",
			},
		}, { prefix = ";", mode = 'i' }),
		require("which-key").register({ b = {
			name = "Beamer",
			p = "Add pause",
			},
		}, { prefix = ";" }),

}
