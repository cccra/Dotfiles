" FUNCTIONS

    function! ConstNewlines() "{{{ Inteligent line breaks for new environments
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
    endfunction "}}}

    function! ListItem() "{{{ Add list item with correct indentation and where I probably want it based on surrounding lines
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
    endfunction "}}}

    function! AutoTikz() "{{{ Automate adding Tikzmarks in LaTeX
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
    endfunction "}}}

    function! SurrEnv() "{{{ Returns the surrounding LaTeX environment
        let BeginLine = getline(search('^\\begin{', 'bnW'))
        let Env = matchstr(BeginLine, '{\zs.*\ze}')
        return Env
    endfunction " }}}


" LaTeX
	autocmd Filetype tex inoremap <silent> ; <Esc>:WhichKey ';'<CR>
	autocmd Filetype tex nnoremap <silent> ; :WhichKey ';'<CR>
	autocmd Filetype tex nnoremap ;; ;
	autocmd Filetype tex nnoremap <Space><Space> /<++><CR>"_cf>
	autocmd Filetype tex inoremap <Space><Space> <Esc>/<++><CR>"_cf>
	autocmd Filetype tex nnoremap <s-Space><s-Space> ?<++><CR>"_cf>
	autocmd Filetype tex inoremap <s-Space><s-Space> <Esc>?<++><CR>"_cf>
	autocmd Filetype tex nnoremap ;z /\\usepac<CR>}I\usepackage[backend=biber,style=mla]{biblatex}<CR>\addbibresource{$BIB}<CR><Esc>/\\end{document}<CR>O\printbibliography<Esc><c-o><c-o>
	autocmd Filetype tex nnoremap ;up G?usepackage<CR>o\usepackage{}<Esc>i
	autocmd Filetype tex inoremap ;up <ESC>G?usepackage<CR>o\usepackage{}<Esc>i
	autocmd Filetype tex inoremap ;ab <c-o>:call<Space>ConstNewlines()<CR>\begin{abstract}<CR>\end{abstract}<CR><++><Esc>kO
	autocmd Filetype tex nnoremap ;la A\label{}<Esc>i
	autocmd Filetype tex inoremap ;la \label{}<Esc>i
	autocmd Filetype tex inoremap ;r \ref{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;ca \autocite{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;it \textit{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;em \emph{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;bf \textbf{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;un \underline{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;be <c-o>:call<Space>ConstNewlines()<CR>\begin{%DELRN%}<CR><++><CR>\end{%DELRN%}<CR><++><Esc>4k:MultipleCursorsFind<Space>%DELRN%<CR>c
	autocmd Filetype tex inoremap ;ap <Esc>vip>{jO<Backspace>\begin{%DELRN%}<Esc>}ko<Backspace>\end{%DELRN%}<Esc>{:MultipleCursorsFind<Space>%DELRN%<CR>c
	autocmd Filetype tex nnoremap ;ap vip>{jO<Backspace>\begin{%DELRN%}<Esc>}ko<Backspace>\end{%DELRN%}<Esc>{:MultipleCursorsFind<Space>%DELRN%<CR>c
	autocmd Filetype tex inoremap ;su \textsuperscript{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;fi <c-o>:call<Space>ConstNewlines()<CR>\begin{figure}[h]<CR>\centering<CR>\includegraphics[width=\textwidth]{<++>}<CR>\caption{<++>}<CR>\end{figure}<CR><++><Esc>4k0f=a
	autocmd Filetype tex inoremap ;wf <c-o>:call<Space>ConstNewlines()<CR>\begin{wrapfigure}{}{3.5in}<CR>\centering<CR>\includegraphics[width=3in]{<++>}<CR>\caption{<++>}<CR>\end{wrapfigure}<CR><++><Esc>6k0/{}<CR>a
	autocmd Filetype tex inoremap ;lo <c-o>:call<Space>ConstNewlines()<CR>\begin{enumerate}<CR>\end{enumerate}<CR><++><Esc>kO<Tab>\item<Space>
	autocmd Filetype tex inoremap ;lu <c-o>:call<Space>ConstNewlines()<CR>\begin{itemize}<CR>\end{itemize}<CR><++><Esc>kO<Tab>\item<Space>
    autocmd Filetype tex inoremap ;li <Esc>:call ListItem()<CR>A
    autocmd Filetype tex nnoremap ;li :call ListItem()<CR>A
	autocmd Filetype tex inoremap ;sc \textsc{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;tt \texttt{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;1 <c-o>:call<Space>ConstNewlines()<CR>\section{}<CR><++><ESC>k$i
	autocmd Filetype tex inoremap ;2 <c-o>:call<Space>ConstNewlines()<CR>\subsection{}<CR><++><ESC>k$i
	autocmd Filetype tex inoremap ;3 <c-o>:call<Space>ConstNewlines()<CR>\subsubsection{}<CR><++><ESC>k$i
	autocmd Filetype tex inoremap ;4 <c-o>:call<Space>ConstNewlines()<CR>\subsubsubsection{}<CR><++><ESC>k$i
	autocmd Filetype tex inoremap ;5 <c-o>:call<Space>ConstNewlines()<CR>\subsubsubsubsection{}<CR><++><ESC>k$i
	autocmd Filetype tex inoremap ;6 <c-o>:call<Space>ConstNewlines()<CR>\subsubsubsubsubsection{}<CR><++><ESC>k$i
	autocmd Filetype tex inoremap ;tbl <c-o>:call<Space>ConstNewlines()<CR>\begin{tabular}{}<CR>\end{tabular}<CR><++><Esc>kO<Tab>
	autocmd Filetype tex inoremap ;tm <Esc>:call AutoTikz()<CR>a
	autocmd Filetype tex inoremap ;mc <c-o>:call<Space>ConstNewlines()<CR>\begin{multicols}{2}<CR><CR><CR>\{columnsplit}<CR><CR><++><CR><CR>\end{multicols}6ko

    " Maths
	autocmd Filetype tex inoremap ;= $$<++><Esc>F$i
	autocmd Filetype tex inoremap ;- <c-o>:call<Space>ConstNewlines()<CR>\begin{equation}<CR>\end{equation}<CR><++><ESC>kO<Tab>
	autocmd Filetype tex inoremap ;eq \equiv
	autocmd Filetype tex inoremap ;+ \[<CR><CR>\]<CR><++><Esc>3ki<Tab>
	autocmd Filetype tex inoremap ;mat <c-o>:call<Space>ConstNewlines()<CR>\begin{pmatrix}<CR>\end{pmatrix}<CR><++><Esc>kO<Tab>
	autocmd Filetype tex inoremap ;al <c-o>:call<Space>ConstNewlines()<CR>\begin{align}<CR>\end{align}<CR><++><Esc>kO<Tab>
	autocmd Filetype tex inoremap ;x \times
	autocmd Filetype tex inoremap // \frac{}{<++>}<++><Esc>Fcla
	autocmd Filetype tex inoremap ;si \sin
	autocmd Filetype tex inoremap ;asi \arcsin
	autocmd Filetype tex inoremap ;co \cos
	autocmd Filetype tex inoremap ;aco \arccos
	autocmd Filetype tex inoremap ;ta \tan
	autocmd Filetype tex inoremap ;ata \arctan
	autocmd Filetype tex inoremap ;C \subset
	autocmd Filetype tex inoremap \> \mapsto
	autocmd Filetype tex inoremap \R \mathbb{R}
	autocmd Filetype tex inoremap \N \mathbb{N}
	autocmd Filetype tex inoremap \Z \mathbb{Z}
	autocmd Filetype tex inoremap \D \mathbb{D}
	autocmd Filetype tex inoremap \Q \mathbb{Q}
	autocmd Filetype tex inoremap \C \mathbb{C}
	autocmd Filetype tex inoremap ;tf \therefore
	autocmd Filetype tex inoremap ;im \implies
	autocmd Filetype tex inoremap ;v \vec{}<++><Esc>F}i
	autocmd Filetype tex inoremap ;ha \hat{}<++><Esc>F}i
	autocmd Filetype tex inoremap ;hi \imath
	autocmd Filetype tex inoremap ;hj \jmath
	autocmd Filetype tex inoremap ;do \dot{}<++><Esc>F}i
	autocmd Filetype tex inoremap ;ddo \ddot{}<++><Esc>F}i
	autocmd Filetype tex inoremap ;bs \pmb{}<++><Esc>F}i
	autocmd Filetype tex inoremap ;[ \left[<Space><Space>\right]<Space><++><Esc>F[la
	autocmd Filetype tex inoremap ;( \left(<Space><Space>\right)<Space><++><Esc>F(la

    " Beamer
	autocmd Filetype tex inoremap ;fr <c-o>:call<Space>ConstNewlines()<CR>\begin{frame}<CR>\frametitle{}<CR><CR><++><CR><CR>\end{frame}<CR><++><Esc>5k0f{a
	autocmd Filetype tex inoremap ;p <Esc>A<Space>\pause<Esc>
	autocmd Filetype tex nnoremap ;p A<Space>\pause<Esc>
	autocmd Filetype tex inoremap ;cms <c-o>:call<Space>ConstNewlines()<CR>\begin{columns}<CR><CR>\column{.\textwidth}<CR><++><CR><CR>\end{columns}<Esc>3k0f.a
	autocmd Filetype tex inoremap ;cm \column{.\textwidth}<CR><++><Esc>k0f.a

	" Logic
	autocmd Filetype tex inoremap ;n ${\neg}$
	autocmd Filetype tex inoremap ;or ${\vee}$
	autocmd Filetype tex inoremap ;and ${\wedge}$
	autocmd Filetype tex inoremap ;ra ${\rightarrow}$
	autocmd Filetype tex inoremap ;la ${\leftarrow}$
	autocmd Filetype tex inoremap ;lra ${\leftrightarrow}$
	autocmd Filetype tex inoremap ;fa ${\forall}$
	autocmd Filetype tex inoremap ;te ${\exists}$

" HTML

	autocmd Filetype html nnoremap <Space><Space> /<++><CR>"_cf>
	autocmd Filetype html inoremap <Space><Space> <Esc>/<++><CR>"_cf>
	autocmd Filetype html inoremap ;d <div><CR></div><CR><++><Esc>kO<Tab>
	autocmd Filetype html inoremap ;e <em></em><++><Esc>F/hi
	autocmd Filetype html inoremap ;b <strong></strong><++><Esc>F/hi
	autocmd Filetype html inoremap ;t <title></title><++><Esc>F/hi
	autocmd Filetype html inoremap ;p <p><CR></p><CR><++><Esc>kO<Tab>
	autocmd Filetype html inoremap ;o <ol><CR></ol><CR><++><Esc>kO<Tab>
	autocmd Filetype html inoremap ;u <ul><CR></ul><CR><++><Esc>kO<Tab>
	autocmd Filetype html inoremap ;l <li></li><++><Esc>F/hi
	autocmd Filetype html inoremap ;a <a href=""><++></a><++><Esc>F"i
	autocmd Filetype html inoremap ;i <img src="" alt="<++>"><Esc>BF"i
	autocmd Filetype html inoremap ;1 <h1></h1><++><Esc>F/hi
	autocmd Filetype html inoremap ;2 <h2></h2><++><Esc>F/hi
	autocmd Filetype html inoremap ;3 <h3></h3><++><Esc>F/hi
	autocmd Filetype html inoremap ;4 <h4></h4><++><Esc>F/hi
	autocmd Filetype html inoremap ;5 <h5></h5><++><Esc>F/hi
	autocmd Filetype html inoremap ;6 <h6></h6><++><Esc>F/hi

" Markdown
	" autocmd Filetype html nnoremap <Space><Space> /<++><CR>"_cf>
	" autocmd Filetype html inoremap <Space><Space> <Esc>/<++><CR>"_cf>
	" autocmd Filetype markdown inoremap ;i ![](<++>)<Space><++><Esc>F]i

" Groff
	autocmd Filetype groff nnoremap <Space><Space> /<++><CR>"_cf>
	autocmd Filetype groff inoremap <Space><Space> <Esc>/<++><CR>"_cf>

" Python
	autocmd Filetype python nnoremap <Space><Space> /<++><CR>"_cf>
	autocmd Filetype python inoremap <Space><Space> <Esc>/<++><CR>"_cf>
	autocmd Filetype python inoremap ;c """<Space><Space>"""<Esc>4hi
	autocmd Filetype python inoremap ;b """<CR>"""<Esc>O
