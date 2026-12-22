return {
	{
		"snacks.nvim",
		opts = {
			terminal = {
				win = {
					on_win = function(self)
						Snacks.util.wo(self.win, {
							winhighlight = Snacks.util.winhl(vim.wo[self.win].winhighlight, {
								Normal = "TerminalTransparentNormal",
								NormalNC = "TerminalTransparentNormal",
							}),
						})
					end,
				},
			},
		},
	},
}
