require("options")
require("keymaps")
require("autocmds")

vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		if ev.data.spec.name ~= "nvim-treesitter" then
			return
		end
		if ev.data.kind ~= "install" and ev.data.kind ~= "update" then
			return
		end
		if not ev.data.active then
			vim.cmd.packadd("nvim-treesitter")
		end
		vim.cmd("TSUpdate")
	end,
})

local gh = function(repo)
	return "https://github.com/" .. repo
end

local specs = {
	gh("folke/tokyonight.nvim"),
	gh("ellisonleao/gruvbox.nvim"),

	gh("rafamadriz/friendly-snippets"),
	gh("folke/lazydev.nvim"),
	{ src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },

	gh("neovim/nvim-lspconfig"),
	gh("mason-org/mason.nvim"),
	gh("mason-org/mason-lspconfig.nvim"),
	gh("WhoIsSethDaniel/mason-tool-installer.nvim"),

	gh("ibhagwan/fzf-lua"),
	{ src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },

	gh("nvim-tree/nvim-tree.lua"),
	gh("nvim-lualine/lualine.nvim"),
	gh("folke/which-key.nvim"),
	gh("stevearc/conform.nvim"),

	gh("tpope/vim-fugitive"),
	gh("tpope/vim-surround"),
	gh("tpope/vim-eunuch"),
	gh("tpope/vim-repeat"),
	gh("christoomey/vim-tmux-navigator"),
}
if vim.g.have_nerd_font then
	table.insert(specs, gh("nvim-tree/nvim-web-devicons"))
end
vim.pack.add(specs)

-- Colorscheme
require("tokyonight").setup({ styles = { comments = { italic = false } } })
require("gruvbox").setup({})
vim.cmd.colorscheme("gruvbox")

-- Small plugins
require("which-key").setup({ delay = 0, icons = { mappings = vim.g.have_nerd_font } })
require("nvim-tree").setup({})
vim.keymap.set("n", "<leader>n", "<cmd>NvimTreeFindFileToggle<CR>", { desc = "[N]vimTree Find File" })

require("lualine").setup({
	options = {
		section_separators = "",
		component_separators = "",
		globalstatus = true,
		icons_enabled = true,
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = {},
		lualine_c = { "branch", "filename" },
		lualine_x = {
			{ "diagnostics", sources = { "nvim_diagnostic" }, sections = { "error" }, update_in_insert = false },
		},
		lualine_y = {},
		lualine_z = { "branch" },
	},
	inactive_sections = { lualine_c = { "filename" } },
})

-- Formatting
require("conform").setup({
	notify_on_error = false,
	formatters_by_ft = {
		lua = { "stylua" },
		javascript = { "prettierd", "prettier", stop_after_first = true },
		typescript = { "prettierd", "prettier", stop_after_first = true },
		typescriptreact = { "prettierd", "prettier", stop_after_first = true },
		json = { "prettierd", "prettier", stop_after_first = true },
		php = { "pint" },
	},
})
vim.keymap.set("", "<leader>=", function()
	require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "[F]ormat buffer" })

-- Completion (blink.cmp, built-in snippet engine + friendly-snippets)
require("lazydev").setup({
	library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } } },
})

