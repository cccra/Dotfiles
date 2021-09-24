-- Vertical help
	function HelpfulHelp()
		local width = vim.fn.winwidth(0)
		if width >= 160 then
		vim.cmd("wincmd L | vert res 80")
		end
	end
	vim.cmd("autocmd FileType help lua HelpfulHelp()")

-- Ensure files are read as what I want
	vim.cmd("autocmd BufRead,BufNewFile /tmp/calcurse*,~/.calcurse/notes/* set filetype=markdown")
	vim.cmd("autocmd BufRead,BufNewFile *.ms,*.me,*.mom,*.man set filetype=groff")
	vim.cmd("autocmd BufRead,BufNewFile *.tex set filetype=tex")
	vim.cmd("autocmd BufRead,BufNewFile *.norg set filetype=norg")

-- Load snippets
	vim.cmd("autocmd FileType tex PackerLoad which-key.nvim ")
	vim.cmd("autocmd FileType tex lua require('snippets.tex') require('which-key-conf.texkeys')")
	vim.cmd("autocmd FileType html PackerLoad which-key.nvim ")
	vim.cmd("autocmd FileType html lua require('snippets.html') require('which-key-conf.htmlkeys')")
	vim.cmd("autocmd FileType groff PackerLoad which-key.nvim ")
	vim.cmd("autocmd FileType groff lua require('snippets.ms') require('which-key-conf.groffkeys')")
	vim.cmd("autocmd FileType norg lua require('snippets.norg')")
	vim.cmd("autocmd FileType norg nnoremap <enter> :lua NorgFollowLink()<cr>")
	vim.cmd("autocmd BufRead *.tex syntax enable")
	vim.cmd("autocmd InsertEnter *.tex syntax off")
	vim.cmd("autocmd InsertLeave *.tex syntax enable")

-- Auto-load my templates for relevant new files
	vim.cmd("autocmd BufNewFile *.tex silent -1read $HOME/.local/share/templates/article.tex | %foldo | exec search('^\\\\title') | norm $")
	vim.cmd("autocmd BufNewFile *.html silent -1read $HOME/.local/share/templates/file.html | exec search('title') | norm f<")
	vim.cmd("autocmd BufNewFile *.ms,*.me,*.mom,*.man silent -1read $HOME/.local/share/templates/article.ms | norm 2j")

-- Automatically deletes all trailing whitespace and blank lines at end of file on save
	vim.cmd("autocmd BufWritePre * %s/\\s\\+$//e")
	vim.cmd("autocmd BufWritePre * %s/\\n\\+\\%$//e")
	-- vim.cmd("autocmd BufWritePre *.[ch] %s/\\%$/\\r/e")

-- Cleans out tex build files whenever I close out of a .tex file (requires external script)
	vim.cmd("autocmd VimLeave *.tex !texclear %")

-- Run xrdb whenever Xdefaults or Xresources are updated
	vim.cmd("autocmd BufRead,BufNewFile Xresources,Xdefaults,xresources,xdefaults set filetype=xdefaults")
	vim.cmd("autocmd BufWritePost Xresources,Xdefaults,xresources,xdefaults !xrdb %")

-- Run make after editing dwmblocks config.h
	vim.cmd("autocmd BufWritePost ~/.local/src/dwmblocks/config.h !cd ~/.local/src/dwmblocks/;sudo make install && { killall -q dwmblocks;setsid -f dwmblocks }")

-- Update shortcuts when shortcut files are updated (requires external script)
	vim.cmd("autocmd BufWritePost bm-files,bm-dirs !shortcuts")

-- Restart dunst when dunstrc updated
	vim.cmd("autocmd BufWritePost dunstrc !killall -q dunst;setsid dunst &")

-- Recompile packer on save
	vim.cmd("autocmd BufWritePost ~/.config/nvim/lua/plugins.lua so | PackerCompile | lua print('Recompiled')")

-- Disables automatic commenting on newline
	vim.cmd("autocmd FileType * setlocal formatoptions-=c formatoptions-=r formatoptions-=o")
