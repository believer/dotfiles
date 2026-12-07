local utils = require("utils")

local o = vim.opt
local ol = vim.opt_local
local g = vim.g
local map = vim.keymap.set
local gh = utils.gh

-- Map leader
g.mapleader = " "
g.maplocalleader = " "

-- Install plugins
vim.pack.add({
	gh("L3MON4D3/LuaSnip"), -- Snippets
	gh("folke/tokyonight.nvim"), -- Color scheme
	gh("lewis6991/gitsigns.nvim"), -- Git signs in gutter
	gh("mason-org/mason.nvim"), -- LSP installer
	gh("neovim/nvim-lspconfig"), -- LSP configs
	gh("nvim-mini/mini.nvim"), -- Mini pickers
	gh("nvim-orgmode/orgmode"), -- Org mode
	gh("nvim-tree/nvim-web-devicons"), -- Icons in file explorer
	gh("stevearc/conform.nvim"), -- Formatter
	gh("stevearc/oil.nvim"), -- File explorer
	gh("tpope/vim-surround"), -- Actions on surrounding context

	{ src = gh("nvim-treesitter/nvim-treesitter"), version = "main" }, -- Treesitter
	{ src = gh("saghen/blink.cmp"), version = "v1" }, -- Completions

	-- Neogit
	gh("sindrets/diffview.nvim"),
	gh("NeogitOrg/neogit"),
})

-- Postinstall hooks
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind, cwd = ev.data.spec.name, ev.data.kind, ev.data.path

		if name == "luasnip" then
			vim.system({ "make", "install_jsregexp" }, { cwd = cwd })
		end

		if name == "mason" then
			vim.cmd("MasonUpdate")
		end

		if name == "nvim-treesitter" then
			vim.system({ "make" }, { cwd = cwd })
		end

		if name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end

		if name == "blink.cmp" then
			vim.system({ "cargo", "build", "--release" }, { cwd = cwd })
		end
	end,
})

-- Setup plugins
--------------------------------------------------

-- Use Neovim's new UI
require("vim._core.ui2").enable()

-- Deeplinking support for apps
require("deeplinks").setup()

-- Neogit
require("neogit").setup({
	disable_hint = true,
	kind = "replace",
})

-- Orgmode
local orgfiles = "~/.orgfiles/"
local notes = "~/.orgfiles/notes"

require("orgmode").setup({
	org_agenda_files = {
		orgfiles .. "/*",
		orgfiles .. "/projects/**/*",
		orgfiles .. "/journal/**/*",
	},
	org_default_notes_file = orgfiles .. "refile.org",
	org_startup_indented = true,
	org_capture_templates = {
		n = {
			description = "New note",
			template = "#+TITLE: %^{Title}\n#+AUTHOR: Rickard Natt och Dag\n#+CREATED: %U\n\n%?",
			target = notes .. "%^{Name}.org",
		},
		i = {
			description = "Inbox",
			template = "* %^{Title}\n  %U\n  %?",
			target = notes .. "inbox.org",
		},
	},
})

-- Org mode
vim.api.nvim_create_autocmd("FileType", {
	pattern = "org",
	callback = function()
		ol.conceallevel = 2
		ol.concealcursor = "nc"
	end,
})

-- Treesitter
-- Custom parsers
vim.api.nvim_create_autocmd("User", {
	pattern = "TSUpdate",
	callback = function()
		require("nvim-treesitter.parsers").gritql = {
			install_info = {
				url = "https://github.com/biomejs/tree-sitter-gritql",
				queries = "queries",
			},
		}
	end,
})

vim.filetype.add({ extension = { grit = "gritql" } })

-- Install parsers
local ensureInstalled = {
	"css",
	"go",
	"gritql",
	"html",
	"javascript",
	"json",
	"lua",
	"rust",
	"scss",
	"swift",
	"templ",
	"tsx",
	"typescript",
	"yaml",
}

-- Only install parsers that aren't already installed
local tsInstalled = require("nvim-treesitter.config").get_installed()
local parsers = vim.iter(ensureInstalled)
	:filter(function(parser)
		return not vim.tbl_contains(tsInstalled, parser)
	end)
	:totable()

require("nvim-treesitter").install(parsers)
require("nvim-treesitter").setup({
	autopairs = { enable = true },
	indent = { enable = true },
	highlight = {
		additional_vim_regex_highlighting = false,
		enable = true,
	},
})