require("blink.cmp").setup({
	cmdline = { enabled = true },
	keymap = {
		preset = "none",
		-- ["<CR>"] = { "accept", "fallback" },
		-- ["<Up>"] = { "select_prev", "fallback" },
		-- ["<Down>"] = { "select_next", "fallback" },
		-- ["<C-j>"] = { "select_next", "fallback" },
		-- ["<C-k>"] = { "select_prev", "fallback" },
		["<C-y>"] = { "accept", "fallback" },
		["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
		["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
		["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
		["<C-p>"] = { "select_prev", "fallback_to_mappings" },
		["<C-n>"] = { "select_next", "fallback_to_mappings" },
		["<C-b>"] = { "scroll_documentation_up", "fallback" },
		["<C-f>"] = { "scroll_documentation_down", "fallback" },
	},
	appearance = { nerd_font_variant = "mono" },
	completion = {
		documentation = { auto_show = true, auto_show_delay_ms = 300 },
		list = { selection = { preselect = true, auto_insert = false } },
	},
	sources = {
		default = { "lazydev", "lsp", "path", "snippets", "buffer" },
		providers = {
			lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
		},
	},
	snippets = { preset = "default" },
	signature = { enabled = true },
})

-- fzf-lua (same mappings as before)
local fzf = require("fzf-lua")
fzf.setup({
	defaults = { formatter = "path.filename_first" },
	keymap = {
		fzf = {
			["ctrl-n"] = "down",
			["ctrl-p"] = "up",
		},
	},
	winopts = {
		preview = {
			layout = "horizontal", -- never vertical
			horizontal = "right:35%", -- preview 35%, results 65%
		},
	},
	buffers = {
		actions = {
			["ctrl-x"] = false,
			["ctrl-d"] = { fn = require("fzf-lua").actions.buf_del, reload = true },
		},
	},
})
fzf.register_ui_select()

local map = vim.keymap.set
map("n", "<leader>sh", fzf.helptags, { desc = "[S]earch [H]elp" })
map("n", "<leader>sk", fzf.keymaps, { desc = "[S]earch [K]eymaps" })
map("n", "<leader>sgf", fzf.git_files, { desc = "[S]earch [G]it [F]iles" })
map("n", "<leader>sgc", fzf.git_commits, { desc = "[S]earch [G]it [C]ommits" })
map("n", "<leader>sgs", fzf.git_stash, { desc = "[S]earch [G]it [S]tash" })
map("n", "<leader>sgb", fzf.git_bcommits, { desc = "[S]earch [G]it [b]commits" })
map("n", "<leader>sgB", fzf.git_branches, { desc = "[S]earch [G]it [B]ranches" })
map("n", "<leader>ss", fzf.builtin, { desc = "[S]earch [S]elect picker" })
map("n", "<leader>su", fzf.grep_cword, { desc = "[S]earch current word" })
map("n", "<leader>f", fzf.live_grep, { desc = "[S]earch by [G]rep" })
map("n", "<leader>sd", fzf.diagnostics_workspace, { desc = "[S]earch [D]iagnostics" })
map("n", "<leader>sr", fzf.resume, { desc = "[S]earch [R]esume" })
map("n", "<leader>st", fzf.colorschemes, { desc = "[S]earch [T]hemes" })
map("n", "<leader>so", fzf.buffers, { desc = "[S]earch in [O]pen buffers" })
map("v", "<leader>f", fzf.grep_visual, { desc = "Grep visual selection" })

local special_repos = { "~/Repos/dotfiles" }
local function norm(p)
	return (vim.fs.normalize(vim.fn.fnamemodify(vim.fn.expand(p), ":p")):gsub("/$", ""))
end
local function in_special_repo()
	local root = vim.fs.root(0, ".git") or vim.fs.root(vim.uv.cwd(), ".git")
	if not root then
		return false
	end
	root = norm(root)
	for _, repo in ipairs(special_repos) do
		if root == norm(repo) then
			return true
		end
	end
	return false
end

map("n", "<leader>sf", function()
	fzf.files({ hidden = in_special_repo() })
end, { desc = "[S]earch [F]iles" })
map("n", "<leader>s.f", function()
	fzf.files({ hidden = true })
end, { desc = "[S]earch [.]files" })

-- LSP (minimal)
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
	callback = function(e)
		local function lmap(k, f, d)
			vim.keymap.set("n", k, f, { buffer = e.buf, desc = "LSP: " .. d })
		end
		lmap("grd", fzf.lsp_definitions, "Definition")
		lmap("grn", vim.lsp.buf.rename, "Rename")
		lmap("grr", fzf.lsp_references, "References")
		lmap("gri", fzf.lsp_implementations, "Implementation")
		lmap("grt", fzf.lsp_typedefs, "Type definition")
	end,
})

-- Diagnostics: errors only, sign in gutter + underline, no virtual text
local E = vim.diagnostic.severity.ERROR
vim.diagnostic.config({
	severity_sort = true,
	update_in_insert = false,
	virtual_text = false,
	underline = { severity = E },
	signs = {
		severity = E,
		text = { [E] = vim.g.have_nerd_font and "󰅚" or "E" },
	},
	float = { border = "rounded", source = "if_many" },
})

vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

local servers = {
	lua_ls = { settings = { Lua = { completion = { callSnippet = "Replace" } } } },
	intelephense = {}, -- PHP (Laravel)
	ts_ls = {}, -- JS/TS/React (nodejs)
}
for name, cfg in pairs(servers) do
	vim.lsp.config(name, cfg)
end

require("mason").setup({})
local ensure = vim.tbl_keys(servers)
vim.list_extend(ensure, { "stylua", "prettierd" })
require("mason-tool-installer").setup({ ensure_installed = ensure })
require("mason-lspconfig").setup({ automatic_enable = true })

-- Treesitter: highlight only (plugin just installs parsers)
require("nvim-treesitter").install({
	"env",
	"bash",
	"c",
	"diff",
	"html",
	"lua",
	"luadoc",
	"markdown",
	"markdown_inline",
	"query",
	"vim",
	"vimdoc",
})
vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		if not pcall(vim.treesitter.start, args.buf) then
			local lang = vim.treesitter.language.get_lang(args.match)
			if lang then
				require("nvim-treesitter").install(lang)
			end
		end
	end,
})

-- Fugitive
local function gmap(lhs, cmd, desc)
	map("n", "<leader>g" .. lhs, cmd, { desc = "Git: " .. desc })
end
gmap("g", "<cmd>G<cr>", "status")
gmap("p", "<cmd>G pull<cr>", "pull")
gmap("P", "<cmd>G push<cr>", "push")
gmap("f", "<cmd>G fetch<cr>", "fetch")
gmap("r", "<cmd>G remote -v<cr>", "remotes")
gmap("l", "<cmd>diffget //3<cr>", "diffget right (//3)")
gmap("h", "<cmd>diffget //2<cr>", "diffget left (//2)")

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
