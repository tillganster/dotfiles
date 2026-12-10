-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- LazyVim restores clipboard=unnamedplus on VeryLazy; undo it so registers stay separate
vim.opt.clipboard = ""

-- 4 spaces in Python and Bazel
autocmd("FileType", {
	group = augroup("indent4", { clear = true }),
	pattern = { "python", "bzl" },
	callback = function()
		vim.bo.expandtab = true
		vim.bo.tabstop = 4
		vim.bo.shiftwidth = 4
	end,
})

-- Shell highlighting for *.zsh-theme
autocmd({ "BufRead", "BufNewFile" }, {
	group = augroup("zsh_theme", { clear = true }),
	pattern = "*.zsh-theme",
	callback = function()
		vim.bo.syntax = "sh"
	end,
})

-- Auto-organize imports on save (TS/JS/Go), like coc's OR
--
-- NOTE: this must run *synchronously* and finish (request + edit application)
-- before any other BufWritePre handler (e.g. conform.nvim's autoformat) can
-- touch the buffer. vim.lsp.buf.code_action() is async: it only sends the
-- request here and applies the resulting edit later, whenever the response
-- arrives. If conform reformats the buffer in between (e.g. Prettier), the
-- offsets in the organizeImports edit become stale and get applied to the
-- wrong position once the buffer has shifted, corrupting text (e.g. a
-- mid-identifier space being inserted, "LightTheme" -> "LightThe me").
-- Using request_sync + apply_workspace_edit here guarantees the edit is
-- fully applied before this callback returns, so later BufWritePre
-- autocmds (like conform's format-on-save) see the final, correct buffer.
autocmd("BufWritePre", {
	group = augroup("organize_imports", { clear = true }),
	pattern = { "*.ts", "*.tsx", "*.js", "*.jsx", "*.go" },
	callback = function(args)
		local bufnr = args.buf
		local clients = vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/codeAction" })
		for _, client in ipairs(clients) do
			local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
			params.context = { only = { "source.organizeImports" }, diagnostics = {} }
			local resp = client:request_sync("textDocument/codeAction", params, 1000, bufnr)
			if resp and resp.result then
				for _, action in ipairs(resp.result) do
					if action.edit then
						vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
					end
				end
			end
		end
	end,
})

-- Soft-wrap prose files
autocmd("FileType", {
	group = augroup("prose_wrap", { clear = true }),
	pattern = { "text", "markdown", "html", "xhtml", "eruby" },
	callback = function()
		vim.wo.wrap = true
		vim.wo.linebreak = true
		vim.opt_local.list = false
	end,
})

-- Slightly different background for all floating windows/popups
local function set_float_hl()
	vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#1e1f29" })
	vim.api.nvim_set_hl(0, "FloatBorder", { bg = "#1e1f29", fg = "#6272a4" })
end
set_float_hl()
autocmd("ColorScheme", {
	group = augroup("float_hl", { clear = true }),
	callback = set_float_hl,
})

-- Open file search when vim is opened with no file argument
local function open_file_search()
	if vim.fn.argc() ~= 0 then
		return
	end
	local bufname = vim.api.nvim_buf_get_name(0)
	if bufname ~= "" and vim.fn.isdirectory(bufname) == 0 then
		return
	end
	vim.schedule(function()
		Snacks.picker.files()
	end)
end

-- autocmds.lua is loaded on VeryLazy (after VimEnter), so run immediately
-- when Vim has already finished entering; otherwise hook VimEnter.
if vim.v.vim_did_enter == 1 then
	open_file_search()
else
	autocmd("VimEnter", {
		group = augroup("file_search_on_empty", { clear = true }),
		callback = open_file_search,
	})
end
