require'nvim-treesitter.configs'.setup {
	highlight = { enable = true, },
	indent = { enable = false, },
	ensure_installed = { "lua", "latex", "bibtex", "bash", "python", "cpp", "html", "css", "comment" },
}
