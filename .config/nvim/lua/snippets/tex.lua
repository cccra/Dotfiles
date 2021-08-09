local bind = vim.api.nvim_set_keymap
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
bind('n', ';;', ';', { noremap = true, silent = true } )
bind('n', '<Space><Space>', '/<++><CR>"_cf>', { noremap = true, silent = true } )
bind('i', '<Space><Space>', '<Esc>/<++><CR>"_cf>', { noremap = true, silent = true } )
bind('n', '<s-Space><s-Space>', '?<++><CR>"_cf>', { noremap = true, silent = true } )
bind('i', '<s-Space><s-Space>', '<Esc>?<++><CR>"_cf>', { noremap = true, silent = true } )

-- styles
bind('i', ';se', '\\emph{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
bind('i', ';si', '\\textit{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
bind('i', ';sb', '\\textbf{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
bind('i', ';su', '\\underline{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
bind('i', ';ss', '\\textsc{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
bind('i', ';sc', '\\texttt{}<Space><++><Esc>F}i', { noremap = true, silent = true } )
bind('i', ';s^', '\\textsuperscript{}<Space><++><Esc>F}i', { noremap = true, silent = true } )

-- sections
bind('i', ';1', '<c-o>:call<Space>ConstNewlines()<CR>\\section{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
bind('i', ';2', '<c-o>:call<Space>ConstNewlines()<CR>\\subsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
bind('i', ';3', '<c-o>:call<Space>ConstNewlines()<CR>\\subsubsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
bind('i', ';4', '<c-o>:call<Space>ConstNewlines()<CR>\\subsubsubsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
bind('i', ';5', '<c-o>:call<Space>ConstNewlines()<CR>\\subsubsubsubsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )
bind('i', ';6', '<c-o>:call<Space>ConstNewlines()<CR>\\subsubsubsubsubsection{}<CR><++><ESC>k$i', { noremap = true, silent = true } )

-- environments
bind('i', ';en', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{%DELRN%}<CR><++><CR>\\end{%DELRN%}<CR><++><Esc>4k:MultipleCursorsFind<Space>%DELRN%<CR>c', { noremap = true, silent = true } )
bind('i', ';ep', '<Esc>vip>{jO<Backspace>\\begin{%DELRN%}<Esc>}ko<Backspace>\\end{%DELRN%}<Esc>{:MultipleCursorsFind<Space>%DELRN%<CR>c', { noremap = true, silent = true } )
bind('n', ';ep', 'vip>{jO<Backspace>\\begin{%DELRN%}<Esc>}ko<Backspace>\\end{%DELRN%}<Esc>{:MultipleCursorsFind<Space>%DELRN%<CR>c', { noremap = true, silent = true } )
bind('i', ';eo', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{enumerate}<CR>\\end{enumerate}<CR><++><Esc>kO<Tab>\\item<Space>', { noremap = true, silent = true } )
bind('i', ';eu', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{itemize}<CR>\\end{itemize}<CR><++><Esc>kO<Tab>\\item<Space>', { noremap = true, silent = true } )
bind('i', ';ef', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{figure}[h]<CR>\\centering<CR>\\includegraphics[width=\\textwidth]{<++>}<CR>\\caption{<++>}<CR>\\end{figure}<CR><++><Esc>4k0f=a', { noremap = true, silent = true } )
bind('i', ';ew', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{wrapfigure}{}{3.5in}<CR>\\centering<CR>\\includegraphics[width=3in]{<++>}<CR>\\caption{<++>}<CR>\\end{wrapfigure}<CR><++><Esc>6k0/{}<CR>a', { noremap = true, silent = true } )
bind('i', ';et', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{tabular}{}<CR><++><CR>\\end{tabular}<CR><++><Esc>3k$i', { noremap = true, silent = true } )
bind('i', ';ec', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{multicols}{2}<CR><CR><CR>\\{columnsplit}<CR><CR><++><CR><CR>\\end{multicols}6ko', { noremap = true, silent = true } )
bind('i', ';ei', '$$<++><Esc>F$i', { noremap = true, silent = true } )
bind('i', ';ee', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{equation}<CR>\\end{equation}<CR><++><ESC>kO<Tab>', { noremap = true, silent = true } )
bind('i', ';ea', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{align}<CR>\\end{align}<CR><++><Esc>kO<Tab>', { noremap = true, silent = true } )

-- packages
bind('n', ';pb', "/\\\\usepac<CR>}I\\usepackage[backend=biber,style=mla]{biblatex}<CR>\\addbibresource{$BIB}<CR><Esc>/\\\\end{document}<CR>O\\printbibliography<Esc><c-o><c-o>", { noremap = true, silent = true } )
bind('n', ';pa', 'G?usepackage<CR>o\\usepackage{}<Esc>i', { noremap = true, silent = true } )
bind('i', ';pa', '<ESC>G?usepackage<CR>o\\usepackage{}<Esc>i', { noremap = true, silent = true } )

-- lists
bind('i', ';i', '<Esc>:call ListItem()<CR>A', { noremap = true, silent = true } )
bind('n', ';i', ':call ListItem()<CR>A', { noremap = true, silent = true } )

-- labels
bind('n', ';la', 'A\\label{}<Esc>i', { noremap = true, silent = true } )
bind('i', ';la', '\\label{}<Esc>i', { noremap = true, silent = true } )
bind('i', ';lr', '\\ref{}<Space><++><Esc>F}i', { noremap = true, silent = true } )

-- annotate
bind('i', ';a', '<Esc>:call AutoTikz()<CR>a', { noremap = true, silent = true } )

-- citation
bind('i', ';c', '\\autocite{}<Space><++><Esc>F}i', { noremap = true, silent = true } )

-- Maths
bind('i', '//', '\\frac{}{<++>}<++><Esc>Fcla', { noremap = true, silent = true } )
bind('i', ';mm', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{pmatrix}<CR>\\end{pmatrix}<CR><++><Esc>kO<Tab>', { noremap = true, silent = true } )
bind('i', ';me', '\\equiv', { noremap = true, silent = true } )
bind('i', ';mx', '\\times', { noremap = true, silent = true } )
bind('i', ';ms', '\\subset', { noremap = true, silent = true } )
bind('i', ';m>', '\\mapsto', { noremap = true, silent = true } )
bind('i', ';mt', '\\therefore', { noremap = true, silent = true } )
bind('i', ';mI', '\\implies', { noremap = true, silent = true } )
bind('i', ';mv', '\\vec{}<++><Esc>F}i', { noremap = true, silent = true } )
bind('i', ';mh', '\\hat{}<++><Esc>F}i', { noremap = true, silent = true } )
bind('i', ';mi', '\\imath', { noremap = true, silent = true } )
bind('i', ';mj', '\\jmath', { noremap = true, silent = true } )
bind('i', ';md', '\\dot{}<++><Esc>F}i', { noremap = true, silent = true } )
bind('i', ';mD', '\\ddot{}<++><Esc>F}i', { noremap = true, silent = true } )
bind('i', ';mb', '\\pmb{}<++><Esc>F}i', { noremap = true, silent = true } )
bind('i', ';m[', '\\left[<Space><Space>\\right]<Space><++><Esc>F[la', { noremap = true, silent = true } )
bind('i', ';m(', '\\left(<Space><Space>\\right)<Space><++><Esc>F(la', { noremap = true, silent = true } )
bind('i', ';mts', '\\sin', { noremap = true, silent = true } )
bind('i', ';mtS', '\\arcsin', { noremap = true, silent = true } )
bind('i', ';mtc', '\\cos', { noremap = true, silent = true } )
bind('i', ';mtC', '\\arccos', { noremap = true, silent = true } )
bind('i', ';mtt', '\\tan', { noremap = true, silent = true } )
bind('i', ';mtT', '\\arctan', { noremap = true, silent = true } )
bind('i', ';mnN', '\\mathbb{N}', { noremap = true, silent = true } )
bind('i', ';mnZ', '\\mathbb{Z}', { noremap = true, silent = true } )
bind('i', ';mnQ', '\\mathbb{Q}', { noremap = true, silent = true } )
bind('i', ';mnR', '\\mathbb{R}', { noremap = true, silent = true } )
bind('i', ';mnC', '\\mathbb{C}', { noremap = true, silent = true } )
bind('i', ';mnI', '\\mathbb{D}', { noremap = true, silent = true } )

-- Logic
bind('i', ';Ln', '${\\neg}$', { noremap = true, silent = true } )
bind('i', ';Lo', '${\\vee}$', { noremap = true, silent = true } )
bind('i', ';L&', '${\\wedge}$', { noremap = true, silent = true } )
bind('i', ';Li', '${\\rightarrow}$', { noremap = true, silent = true } )
bind('i', ';Lb', '${\\leftarrow}$', { noremap = true, silent = true } )
bind('i', ';Lf', '${\\leftrightarrow}$', { noremap = true, silent = true } )
bind('i', ';La', '${\\forall}$', { noremap = true, silent = true } )
bind('i', ';Le', '${\\exists}$', { noremap = true, silent = true } )

-- Beamer
bind('i', ';bf', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{frame}<CR>\\frametitle{}<CR><CR><++><CR><CR>\\end{frame}<CR><++><Esc>5k0f{a', { noremap = true, silent = true } )
bind('i', ';bp', '<Esc>A<Space>\\pause<Esc>', { noremap = true, silent = true } )
bind('n', ';bp', 'A<Space>\\pause<Esc>', { noremap = true, silent = true } )
bind('i', ';bc', '\\column{.\\textwidth}<CR><++><Esc>k0f.a', { noremap = true, silent = true } )
bind('i', ';bC', '<c-o>:call<Space>ConstNewlines()<CR>\\begin{columns}<CR><CR>\\column{.\\textwidth}<CR><++><CR><CR>\\end{columns}<Esc>3k0f.a', { noremap = true, silent = true } )
