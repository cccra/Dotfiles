-- FUNCTIONS

 --{{{ Inteligent line breaks for new environments
 vim.cmd([[
    function! ConstNewlines()
        let cur = line('.')
        let prev = prevnonblank('.')
        let ind = indent(prev)
        if cur - prev >= 2
            if ind > 0
                exe "norm" . ind . "a\<Space>"
            endif
        elseif cur - prev == 1
            exe "norm o"
            if ind > 0
                exe "norm" . ind . "a\<Space>"
            endif
        else
            exe "norm o\<CR>"
            if ind > 0
                exe "norm" . ind . "a\<Space>"
            endif
        endif
    endfunction
]])--}}}

 --{{{ Add list item with correct indentation and where I probably want it based on surrounding lines
 vim.cmd([[
    function! ListItem()
        let ind = indent(prevnonblank('.'))
        let cur = line('.')
        if getline(cur) =~# "\\item\<Space>.*$"
            exe "norm o\\item\<Space>"
        elseif getline(cur-1) !~# "\\item\<Space>.*$" || getline(cur) !~# "^\\s*$"
            call ConstNewlines()
            exe "norm a\\item\<Space>"
        elseif getline('.') =~ "^$"
            if ind>0
                exe "norm" . ind . "i\<Space>"
            endif
            exe "norm a\\item\<Space>"
        else
            exe "norm o\\item\<Space>"
        endif
    endfunction
]])--}}}

 --{{{ Automate adding Tikzmarks in LaTeX
 vim.cmd([[
    function! AutoTikz()
        let save_pos = getpos(".")
        let nxtblank = search('^$')
        call setpos('.', save_pos)
        call inputsave()
        let id = input('Identifier: ')
        let note = input('Annotation: ')
        let position = getchar('Below [b] or Beside [s]? ')
        if position == 'b'
            let horiz = input('HORIZONTAL Displacement: ')
            let vert = string(-0.7)
            let out = string(90)
            let in = string(270)
            let yshift = string(-0.8)
            let xshift = string(-1)
        else
            let horiz = string(14)
            let vert = input('VERTICAL Displacement: ')
            let out = string(180)
            let in = string(0)
            let yshift = string(1)
            let xshift = string(0)
        endif
        call inputrestore()
        exe "norm a \\tikzmark{".id."}"
        if getline(nxtblank+1) !~# '.*\\begin{tikzpicture}.*'
            exe append(nxtblank, '\begin{tikzpicture}[remember picture, overlay]')
            exe append(nxtblank+1, '\end{tikzpicture}')
            exe append(nxtblank+2, '')
        endif
        let endtikz = search('\\end{tikzpicture}', 'n')
        exe append(endtikz-1, '    \node ('.id.'ex) at ('.horiz.'cm,'.vert.'cm) {'.note.'};')
        exe append(endtikz, '    \draw ('.id.'ex) to[out='.out.',in='.in.'] ([yshift='.yshift.'ex,xshift='.xshift.'ex] {pic cs:'.id.'});')
        exe "norm `^"
    endfunction
]])--}}}

 --{{{ Returns the surrounding LaTeX environment
 vim.cmd([[
    function! SurrEnv()
        let BeginLine = getline(search('^\\begin{', 'bnW'))
        let Env = matchstr(BeginLine, '{\zs.*\ze}')
        return Env
    endfunction
]])--}}}


