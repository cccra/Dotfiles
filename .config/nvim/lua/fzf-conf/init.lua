vim.api.nvim_command("command! -bang -nargs=? -complete=dir Files call fzf#vim#files(<q-args>, fzf#vim#with_preview(), <bang>0)")
vim.api.nvim_command("command! -bang -nargs=? -complete=dir GFiles call fzf#vim#gitfiles(<q-args>, fzf#vim#with_preview(), <bang>0)")
vim.api.nvim_command("command! -bang -nargs=* Rg call fzf#vim#grep( 'rg * --column --line-number --no-heading --color=always --smart-case -- '.shellescape(<q-args>), 1, fzf#vim#with_preview(), <bang>0)")
vim.api.nvim_command("let g:fzf_layout = { 'window': { 'width': 0.9, 'height': 0.9, 'relative': v:true } }")
