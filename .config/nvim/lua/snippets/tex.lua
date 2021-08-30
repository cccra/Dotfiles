local map = vim.api.nvim_set_keymap
-- FUNCTIONS

--Inteligent line breaks for new environments (Yes, that's deliberately spelled wrong){{{
	function ConstNewlines()
		local cur = vim.fn.line('.')
		local prev = vim.fn.prevnonblank('.')
		local spaces = vim.fn.indent(prev)
		local ShiftWidth = vim.inspect(vim.opt.shiftwidth:get())
		local ind = spaces / ShiftWidth
		local i = 1
		if cur - prev >= 2 then
			if ind > 0 then
				while i <= ind do
					vim.cmd("norm A\t")
					i = i + 1
				end
			end
		elseif cur - prev == 1 then
			vim.cmd('norm o')
			if ind > 0 then
				while i <= ind do
					vim.cmd("norm A\t")
					i = i + 1
				end
			end
		else
			vim.cmd('norm o')
			vim.cmd('norm o')
			if ind > 0 then
				while i <= ind do
					vim.cmd("norm A\t")
					i = i + 1
				end
			end
		end
	end--}}}

--Add list item with correct indentation and where I probably want it based on surrounding lines{{{
	function ListItem()
		local cur = vim.fn.line('.')
		local spaces = vim.fn.indent(vim.fn.prevnonblank('.'))
		local ShiftWidth = vim.inspect(vim.opt.shiftwidth:get())
		local ind = spaces / ShiftWidth
		if string.match(vim.fn.getline(cur), "\\item .*$") then
			vim.cmd("norm o\\item ")
		elseif (string.match(vim.fn.getline(cur), "\\begin{enumerate}") or string.match(vim.fn.getline(cur), "\\begin{itemize}")) then
			vim.cmd("norm o\t\\item ")
		elseif not (string.match(vim.fn.getline(cur-1), "\\item .*$") or string.match(vim.fn.getline(cur), "^\\s*$")) then
			ConstNewlines()
			vim.cmd("norm a\\item ")
		elseif string.match(vim.fn.getline(cur), "^$") then
			if ind>0 then
				local i = 1
				while i <= ind do
					vim.cmd('norm A\t')
					i = i + 1
				end
			end
			vim.cmd("norm a\\item ")
		else
			vim.cmd("norm o\\item ")
		end
	end--}}}

--Automate adding Tikzmarks{{{
	function AutoTikz()
		local save_pos = vim.fn.getpos(".")
		local nxtblank = vim.fn.search('^$')
		vim.fn.setpos('.', save_pos)
		vim.fn.inputsave()
		local id = vim.fn.input('Identifier: ')
		local note = vim.fn.input('Annotation: ')
		local position = vim.fn.getchar('Below [b] or Beside [s]? ')
		if position == 'b' then
			horiz = vim.fn.input('HORIZONTAL Displacement: ')
			vert = tostring(-0.7)
			outer = tostring(90)
			inner = tostring(270)
			yshift = tostring(-0.8)
			xshift = tostring(-1)
		else
			horiz = tostring(14)
			vert = vim.fn.input('VERTICAL Displacement: ')
			outer = tostring(180)
			inner = tostring(0)
			yshift = tostring(1)
			xshift = tostring(0)
		end
		vim.fn.inputrestore()
		vim.cmd('norm a \\tikzmark{'..id..'}')
		if not string.match(vim.fn.getline(nxtblank+1), '.*\\begin{tikzpicture}.*') then
			vim.fn.append(nxtblank, '\\begin{tikzpicture}[remember picture, overlay]')
			vim.fn.append(nxtblank+1, '\\end{tikzpicture}')
			vim.fn.append(nxtblank+2, '')
		end
		local endtikz = vim.fn.search('end{tikzpicture}', 'n')
		vim.fn.append(endtikz-1, '\t\\node ('..id..'ex) at ('..horiz..'cm,'..vert..'cm) {'..note..'};')
		vim.fn.append(endtikz, '\t\\draw ('..id..'ex) to[out='..outer..',in='..inner..'] ([yshift='..yshift..'ex,xshift='..xshift..'ex] {pic cs:'..id..'});')
		vim.cmd('norm `^')
	end--}}}

--Returns the surrounding LaTeX environment{{{
	function SurrEnvLua()
		local BeginLine = vim.fn.getline(vim.fn.searchpairpos('^\\begin', '', '^\\end', 'bn')[0])
		local Env = vim.fn.matchstr(BeginLine, '{\zs.*\ze}')
		return Env
	end --}}}

--Add environment{{{
	function NewEnv()
		local env = vim.fn.input('Environment type: ')
		if not (env == '') then
			ConstNewlines()
			vim.cmd('norm a\\begin{'..env..'}')
			vim.cmd('norm o\\end{'..env..'}')
			vim.cmd('norm o<++>')
			vim.cmd('norm 2ko\t')
		end
	end--}}}

-- --Change environmnet{{{
-- 	function ChangeEnv()
-- 		local BeginLine = vim.fn.getline(vim.fn.searchpairpos('^\\begin', '', '^\\end', 'bn')[0])
-- 		local EndLine = vim.fn.getline(vim.fn.searchpairpos('^\\begin', '', '^\\end', 'n')[0])
-- 	end--}}}