-- Start Treesitter
vim.api.nvim_create_autocmd("FileType", {
	callback = function()
		-- Enable treesitter highlighting and disable regex syntax
		pcall(vim.treesitter.start)
		-- Enable treesitter-based indentation
		vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end,
})

-- LSP
-- Display diagnostic messages inline
vim.diagnostic.config({
	virtual_text = { current_line = true },
})

require("mason").setup()

vim.lsp.config.tsc = {
	settings = {
		typescript = {
			preferences = {
				importModuleSpecifier = "non-relative",
				importModuleSpecifierEnding = "minimal",
				preferTypeOnlyAutoImports = true,
			},
			suggest = {
				autoImports = true,
				includeCompletionsForImportStatements = true,
			},
		},
	},
}

vim.lsp.config.tailwindcss = {
	settings = {
		tailwindCSS = {
			classAttributes = { "class", "className", "class:list", "classList", "ngClass" },
			includeLanguages = {
				templ = "html",
			},
			lint = {
				cssConflict = "warning",
				invalidApply = "error",
				invalidConfigPath = "error",
				invalidScreen = "error",
				invalidTailwindDirective = "error",
				invalidVariant = "error",
				recommendedVariantOrder = "warning",
			},
			experimental = {
				-- Support tailwind-variants
				classRegex = {
					{ "tv\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" },
				},
			},
			validate = true,
		},
	},
}

vim.lsp.config.lua_ls = {
	settings = {
		Lua = {
			diagnostics = {
				globals = { "vim" },
			},
		},
	},
}

vim.lsp.config.yamlls = {
	settings = {
		yaml = {
			format = {
				enable = true,
			},
			schemas = {
				["https://raw.githubusercontent.com/nexlabstudio/maestro-workbench/refs/heads/dev/schema/schema.v0.json"] = "/apps/blackbird/.maestro/**/*",
				["https://www.schemastore.org/github-workflow.json"] = "/.github/workflows/*",
			},
		},
	},
}

vim.lsp.enable({
	"biome",
	"clangd",
	"cssls",
	"gopls",
	"jsonls",
	"lua_ls",
	"prettierd",
	"sourcekit",
	"stylua",
	"templ",
	"tsc",
	"org",
	"yamlfmt",
	"yamlls",
	"graphql",
})

-- Luasnip
local ls = require("luasnip")

ls.setup({
	enable_autosnippets = true,
})

require("luasnip.loaders.from_lua").load({
	paths = "~/.dotfiles/nvim/lua/snippets",
})

ls.filetype_extend("javascript", { "typescript" })
ls.filetype_extend("typescriptreact", { "typescript" })

map("i", "<C-e>", function()
	ls.expand_or_jump(1)
end, { silent = true })
-- map({ "i", "s" }, "<C-J>", function()
-- 	ls.jump(1)
-- end, { silent = true })
map({ "i", "s" }, "<C-K>", function()
	ls.jump(-1)
end, { silent = true })

-- Blink
require("blink.cmp").setup({
	snippets = { preset = "luasnip" },
	sources = {
		default = { "lsp", "path", "snippets", "buffer" },
		per_filetype = {
			org = { "orgmode" },
		},
		providers = {
			orgmode = {
				name = "Orgmode",
				module = "orgmode.org.autocompletion.blink",
				fallbacks = { "buffer" },
			},
		},
	},
	completion = {
		documentation = {
			auto_show = true,
		},
		ghost_text = {
			enabled = false,
		},
		menu = {
			auto_show = function(ctx)
				return ctx.mode ~= "cmdline"
			end,
			draw = {
				treesitter = { "lsp" },
				columns = {
					{ "kind_icon" },
					{ "label", "label_description", gap = 1 },
					{ "kind" },
				},
			},
		},
		accept = {
			auto_brackets = {
				semantic_token_resolution = {
					blocked_filetypes = { "typescriptreact" },
				},
			},
		},
	},
	keymap = {
		preset = "default",
		["<Tab>"] = { "snippet_forward", "select_and_accept", "fallback" },
		["S-<Tab>"] = { "snippet_backward", "select_prev", "fallback" },
		["<CR>"] = { "select_and_accept", "fallback" },
	},
	appearance = {
		use_nvim_cmp_as_default = true,
		nerd_font_variant = "mono",
	},
})

-- Mini
require("mini.extra").setup()
require("mini.pairs").setup()

local MiniPick = require("mini.pick")
MiniPick.setup()

--- Delete buffers from pickers
local pick_buffers = function()
	local wipeout_cur = function()
		vim.api.nvim_buf_delete(MiniPick.get_picker_matches().current.bufnr, {})
	end
	MiniPick.builtin.buffers({}, { mappings = { wipeout = { char = "<C-d>", func = wipeout_cur } } })