--general
vim.api.nvim_set_keymap('n', ';;', ';', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('n', '<Space><Space>', '/<++><CR>"_cf>', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', '<Space><Space>', '<Esc>/<++><CR>"_cf>', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('n', '<s-Space><s-Space>', '?<++><CR>"_cf>', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', '<s-Space><s-Space>', '<Esc>?<++><CR>"_cf>', { noremap = true, silent = true } )

-- styles
vim.api.nvim_set_keymap('i', ';se', '\\emph{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';si', '\\textit{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';sb', '\\textbf{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';su', '\\underline{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';ss', '\\textsc{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';sc', '\\texttt{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';s^', '\\textsuperscript{}<Space><++><Esc>F}i', { noremap = true, silent = true } )

-- sections
vim.api.nvim_set_keymap('i', ';1', '<c-o>:call<Space>ConstNewlines()<CR>\\section{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';2', '<c-o>:call<Space>ConstNewlines()<CR>\\subsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';3', '<c-o>:call<Space>ConstNewlines()<CR>\\subsubsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';4', '<c-o>:call<Space>ConstNewlines()<CR>\\subsubsubsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';5', '<c-o>:call<Space>ConstNewlines()<CR>\\subsubsubsubsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';6', '<c-o>:call<Space>ConstNewlines()<CR>\\subsubsubsubsubsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )

-- environments
vim.api.nvim_set_keymap('i', ';en', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{%DELRN%}<CR><++><CR>\\end{%DELRN%}<CR><++><Esc>4k:MultipleCursorsFind<Space>%DELRN%<CR>c', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';ep', '<Esc>vip>{jO<Backspace>\\begin{%DELRN%}<Esc>}ko<Backspace>\\end{%DELRN%}<Esc>{:MultipleCursorsFind<Space>%DELRN%<CR>c', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('n', ';ep', 'vip>{jO<Backspace>\\begin{%DELRN%}<Esc>}ko<Backspace>\\end{%DELRN%}<Esc>{:MultipleCursorsFind<Space>%DELRN%<CR>c', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';eo', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{enumerate}<CR>\\end{enumerate}<CR><++><Esc>kO<Tab>\\item<Space>', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';eu', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{itemize}<CR>\\end{itemize}<CR><++><Esc>kO<Tab>\\item<Space>', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';ef', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{figure}[h]<CR>\\centering<CR>\\includegraphics[width=\\textwidth]{<++>}<CR>\\caption{<++>}<CR>\\end{figure}<CR><++><Esc>4k0f=a', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';ew', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{wrapfigure}{}{3.5in}<CR>\\centering<CR>\\includegraphics[width=3in]{<++>}<CR>\\caption{<++>}<CR>\\end{wrapfigure}<CR><++><Esc>6k0/{}<CR>a', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';et', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{tabular}{}<CR>\\end{tabular}<CR><++><Esc>kO<Tab>', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';ec', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{multicols}{2}<CR><CR><CR>\\{columnsplit}<CR><CR><++><CR><CR>\\end{multicols}6ko', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';ei', '$$<++><Esc>F$i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';ee', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{equation}<CR>\\end{equation}<CR><++><ESC>kO<Tab>', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';ea', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{align}<CR>\\end{align}<CR><++><Esc>kO<Tab>', { noremap = true, silent = true } )

-- packages
vim.api.nvim_set_keymap('n', ';pb', "/\\\\usepac<CR>}I\\usepackage[backend=biber,style=mla]{biblatex}<CR>\\addbibresource{$BIB}<CR><Esc>/\\\\end{document}<CR>O\\printbibliography<Esc><c-o><c-o>", { noremap = true, silent = true } )
vim.api.nvim_set_keymap('n', ';pa', 'G?usepackage<CR>o\\usepackage{}<Esc>i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';pa', '<ESC>G?usepackage<CR>o\\usepackage{}<Esc>i', { noremap = true, silent = true } )

-- lists
vim.api.nvim_set_keymap('i', ';li', '<Esc>:call ListItem()<CR>A', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('n', ';li', ':call ListItem()<CR>A', { noremap = true, silent = true } )

-- marks
vim.api.nvim_set_keymap('n', ';L', 'A\\label{}<Esc>i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';L', '\\label{}<Esc>i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';r', '\\ref{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';ca', '\\autocite{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';tm', '<Esc>:call AutoTikz()<CR>a', { noremap = true, silent = true } )

-- Maths
vim.api.nvim_set_keymap('i', '//', '\\frac{}{<++>}<++><Esc>Fcla', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mm', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{pmatrix}<CR>\\end{pmatrix}<CR><++><Esc>kO<Tab>', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';me', '\\equiv', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mx', '\\times', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';ms', '\\subset', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';m>', '\\mapsto', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mt', '\\therefore', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mI', '\\implies', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mv', '\\vec{}<++><Esc>F}i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mh', '\\hat{}<++><Esc>F}i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mi', '\\imath', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mj', '\\jmath', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';md', '\\dot{}<++><Esc>F}i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mD', '\\ddot{}<++><Esc>F}i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mb', '\\pmb{}<++><Esc>F}i', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';m[', '\\left[<Space><Space>\\right]<Space><++><Esc>F[la', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';m(', '\\left(<Space><Space>\\right)<Space><++><Esc>F(la', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mts', '\\sin', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mtS', '\\arcsin', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mtc', '\\cos', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mtC', '\\arccos', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mtt', '\\tan', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mtT', '\\arctan', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mnN', '\\mathbb{N}', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mnZ', '\\mathbb{Z}', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mnQ', '\\mathbb{Q}', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mnR', '\\mathbb{R}', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mnC', '\\mathbb{C}', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';mnI', '\\mathbb{D}', { noremap = true, silent = true } )

-- Logic
vim.api.nvim_set_keymap('i', ';ln', '${\\neg}$', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';lo', '${\\vee}$', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';l&', '${\\wedge}$', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';li', '${\\rightarrow}$', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';lb', '${\\leftarrow}$', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';lf', '${\\leftrightarrow}$', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';la', '${\\forall}$', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';le', '${\\exists}$', { noremap = true, silent = true } )

-- Beamer
vim.api.nvim_set_keymap('i', ';bf', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{frame}<CR>\\frametitle{}<CR><CR><++><CR><CR>\\end{frame}<CR><++><Esc>5k0f{a', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';bp', '<Esc>A<Space>\\pause<Esc>', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('n', ';bp', 'A<Space>\\pause<Esc>', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';bc', '\\column{.\\textwidth}<CR><++><Esc>k0f.a', { noremap = true, silent = true } )
vim.api.nvim_set_keymap('i', ';bC', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{columns}<CR><CR>\\column{.\\textwidth}<CR><++><CR><CR>\\end{columns}<Esc>3k0f.a', { noremap = true, silent = true } )
