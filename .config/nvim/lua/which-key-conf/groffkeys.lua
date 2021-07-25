require("which-key").setup {

	require("which-key").register({ [" "] = "Jump to next marker" }, { prefix = " ", mode = "i" }),
	require("which-key").register({ [" "] = "Jump to next marker" }, { prefix = " ", mode = "n" }),
}