--general
map('n', ';;', ';', { noremap = true, silent = true } )
map('n', '<Space><Space>', '/<++><CR>"_cf>', { noremap = true, silent = true } )
map('i', '<Space><Space>', '<Esc>/<++><CR>"_cf>', { noremap = true, silent = true } )
map('n', '<s-Space><s-Space>', '?<++><CR>"_cf>', { noremap = true, silent = true } )
map('i', '<s-Space><s-Space>', '<Esc>?<++><CR>"_cf>', { noremap = true, silent = true } )

-- styles
map('i', ';se', '\\emph{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
map('i', ';si', '\\textit{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
map('i', ';sb', '\\textbf{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
map('i', ';su', '\\underline{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
map('i', ';ss', '\\textsc{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
map('i', ';sc', '\\texttt{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
map('i', ';s^', '\\textsuperscript{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
map('i', ';s_', '\\textsubscript{}<Space><++><Esc>F}i', { noremap = true, silent = true } )

-- sections
map('i', ';1', '<c-o>:lua ConstNewlines()<CR>\\section{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
map('i', ';2', '<c-o>:lua ConstNewlines()<CR>\\subsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
map('i', ';3', '<c-o>:lua ConstNewlines()<CR>\\subsubsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
map('i', ';4', '<c-o>:lua ConstNewlines()<CR>\\subsubsubsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
map('i', ';5', '<c-o>:lua ConstNewlines()<CR>\\subsubsubsubsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
map('i', ';6', '<c-o>:lua ConstNewlines()<CR>\\subsubsubsubsubsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )

-- environments
map('i', ';en', '<c-o>:lua NewEnv()<cr>a', { noremap = true, silent = true } )
-- map('i', ';ep', '<Esc>vip>{jO<Backspace>\\begin{%DELRN%}<Esc>}ko<Backspace>\\end{%DELRN%}<Esc>{:MultipleCursorsFind<Space>%DELRN%<CR>c', { noremap = true, silent = true } )
-- map('n', ';ep', 'vip>{jO<Backspace>\\begin{%DELRN%}<Esc>}ko<Backspace>\\end{%DELRN%}<Esc>{:MultipleCursorsFind<Space>%DELRN%<CR>c', { noremap = true, silent = true } )
map('i', ';eo', '<c-o>:lua ConstNewlines()<CR>\\begin{enumerate}<CR>\\end{enumerate}<CR><++><Esc>kO<Tab>\\item<Space>', { noremap = true, silent = true } )
map('i', ';eu', '<c-o>:lua ConstNewlines()<CR>\\begin{itemize}<CR>\\end{itemize}<CR><++><Esc>kO<Tab>\\item<Space>', { noremap = true, silent = true } )
map('i', ';ef', '<c-o>:lua ConstNewlines()<CR>\\begin{figure}[h]<CR>\\centering<CR>\\includegraphics[width=\\textwidth]{<++>}<CR>\\caption{<++>}<CR>\\end{figure}<CR><++><Esc>4k0f=a', { noremap = true, silent = true } )
map('i', ';ew', '<c-o>:lua ConstNewlines()<CR>\\begin{wrapfigure}{}{3.5in}<CR>\\centering<CR>\\includegraphics[width=3in]{<++>}<CR>\\caption{<++>}<CR>\\end{wrapfigure}<CR><++><Esc>6k0/{}<CR>a', { noremap = true, silent = true } )
map('i', ';et', '<c-o>:lua ConstNewlines()<CR>\\begin{tabular}{}<CR><++><CR>\\end{tabular}<CR><++><Esc>3k$i', { noremap = true, silent = true } )
map('i', ';ec', '<c-o>:lua ConstNewlines()<CR>\\begin{multicols}{2}<CR><CR><CR>\\{columnsplit}<CR><CR><++><CR><CR>\\end{multicols}6ko', { noremap = true, silent = true } )
map('i', ';ei', '$$<++><Esc>F$i', { noremap = true, silent = true } )
map('i', ';ee', '<c-o>:lua ConstNewlines()<CR>\\begin{equation}<CR>\\end{equation}<CR><++><ESC>kO<Tab>', { noremap = true, silent = true } )
map('i', ';ea', '<c-o>:lua ConstNewlines()<CR>\\begin{align}<CR>\\end{align}<CR><++><Esc>kO<Tab>', { noremap = true, silent = true } )

-- packages
map('n', ';pb', "/\\\\usepac<CR>}I\\usepackage[backend=biber,style=mla]{biblatex}<CR>\\addbibresource{$BIB}<CR><Esc>/\\\\end{document}<CR>O\\printbibliography<Esc><c-o><c-o>", { noremap = true, silent = true } )
map('n', ';pa', 'G?usepackage<CR>o\\usepackage{}<Esc>i', { noremap = true, silent = true } )
map('i', ';pa', '<ESC>G?usepackage<CR>o\\usepackage{}<Esc>i', { noremap = true, silent = true } )

-- lists
map('i', ';i', '<Esc>:lua ListItem()<CR>A', { noremap = true, silent = true } )
map('n', ';i', ':lua ListItem()<CR>A', { noremap = true, silent = true } )

-- labels
map('n', ';la', 'A\\label{}<Esc>i', { noremap = true, silent = true } )
map('i', ';la', '\\label{}<Esc>i', { noremap = true, silent = true } )
map('i', ';lr', '\\ref{}<Space><++><Esc>F}i', { noremap = true, silent = true } )

-- annotate
map('i', ';a', '<Esc>:lua AutoTikz()<CR>a', { noremap = true, silent = true } )

-- citation
map('i', ';c', '\\autocite{}<Space><++><Esc>F}i', { noremap = true, silent = true } )

-- Maths
map('i', '//', '\\frac{}{<++>}<++><Esc>Fcla', { noremap = true, silent = true } )
map('i', ';mm', '<c-o>:lua ConstNewlines()<CR>\\begin{pmatrix}<CR>\\end{pmatrix}<CR><++><Esc>kO<Tab>', { noremap = true, silent = true } )
map('i', ';me', '\\equiv', { noremap = true, silent = true } )
map('i', ';mx', '\\times', { noremap = true, silent = true } )
map('i', ';m+', '\\pm', { noremap = true, silent = true } )
map('i', ';ms', '\\subset', { noremap = true, silent = true } )
map('i', ';m>', '\\mapsto', { noremap = true, silent = true } )
map('i', ';mt', '\\therefore', { noremap = true, silent = true } )
map('i', ';mI', '\\implies', { noremap = true, silent = true } )
map('i', ';mv', '\\vec{}<++><Esc>F}i', { noremap = true, silent = true } )
map('i', ';mh', '\\hat{}<++><Esc>F}i', { noremap = true, silent = true } )
map('i', ';mi', '\\imath', { noremap = true, silent = true } )
map('i', ';mj', '\\jmath', { noremap = true, silent = true } )
map('i', ';md', '\\dot{}<++><Esc>F}i', { noremap = true, silent = true } )
map('i', ';mD', '\\ddot{}<++><Esc>F}i', { noremap = true, silent = true } )
map('i', ';mb', '\\pmb{}<++><Esc>F}i', { noremap = true, silent = true } )
map('i', ';m[', '\\left[<Space><Space>\\right]<Space><++><Esc>F[la', { noremap = true, silent = true } )
map('i', ';m(', '\\left(<Space><Space>\\right)<Space><++><Esc>F(la', { noremap = true, silent = true } )
map('i', ';mts', '\\sin', { noremap = true, silent = true } )
map('i', ';mtS', '\\arcsin', { noremap = true, silent = true } )
map('i', ';mtc', '\\cos', { noremap = true, silent = true } )
map('i', ';mtC', '\\arccos', { noremap = true, silent = true } )
map('i', ';mtt', '\\tan', { noremap = true, silent = true } )
map('i', ';mtT', '\\arctan', { noremap = true, silent = true } )
map('i', ';mnN', '\\mathbb{N}', { noremap = true, silent = true } )
map('i', ';mnZ', '\\mathbb{Z}', { noremap = true, silent = true } )
map('i', ';mnQ', '\\mathbb{Q}', { noremap = true, silent = true } )
map('i', ';mnR', '\\mathbb{R}', { noremap = true, silent = true } )
map('i', ';mnC', '\\mathbb{C}', { noremap = true, silent = true } )
map('i', ';mnI', '\\mathbb{D}', { noremap = true, silent = true } )

-- Logic
map('i', ';Ln', '${\\neg}$', { noremap = true, silent = true } )
map('i', ';Lo', '${\\vee}$', { noremap = true, silent = true } )
map('i', ';L&', '${\\wedge}$', { noremap = true, silent = true } )
map('i', ';Li', '${\\rightarrow}$', { noremap = true, silent = true } )
map('i', ';Lb', '${\\leftarrow}$', { noremap = true, silent = true } )
map('i', ';Lf', '${\\leftrightarrow}$', { noremap = true, silent = true } )
map('i', ';La', '${\\forall}$', { noremap = true, silent = true } )
map('i', ';Le', '${\\exists}$', { noremap = true, silent = true } )

-- Beamer
map('i', ';bf', '<c-o>:lua ConstNewlines()<CR>\\begin{frame}<CR>\\frametitle{}<CR><CR><++><CR><CR>\\end{frame}<CR><++><Esc>5k0f{a', { noremap = true, silent = true } )
map('i', ';bp', '<Esc>A<Space>\\pause<Esc>', { noremap = true, silent = true } )
map('n', ';bp', 'A<Space>\\pause<Esc>', { noremap = true, silent = true } )
map('i', ';bc', '\\column{.\\textwidth}<CR><++><Esc>k0f.a', { noremap = true, silent = true } )
map('i', ';bC', '<c-o>:lua ConstNewlines()<CR>\\begin{columns}<CR><CR>\\column{.\\textwidth}<CR><++><CR><CR>\\end{columns}<Esc>3k0f.a', { noremap = true, silent = true } )
