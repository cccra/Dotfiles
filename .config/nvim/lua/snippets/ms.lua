local bind = vim.api.nvim_set_keymap
-- Groff', { noremap = true, silent = true } )
bind('n', '<Space><Space>', '/<++><CR>"_cf>', { noremap = true, silent = true } )
bind('i', '<Space><Space>', '<Esc>/<++><CR>"_cf>', { noremap = true, silent = true } )
