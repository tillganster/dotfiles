-- Custom plugin specs extending LazyVim

return {
	-- Dracula colorscheme (matching the old vimrc)
	{ "Mofiqul/dracula.nvim" },
	{
		"LazyVim/LazyVim",
		opts = { colorscheme = "dracula" },
	},

	-- Yank history with overlay (was mapped to <C-c> in keymaps.lua)
	{
		"ptdewey/yankbank-nvim",
		opts = {},
	},

	-- gitsigns: keep old C-j/C-k hunk navigation + <leader>h* mappings
	{
		"lewis6991/gitsigns.nvim",
		opts = {
			on_attach = function(bufnr)
				local gs = package.loaded.gitsigns
				local function map(mode, l, r, desc)
					vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
				end

				-- Hunk navigation (C-j/C-k chosen over [/] to avoid German keyboard awkwardness)
				map("n", "<C-j>", gs.next_hunk, "Next hunk")
				map("n", "<C-k>", gs.prev_hunk, "Prev hunk")

				-- Hunk operations
				map("n", "<leader>hs", gs.stage_hunk, "Stage hunk")
				map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
				map("n", "<leader>hu", gs.undo_stage_hunk, "Undo stage hunk")
				map("n", "<leader>hp", gs.preview_hunk, "Preview hunk")

				-- Toggles
				map("n", "<leader>tb", gs.toggle_current_line_blame, "Toggle line blame")
				map("n", "<leader>td", gs.toggle_deleted, "Toggle deleted")
				map("n", "<leader>tw", gs.toggle_word_diff, "Toggle word diff")

			end,
		},
	},

	-- which-key group labels for ported mappings
	{
		"folke/which-key.nvim",
		opts = {
			spec = {
				{ "<leader>h", group = "git hunk" },
				{ "<leader>t", group = "toggle" },
			},
		},
	},

	-- Bash support (no official LazyVim extra): language server + lint/format tools
	{
		"neovim/nvim-lspconfig",
		opts = {
			servers = {
				bashls = {
					settings = {
						bashIde = {
							shellcheckPath = "shellcheck",
						},
					},
				},
				-- kotlin.nvim starts/configures these servers itself; disabling
				-- them here stops the LazyVim kotlin extra / mason-lspconfig
				-- from auto-enabling a bare, unconfigured client that would
				-- conflict with kotlin.nvim (see its README "Important" note).
				kotlin_lsp = false,
				kotlin_language_server = false,
			},
		},
	},
	{
		"mason-org/mason.nvim",
		opts = {
			ensure_installed = {
				"bash-language-server",
				"shellcheck",
				"shfmt",
				"kotlin-lsp", -- JetBrains kotlin-lsp, used by kotlin.nvim
			},
		},
	},
	{
		"stevearc/conform.nvim",
		opts = {
			formatters_by_ft = {
				sh = { "shfmt" },
				bash = { "shfmt" },
			},
		},
	},

	-- Markdown preview: replace the unmaintained iamcco plugin from the
	-- lang.markdown extra with the maintained sammaji fork. A distinct name is
	-- needed because both repos are called "markdown-preview.nvim" and lazy.nvim
	-- would otherwise merge them into one spec.
	{ "iamcco/markdown-preview.nvim", enabled = false },
	{
		"sammaji/markdown-preview.nvim",
		name = "markdown-preview-sammaji.nvim",
		cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
		ft = { "markdown" },
		opts = {},
		keys = {
			{ "<leader>cp", ft = "markdown", "<cmd>MarkdownPreviewToggle<cr>", desc = "Markdown Preview" },
		},
	},

	-- Extra plugins ported from vimrc (no LazyVim equivalent)
	{ "bazelbuild/vim-bazel", dependencies = { "google/vim-maktaba" } },
	{ "cmhamill/vim-jrnl" },
	{ "andrewstuart/vim-kubernetes" },
	{ "stephpy/vim-yaml" },

	-- DAP: keep the old F-key mappings on top of extras.dap.core defaults
	{
		"mfussenegger/nvim-dap",
		keys = {
			{
				"<F5>",
				function()
					require("dap").continue()
				end,
				desc = "DAP Continue",
			},
			{
				"<F9>",
				function()
					require("dap").toggle_breakpoint()
				end,
				desc = "DAP Toggle Breakpoint",
			},
			{
				"<F10>",
				function()
					require("dap").step_over()
				end,
				desc = "DAP Step Over",
			},
			{
				"<F11>",
				function()
					require("dap").step_into()
				end,
				desc = "DAP Step Into",
			},
			{
				"<F12>",
				function()
					require("dap").step_out()
				end,
				desc = "DAP Step Out",
			},
			{
				"<leader>dt",
				function()
					require("dap").terminate()
				end,
				desc = "DAP Terminate",
			},
			{
				"<leader>du",
				function()
					require("dapui").toggle()
				end,
				desc = "DAP UI Toggle",
			},
		},
	},
	{
		"folke/trouble.nvim",
		opts = {}, -- for default options, refer to the configuration section for custom setup.
		cmd = "Trouble",
		keys = {
			{
				"<leader>xx",
				"<cmd>Trouble diagnostics toggle<cr>",
				desc = "Diagnostics (Trouble)",
			},
			{
				"<leader>xX",
				"<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
				desc = "Buffer Diagnostics (Trouble)",
			},
			{
				"<leader>cs",
				"<cmd>Trouble symbols toggle focus=false<cr>",
				desc = "Symbols (Trouble)",
			},
			{
				"<leader>cl",
				"<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
				desc = "LSP Definitions / references / ... (Trouble)",
			},
			{
				"<leader>xL",
				"<cmd>Trouble loclist toggle<cr>",
				desc = "Location List (Trouble)",
			},
			{
				"<leader>xQ",
				"<cmd>Trouble qflist toggle<cr>",
				desc = "Quickfix List (Trouble)",
			},
		},
	},
	{
		"AlexandrosAlexiou/kotlin.nvim",
		ft = { "kotlin" },
		dependencies = {
			"mason-org/mason.nvim",
			"mason-org/mason-lspconfig.nvim",
			"folke/trouble.nvim",
		},
		-- Without an explicit config()/opts, lazy.nvim never calls setup()
		-- and the plugin does nothing on "kotlin" filetype -> no LSP attaches.
		config = function()
			require("kotlin").setup({})
		end,
	},
}
