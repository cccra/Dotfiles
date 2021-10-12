require('neorg').setup {
	load = {
		['core.defaults'] = {}, -- Load all the default modules
		['core.norg.concealer'] = {}, -- Allows for use of icons
		['core.keybinds'] = {
			config = {
				default_keybinds = true,
				neorg_leader = '<Leader>n'
			}
		},
		-- ['core.integrations.telescope'] = {}, -- Enable the telescope modulee
		['core.norg.dirman'] = { -- Manage your directories with Neorg
			config = {
				workspaces = {
					my_workspace = '~/dox/.notes'
				}
			}
		},
		-- ['core.norg.completion'] = {
		-- 	config = {
		-- 		engine = 'nvim-cmp'
		-- 	}
		-- },
		-- ['core.integrations.treesitter'] = {
		--             config = {
		--                 highlights = {
		-- 			heading = {
		-- 				['1'] = {
		-- 					title = '+Heading1',
		-- 					prefix = '+Heading1',
		-- 				},
		-- 				['2'] = {
		-- 					title = '+Heading2',
		-- 					prefix = '+Heading2',
		-- 				},
		-- 				['3'] = {
		-- 					title = '+Heading3',
		-- 					prefix = '+Heading3',
		-- 				},
		-- 				['4'] = {
		-- 					title = '+Heading4',
		-- 					prefix = '+Heading4',
		-- 				},
		-- 				['5'] = {
		-- 					title = '+Heading5',
		-- 					prefix = '+Heading5',
		-- 				},
		-- 				['6'] = {
		-- 					title = '+Heading6',
		-- 					prefix = '+Heading6',
		-- 				}
		-- 			},
		-- 			asdf = 'guifg=#fff',
		--                 }
		--             }
		--         }
	},
}

-- require('neorg.callbacks').on_event('core.keybinds.events.enable_keybinds', function(_, keybinds)
--
--     keybinds.map_event_to_mode('norg', {
--         n = { -- Bind keys in normal mode
--             { '<C-s>', 'core.integrations.telescope.find_linkable' },
--             -- { '<cr>', 'core.norg.esupports.goto_link' },
--         },
--
--         i = { -- Bind in insert mode
--             { '<C-l>', 'core.integrations.telescope.insert_link' },
--         }
--     }, { silent = true, noremap = true })
-- end)