end

-- Oil
local oil = require("oil")

oil.setup({
	keymaps = {
		["<C-v>"] = "actions.select_vsplit",
		["<C-x>"] = "actions.select_split",
		["<C-h>"] = false, -- Original select_split
		["<C-l>"] = false, -- Original refresh
		["<C-r>"] = "actions.refresh",
	},
})

-- Hide certain files in file explorer
oil.set_is_hidden_file(function(name)
	return name:match("^%.") ~= nil or vim.endswith(name, "_templ.go")
end)

-- Conform
local formatter_settings = {
	format_on_save = {
		timeout_ms = 500,
		lsp_format = "fallback",
	},
	formatters_by_ft = {
		css = { "biome-check" },
		cpp = { "clang-format" },
		-- Enable formatting of embedded languages using injected
		-- For example, sql from queries/go/injections.scm
		go = { "goimports", "injected" },
		json = { "biome-check" },
		lua = { "stylua" },
		markdown = { "prettierd" },
		ruby = { "rubyfmt" },
		rust = { "rustfmt" },
		sql = { "pg_format" },
		swift = { "swiftformat" },
		yaml = { "yamlfmt" },
	},
}

local js_types = {
	"javascript",
	"typescript",
	"javascriptreact",
	"typescriptreact",
}

for _, type in ipairs(js_types) do
	formatter_settings.formatters_by_ft[type] = { "biome-check" }
end

require("conform").setup(formatter_settings)

-- Color scheme
vim.api.nvim_create_autocmd("BufEnter", {
	pattern = "*.org",
	callback = function()
		-- Remove background color for folds in OrgMode
		vim.api.nvim_set_hl(0, "Folded", { bg = "NONE" })
	end,
})
vim.api.nvim_create_autocmd("BufLeave", {
	pattern = "*.org",
	callback = function()
		vim.api.nvim_set_hl(0, "Folded", {}) -- resets to colorscheme default
	end,
})
vim.api.nvim_create_autocmd("ColorScheme", {
	pattern = "*",
	callback = function()
		vim.api.nvim_set_hl(0, "@org.headline.level1", { fg = "#b4f9f8" })
		vim.api.nvim_set_hl(0, "@org.headline.level2", { fg = "#0db9d7" })
		vim.api.nvim_set_hl(0, "@org.headline.level3", { fg = "#7aa2f7" })
		vim.api.nvim_set_hl(0, "@org.keyword.todo", { fg = "#ff9e64" })
		vim.api.nvim_set_hl(0, "@org.keyword.done", { fg = "#9ece6a" })
	end,
})

vim.cmd.colorscheme("tokyonight-night")

-- Custom plugins (must run after color scheme to get correct colors)
require("statusbar").setup()

-- Super simple todo-comments using Treesitter
local KEYWORDS = {
	TODO = { fg = "#7dcfff", bg = "#0d2533" },
	FIXME = { fg = "#f7768e", bg = "#310f1c" },
	HACK = { fg = "#ff9e64", bg = "#331e0d" },
	NOTE = { fg = "#9ece6a", bg = "#1a2e0f" },
	WARN = { fg = "#e0af68", bg = "#2e2309" },
	PERF = { fg = "#bb9af7", bg = "#1e1433" },
}

local function apply_todo_highlights()
	for k, v in pairs(KEYWORDS) do
		vim.api.nvim_set_hl(0, k .. "Tag", { fg = v.fg, bg = v.bg, bold = true })
		vim.fn.matchadd(k .. "Tag", k .. ":")
	end
end

vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter" }, {
	callback = apply_todo_highlights,
})

-- Basic settings
--------------------------------------------------

-- Enable Neovim 0.12 features
vim.cmd.packadd("nvim.undotree") -- Undo tree

-- Basics
o.number = true -- Line numbers
o.relativenumber = true -- Relative line numbers
o.linebreak = true -- Wrap long lines with full words
o.scrolloff = 10 -- Keep 10 lines above/below cursor
o.splitright = true -- Split new buffers to the right
o.iskeyword:remove("-") -- Treat dash as word separator
o.spelllang = { "en", "sv" } -- Spell check English and Swedish

