require("nvchad.configs.lspconfig").defaults()

-- QML, for ~/.config/quickshell. Arch names the server qmlls6, and Quickshell tells it
-- where things are through .qmlls.ini.
vim.lsp.config("qmlls", { cmd = { "qmlls6" }, root_markers = { ".qmlls.ini" } })

local servers = { "html", "cssls", "qmlls" }
vim.lsp.enable(servers)

-- read :h vim.lsp.config for changing options of lsp servers 
