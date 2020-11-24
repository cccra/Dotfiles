" Templates
    nnoremap ;te :-1read<Space>$HOME/.local/share/templates/article.tex<CR>:set<Space>filetype=tex<CR>/^\\title<CR>f{a
    nnoremap ;be :-1read<Space>$HOME/.local/share/templates/beamer.tex<CR>:set<Space>filetype=tex<CR>/^\\title<CR>f{a
    nnoremap ;ms :-1read<Space>$HOME/.local/share/templates/article.ms<CR>:set<Space>filetype=groff<CR>2ji
    nnoremap ;ht :-1read<Space>$HOME/.local/share/templates/file.html<CR>:set<Space>filetype=html<CR>3jf>a

" LaTeX
	autocmd Filetype tex nnoremap <Space><Space> /<++><Enter>"_c4l
	autocmd Filetype tex inoremap <Space><Space> <Esc>/<++><Enter>"_c4l
	autocmd Filetype tex nnoremap ;z /\\usepac<Enter>}I\usepackage[backend=biber,style=mla]{biblatex}<Enter>\addbibresource{$BIB}<Enter><Esc>/\\end{document}<Enter>O\printbibliography<Esc><c-o><c-o>
	autocmd Filetype tex nnoremap ;up /usepackage<Enter>O\usepackage{}<Esc>i
	autocmd Filetype tex inoremap ;up \usepackage{}<Esc>i
	autocmd Filetype tex inoremap ;ab \begin{abstract}<Enter><Enter>\end{abstract}<Enter><Enter><++><Esc>3ki
	autocmd Filetype tex nnoremap ;la A\label{}<Esc>i
	autocmd Filetype tex inoremap ;la \label{}<Esc>i
	autocmd Filetype tex inoremap ;r \ref{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;ca \autocite{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;it \textit{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;e \emph{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;bf \textbf{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;un \underline{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;be \begin{%DELRN%}<Enter><++><Enter>\end{%DELRN%}<Enter><Enter><++><Esc>4kfR:MultipleCursorsFind<Space>%DELRN%<Enter>c
	autocmd Filetype tex inoremap ;ap <Esc>{o\begin{%DELRN%}<esc>}O\end{%DELRN%}<Esc>{:MultipleCursorsFind<Space>%DELRN%<Enter>c
	autocmd Filetype tex nnoremap ;ap {o\begin{%DELRN%}<esc>}O\end{%DELRN%}<Esc>{:MultipleCursorsFind<Space>%DELRN%<Enter>c
	autocmd Filetype tex inoremap ;su \textsuperscript{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;fi \begin{figure}[h]<Enter>\centering<Enter>\includegraphics[width=\textwidth]{<++>}<Enter>\caption{<++>}<Enter>\end{figure}<Enter><Enter><++><Esc>4k0f=a
	autocmd Filetype tex inoremap ;wfi \begin{wrapfigure}{}{3.5in}<Enter>\centering<Enter>\includegraphics[width=3in]{<++>}<Enter>\caption{<++>}<Enter>\end{wrapfigure}<Enter><Enter><++><Esc>6k0/{}<Enter>a
	autocmd Filetype tex inoremap ;lo \begin{enumerate}<Enter><Enter>\end{enumerate}<Enter><Enter><++><Esc>3kA<Tab>\item<Space>
	autocmd Filetype tex inoremap ;lu \begin{itemize}<Enter><Enter>\end{itemize}<Enter><Enter><++><Esc>3kA<Tab>\item<Space>
	autocmd Filetype tex inoremap ;sc \textsc{}<Space><++><Esc>F}i
	autocmd Filetype tex inoremap ;tt \texttt{}<Space><++>Esc>F}i
	autocmd Filetype tex inoremap ;1 \section{}<Enter><Enter><++><Esc>2k$i
	autocmd Filetype tex inoremap ;2 \subsection{}<Enter><Enter><++><Esc>2k$i
	autocmd Filetype tex inoremap ;3 \subsubsection{}<Enter><Enter><++><Esc>2k$i
	autocmd Filetype tex inoremap ;4 \subsubsubsection{}<Enter><Enter><++><Esc>2k$i
	autocmd Filetype tex inoremap ;5 \subsubsubsubsection{}<Enter><Enter><++><Esc>2k$i
	autocmd Filetype tex inoremap ;6 \subsubsubsubsubsection{}<Enter><Enter><++><Esc>2k$i
	autocmd Filetype tex inoremap ;tbl \begin{tabular}{}<Enter><Enter>\end{tabular}<Enter><Enter><++><Esc>4k$i
    autocmd Filetype tex inoremap ;li <Esc>:call ListItem()<CR>a<Space>
    autocmd Filetype tex nnoremap ;li :call ListItem()<CR>a<Space>

    function! ListItem()
        if getline('.') =~# "\\item.*"
            norm! o\item
        elseif getline('.') =~# "\s*"
            norm! ddko\item
        endif
    endfunction

	" Logic
	autocmd Filetype tex inoremap ;n ${\neg}$
	autocmd Filetype tex inoremap ;or ${\vee}$
	autocmd Filetype tex inoremap ;and ${\wedge}$
	autocmd Filetype tex inoremap ;ra ${\rightarrow}$
	autocmd Filetype tex inoremap ;la ${\leftarrow}$
	autocmd Filetype tex inoremap ;lra ${\leftrightarrow}$
	autocmd Filetype tex inoremap ;fa ${\forall}$
	autocmd Filetype tex inoremap ;te ${\exists}$

    " Maths
	autocmd Filetype tex inoremap ;= $$<++><Esc>F$i
	autocmd Filetype tex inoremap ;- \begin{equation}<Enter><Enter>\end{equation}<Enter><Enter><++><Esc>3ki<Tab>
	autocmd Filetype tex inoremap ;+ \[<Enter><Enter>\]<Enter><Enter><++><Esc>3ki<Tab>
	autocmd Filetype tex inoremap ;mat \begin{pmatrix}<Enter><Enter>\end{pmatrix}<Enter><Enter><++><Esc>3ki<Tab>
	autocmd Filetype tex inoremap ;al \begin{align}<Enter><Enter>\end{align}<Enter><Enter><++><Esc>3ki<Tab>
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
	autocmd Filetype tex inoremap ;v \overrightarrow{}<++><Esc>F}i
	autocmd Filetype tex inoremap ;uv \hat{\textnormal{}}<++><Esc>F}i
	autocmd Filetype tex inoremap ;bs \pmb{}<++><Esc>F}i

    " Beamer
	autocmd Filetype tex inoremap ;fr \begin{frame}<Enter>\frametitle{}<Enter><Enter><++><Enter><Enter>\end{frame}<Enter><Enter><++><Esc>6k0f{a
	autocmd Filetype tex inoremap ;p <Esc>A<Space>\pause<Esc>
	autocmd Filetype tex nnoremap ;p A<Space>\pause<Esc>
	autocmd Filetype tex inoremap ;cms \begin{columns}<Enter><Enter>\column{.\textwidth}<Enter><++><Enter><Enter>\end{columns}<Esc>3k0f.a
	autocmd Filetype tex inoremap ;cm \column{.\textwidth}<Enter><++><Esc>k0f.a


" HTML
	autocmd Filetype html nnoremap <Space><Space> /<++><Enter>"_c4l
	autocmd Filetype html inoremap <Space><Space> <Esc>/<++><Enter>"_c4l
	autocmd Filetype html inoremap ;d <div><Enter>	<++><Enter></div><Enter><++><Esc>2k$i
	autocmd Filetype html inoremap ;e <em></em><++><Esc>F/hi
	autocmd Filetype html inoremap ;b <strong></strong><++><Esc>F/hi
	autocmd Filetype html inoremap ;t <title></title><++><Esc>F/hi
	autocmd Filetype html inoremap ;p <p><Enter>	<Enter><Backspace></p><Enter><++><Esc>2kA
	autocmd Filetype html inoremap ;o <ol><Enter>	<Enter><Backspace></ol><Enter><++><Esc>2kA
	autocmd Filetype html inoremap ;u <ul><Enter>	<Enter><Backspace></ul><Enter><++><Esc>2kA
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
	autocmd Filetype html nnoremap <Space><Space> /<++><Enter>"_c4l
	autocmd Filetype html inoremap <Space><Space> <Esc>/<++><Enter>"_c4l
	autocmd Filetype markdown inoremap ;i ![](<++>)<Space><++><Esc>F]i

" Groff
	autocmd Filetype groff nnoremap <Space><Space> /<++><Enter>"_c4l
	autocmd Filetype groff inoremap <Space><Space> <Esc>/<++><Enter>"_c4l

" Python
	autocmd Filetype python nnoremap <Space><Space> /<++><Enter>"_c4l
	autocmd Filetype python inoremap <Space><Space> <Esc>/<++><Enter>"_c4l
	autocmd Filetype python inoremap ;c """<Space><Space>"""<Esc>4hi
	autocmd Filetype python inoremap ;b """<Enter>"""<Esc>O
