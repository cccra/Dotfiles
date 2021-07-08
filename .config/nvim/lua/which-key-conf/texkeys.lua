require("which-key").setup {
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