-- Indentation
o.tabstop = 2 -- 1 tab = 2 spaces
o.shiftwidth = 2 -- Indentation width
o.autoindent = true -- Copy indent from current line
o.expandtab = true -- Use spaces instead of tabs
o.smartindent = true -- Smart auto-indenting
o.foldmethod = "expr" -- Needed for foldexpr
o.foldexpr = "nvim_treesitter#foldexpr()" -- Use treesitter folding
o.foldlevel = 99 -- Set fold level. 99 is "no folds closed"

-- Search
o.ignorecase = true -- Case insensitive search
o.smartcase = true -- Case sensitive search when using capital characters
o.hlsearch = false -- Don't highlight search results
o.incsearch = true -- Show matches as you type

-- Visual
o.termguicolors = true -- Enable highlight groups
o.signcolumn = "yes" -- Always display the sign column (where errors are displayed)
o.showcmd = false -- Hide partial commands in status bar
o.winborder = "rounded" -- Windows, like hover or completion, have 1px solid rounded border
o.pumborder = "rounded" -- Same as above, but for popup menus
vim.api.nvim_set_hl(0, "Pmenu", { bg = "#1a1b26" }) -- Popupmenu
vim.api.nvim_set_hl(0, "PmenuSel", { fg = "#c0caf5", bg = "#484B6A" }) -- Popupmenu selected items
vim.api.nvim_set_hl(0, "PmenuBorder", { fg = "#484B6A", bg = "#1a1b26" }) -- Pumborder color, bg is TokyoNight and fg is a lighter version of bg

vim.cmd("highlight clear SignColumn") -- Remove highlighting of sign column

-- Backups
o.swapfile = false
o.undofile = true -- Persist undos after buffers are unloaded

-- Org mode
vim.api.nvim_create_autocmd("FileType", {
	pattern = "org",
	callback = function()
		ol.conceallevel = 2
		ol.concealcursor = "nc"
	end,
})

map("v", "<leader>y", '"+y') -- Copy to system clipboard

-- Simplify moving between panes
map("n", "<C-J>", "<C-W><C-J>")
map("n", "<C-K>", "<C-W><C-K>")
map("n", "<C-L>", "<C-W><C-L>")
map("n", "<C-H>", "<C-W><C-H>")

-- Center cursor when scrolling up and down
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- Files / Searching
map("n", "-", ":Oil<CR>")
map("n", "<leader>;", ":Pick files<CR>") -- Files
map("n", "<leader>?", ":Pick grep_live<CR>") -- Search in files
map("n", "<leader>bs", pick_buffers) -- Search in buffers
map("n", "<leader>bl", ":Pick buf_lines<CR>") -- Search in buffers
map("n", "<leader>th", ":Pick help<CR>") -- Help files
map("n", "<leader>tr", ":Pick resume<CR>") -- Resume latest pick

-- Git
map("n", "<leader>gp", ":Neogit push<CR>")
map("n", "<leader>gg", ":Neogit<CR>")
map("n", "<leader>gs", ":Neogit<CR>")
map("n", "<leader>gl", ":NeogitLogCurrent<CR>")
map("n", "<leader>gu", ":!git up<CR>")
map("n", "<leader>gz", ":Gitsigns toggle_current_line_blame<CR>")
map("n", "<leader>gcb", ":Pick git_commits path='%'<CR>") -- Commits for current buffer
map("n", "<leader>gcc", ":Pick git_commits<CR>") -- Commits

--- Diffs
map("n", "<leader>gd", ":DiffviewOpen<CR>")
map("n", "<leader>gdc", ":DiffviewClose<CR>")
map("n", "<leader>gdt", ":DiffviewFileHistory %<CR>")

--- Hunk management
map("n", "<leader>ghr", ":Gitsigns reset_hunk<CR>")
map("n", "<leader>ghn", ":Gitsigns next_hunk<CR>")
map("n", "<leader>ghp", ":Gitsigns prev_hunk<CR>")
map("n", "<leader>ghc", ":Gitsigns preview_hunk<CR>")
map("n", "<leader>ghs", ":Gitsigns stage_hunk<CR>")

-- Custom
map("n", "<leader>ad", 'diwxda"<CR>') -- Remove HTML attributes
map("n", "<leader>ar", ":TSRemoveUnused<CR>")
map("n", "<leader>at", ":TSOrganizeImports<CR>")
map("n", "<leader>ai", ":TSAddImports<CR>")
map("n", "<leader>uu", ":Undotree<CR>")
map("n", "<leader>bd", [[:silent! execute "%bd|e#|bd#"<CR>]])

-- LSP key bindings
map("n", "gd", vim.lsp.buf.definition) -- Go to definition
map("n", "gD", vim.lsp.buf.declaration) -- Go to declaration
map("n", "gV", ":vert winc ]<CR>") -- Open definition in vertical split
map("n", "<leader>ih", function()
	vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end)

