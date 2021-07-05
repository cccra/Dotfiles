require'lspconfig'.pyright.setup{}
require'lspconfig'.bashls.setup{}
require'lspconfig'.texlab.setup{
	settings = {
		latex = {
			lint = { onChange = true }
		}
	}
}
