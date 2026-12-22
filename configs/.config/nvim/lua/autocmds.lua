require "nvchad.autocmds"

local autocmd = vim.api.nvim_create_autocmd

-- Auto resize panes when resizing nvim window
autocmd("VimResized", {
  pattern = "*",
  command = "tabdo wincmd =",
})

-- Vertical help
function HelpfulHelp()
	if vim.bo.buftype == 'help' then
		local columns = vim.o.columns
		local winwidth = vim.fn.winwidth(0)
		if ( winwidth >= 81 and columns >= 162 ) then
			vim.cmd("wincmd L | vert res 81")
			vim.wo.winfixwidth = true
		end
	end
end

autocmd("BufEnter", { pattern = "*", callback = HelpfulHelp })

-- Highlight on yank
autocmd({"TextYankPost", "TextPutPost"}, {
  callback = function()
    vim.hl.hl_op { higroup = "IncSearch", timeout = 200 }
  end,
})

-- Ensure files are read as what I want
autocmd({"BufRead", "BufNewFile"}, { pattern = {"/tmp/calcurse*", "*/.calcurse/notes/*"},  command = "set filetype=markdown" })
autocmd({"BufRead", "BufNewFile"}, { pattern = {"*.ms", "*.me", "*.mom", "*.man"},  command = "set filetype=groff | setlocal spell" })
autocmd({"BufRead", "BufNewFile"}, { pattern = "*.tex",  command = "set filetype=tex | setlocal spell" })
autocmd({"BufRead", "BufNewFile"}, { pattern = "*.norg",  command = "set filetype=norg | setlocal spell" })

-- Automatically deletes all trailing whitespace and blank lines at end of file on save
-- (cursor position and search history are preserved)
autocmd("BufWritePre", {
  callback = function()
    local view = vim.fn.winsaveview()
    vim.cmd [[keeppatterns %s/\s\+$//e]]
    vim.cmd [[keeppatterns %s/\n\+\%$//e]]
    vim.fn.winrestview(view)
  end,
})

-- Cleans out tex build files whenever I close out of a .tex file (requires external script)
autocmd("VimLeave", { pattern = "*.tex",  command = "!texclear %:S" })

-- Sync the open-questions register and rebuild the docx whenever a PRD is saved
autocmd("BufWritePost", { pattern = "*prd.md",  command = "!python ~/dox/Work/prd/.build/sync-oq-register.py && ~/dox/Work/prd/.build/build-docx.sh" })

-- Run xrdb whenever Xdefaults or Xresources are updated
autocmd({"BufRead", "BufNewFile"}, { pattern = {"Xresources", "Xdefaults", "xresources", "xdefaults"}, command = "set filetype=xdefaults" })
autocmd("BufWritePost", { pattern = {"Xresources", "Xdefaults", "xresources", "xdefaults"}, command = "!xrdb %:S" })

-- Run make after editing dwmblocks config.h
autocmd("BufWritePost", { pattern = "*dwmblocks/config.h", command = "!cd ~/.local/src/dwmblocks/;sudo make install && { killall -q dwmblocks;setsid -f dwmblocks }" })

-- Update shortcuts when shortcut files are updated (requires external script)
autocmd("BufWritePost", { pattern = {"bm-files", "bm-dirs"}, command = "!shortcuts" })

-- Restart dunst when dunstrc updated
autocmd("BufWritePost", { pattern = "dunstrc", command = "!killall -q dunst;setsid dunst &" })

-- Disables automatic commenting on newline
autocmd("FileType", { pattern = "*",  command = "setlocal formatoptions-=c formatoptions-=r formatoptions-=o" })

-- Close help and netrw buffer with q
autocmd("FileType", { pattern = "help", command = "nnoremap <buffer> q ZQ" })
autocmd("FileType", { pattern = "netrw", command = "nnoremap <buffer> q ZQ" })