-- Deeplinks
map("n", "<leader>dl", ":DeepLink<CR>")
map("n", "<leader>dr", ":DeepLinkReload<CR>")

-- Packages
map("n", "<leader>pu", vim.pack.update)

-- Spelling
map("n", "<leader>ww", function()
	vim.wo.spell = not vim.wo.spell
end)
map("n", "<leader>ws", function()
	utils.add_word_to_lang("sv")
end)
map("n", "<leader>we", function()
	utils.add_word_to_lang("en")
end)

-- Remap things I usually mistype
map("n", "q:", "<Nop>")
map("n", ":W", ":write<CR>")

-- Remove arrow keys
map("n", "<Up>", "<Nop>")
map("n", "<Down>", "<Nop>")
map("n", "<Left>", "<Nop>")
map("n", "<Right>", "<Nop>")

-- Restart
local session_file = vim.fn.stdpath("state") .. "/session.vim"

vim.keymap.set("n", "<leader>qr", function()
	vim.cmd("mks! " .. vim.fn.fnameescape(session_file))
	vim.cmd("restart source " .. vim.fn.fnameescape(session_file))
end, { desc = "Restart nvim and restore session" })

local augroup = vim.api.nvim_create_augroup("UserConfig", {})

-- Highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup,
	callback = function()
		vim.highlight.on_yank()
	end,
})

-- Add code action commands
local autocommands = {
	ts_commands = {
		pattern = js_types,
		triggers = { "FileType" },
		callback = function()
			local commands = {
				{ name = "TSRemoveUnused", source = "source.removeUnused.ts" },
				{ name = "TSAddImports", source = "source.addMissingImports.ts" },
				{ name = "TSOrganizeImports", source = "source.organizeImports.ts" },
			}

			for _, c in ipairs(commands) do
				vim.api.nvim_create_user_command(c.name, function()
					vim.lsp.buf.code_action({
						apply = true,
						context = {
							only = { c.source },
							diagnostics = {},
						},
					})
				end, {})
			end
		end,
	},
}

utils.add_autocommands(autocommands)

-- Special key maps
--------------------------------------------------

local function open_or_focus_target(target_path)
	local target_bufnr = vim.fn.bufnr(target_path)

	-- Check if the buffer is already displayed in a window in the current tab
	if target_bufnr ~= -1 then
		local target_winid = vim.fn.bufwinid(target_bufnr)
		if target_winid ~= -1 then
			vim.api.nvim_set_current_win(target_winid)
			return
		end
	end

	-- If not currently visible, open in a new split on the right
	vim.cmd("rightbelow vsplit " .. vim.fn.fnameescape(target_path))
end

local function open_related_test_split()
	local current_file = vim.api.nvim_buf_get_name(0)
	if current_file == "" then
		return
	end

	local target_file = nil

	-- 1. If inside a test file -> target source file
	if current_file:match("%.spec%.") or current_file:match("%.test%.") then
		local source_path = current_file:gsub("%.spec%.", "."):gsub("%.test%.", ".")
		source_path = source_path:gsub("/__tests__/", "/"):gsub("^tests/", ""):gsub("^test/", "")

		target_file = source_path

	-- 2. If inside a source file -> search for test file locations
	else
		local dir, filename, ext = current_file:match("(.-)([^/]+)%.([^.]+)$")
		if not filename or not ext then
			return
		end

		local candidates = {
			-- Co-located .spec or .test
			string.format("%s%s.spec.%s", dir, filename, ext),
			string.format("%s%s.spec.%sx", dir, filename, ext),
			string.format("%s%s.test.%s", dir, filename, ext),
			string.format("%s%s.test.%sx", dir, filename, ext),
			-- Local __tests__ subfolder
			string.format("%s__tests__/%s.spec.%s", dir, filename, ext),
			string.format("%s__tests__/%s.spec.%sx", dir, filename, ext),
			string.format("%s__tests__/%s.test.%s", dir, filename, ext),
			string.format("%s__tests__/%s.test.%sx", dir, filename, ext),
		}

		for _, path in ipairs(candidates) do
			if vim.fn.filereadable(path) == 1 then
				target_file = path
				break
			end
		end

		if not target_file then
			target_file = candidates[1]
		end
	end

	open_or_focus_target(target_file)
end

map("n", "<leader>tt", open_related_test_split, {
	desc = "Open related test file in right split",
	silent = true,
})
