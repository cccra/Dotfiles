require'lspconfig'.texlab.setup{
	settings = {
		latex = {
			lint = { onChange = true }
		}
	}
}
