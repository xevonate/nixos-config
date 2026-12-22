local M = {}

local function setup_diagnostics()
	vim.diagnostic.config({
		severity_sort = true,
		float = { border = "rounded", source = true },
		signs = {
			text = {
				[vim.diagnostic.severity.ERROR] = "✘",
				[vim.diagnostic.severity.WARN] = "▲",
				[vim.diagnostic.severity.HINT] = "⚑",
				[vim.diagnostic.severity.INFO] = "»",
			},
		},
		virtual_text = { prefix = "●" },
	})

	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
		callback = function(event)
			local map = function(keys, func, desc)
				vim.keymap.set("n", keys, func, { buffer = event.buf, desc = desc })
			end
			map("gd", vim.lsp.buf.definition, "Go to definition")
			map("gD", vim.lsp.buf.declaration, "Go to declaration")
			map("gi", vim.lsp.buf.implementation, "Go to implementation")
			--map("grr",        vim.lsp.buf.references,     "Go to references (LSP)")
			map("K", vim.lsp.buf.hover, "Hover docs")
			map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
			map("<leader>ca", vim.lsp.buf.code_action, "Code action")
			map("<leader>cf", function()
				vim.lsp.buf.format({ async = true })
			end, "Format file")
			if vim.bo[event.buf].filetype == "cpp" or vim.bo[event.buf].filetype == "c" then
				map("<leader>cs", "<cmd>ClangdSwitchSourceHeader<CR>", "Switch source/header")
			end
			map("[d", function()
				vim.diagnostic.jump({ count = -1, float = true })
			end, "Previous diagnostic")
			map("]d", function()
				vim.diagnostic.jump({ count = 1, float = true })
			end, "Next diagnostic")
			map("<leader>e", vim.diagnostic.open_float, "Show diagnostic")
			if vim.lsp.inlay_hint then
				vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
			end
		end,
	})
end

local function setup_lsp_servers()
	vim.lsp.config("clangd", {
		capabilities = require("cmp_nvim_lsp").default_capabilities(),
		cmd = {
			"clangd",
			"--background-index",
			"--clang-tidy",
			"--completion-style=detailed",
			"--function-arg-placeholders=true",
			"--header-insertion=iwyu",
			"--fallback-style=LLVM",
			"--log=error",
		},
		filetypes = { "c", "cpp", "objc", "objcpp" },
		root_markers = { "compile_commands.json", "meson.build", ".clangd", ".git" },
	})

	vim.api.nvim_create_autocmd("BufWritePre", {
		pattern = { "*.c", "*.cpp", "*.h", "*.hpp", "*.cc", "*.hh", "*.m", "*.mm" },
		callback = function()
			if #vim.lsp.get_clients({ bufnr = 0, name = "clangd" }) > 0 then
				vim.lsp.buf.format({ async = false })
			end
		end,
	})

	vim.lsp.enable("clangd")

	--

	vim.lsp.config("nixd", {
		capabilities = require("cmp_nvim_lsp").default_capabilities(),
		cmd = { "nixd" },
		filetypes = { "nix" },
		settings = {
			nixd = {
				nixpkgs = { expr = "import (builtins.getFlake (toString ./.)).inputs.nixpkgs { }" },
				formatting = { command = { "nixfmt" } },
			},
		},
	})

	vim.api.nvim_create_autocmd("BufWritePre", {
		pattern = "*.nix",
		callback = function()
			if #vim.lsp.get_clients({ bufnr = 0, name = "nixd" }) > 0 then
				vim.lsp.buf.format({ async = false })
			end
		end,
	})

	vim.lsp.enable("nixd")

	--

	vim.lsp.config("lua_ls", {
		capabilities = require("cmp_nvim_lsp").default_capabilities(),
		cmd = { "lua-language-server" },
		filetypes = { "lua" },
		settings = {
			Lua = {
				runtime = {
					version = "LuaJIT",
				},
				diagnostics = {
					globals = { "vim" },
				},
				workspace = {
					library = vim.api.nvim_get_runtime_file("", true),
					checkThirdParty = false,
				},
				telemetry = {
					enable = false,
				},
			},
		},
	})

	require("conform").setup({
		formatters_by_ft = { lua = { "stylua" } },
		format_on_save = { timeout_ms = 500, lsp_format = "fallback" },
	})

	vim.lsp.enable("lua_ls")

	--

	vim.lsp.config("rust_analyzer", {
		capabilities = require("cmp_nvim_lsp").default_capabilities(),
		cmd = { "rust-analyzer" },
		filetypes = { "rust" },
		root_markers = { "Cargo.toml", "rust-project.json", ".git" },
		settings = {
			["rust-analyzer"] = {
				imports = {
					granularity = {
						group = "module",
					},
					prefix = "self",
				},
				cargo = {
					buildScripts = {
						enable = true,
					},
				},
				procMacro = {
					enable = true,
				},
				diagnostics = {
					enable = true,
					disabled = { "unresolved-proc-macro" },
				},
			},
		},
	})

	vim.api.nvim_create_autocmd("BufWritePre", {
		pattern = "*.rs",
		callback = function()
			if #vim.lsp.get_clients({ bufnr = 0, name = "rust_analyzer" }) > 0 then
				vim.lsp.buf.format({ async = false })
			end
		end,
	})

	vim.lsp.enable("rust_analyzer")

	--

	vim.lsp.config("ruff", {
		capabilities = require("cmp_nvim_lsp").default_capabilities(),
		cmd = { "ruff", "server" },
		filetypes = { "python" },
		root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" },
		on_attach = function(client)
			client.server_capabilities.hoverProvider = false
		end,
	})

	vim.api.nvim_create_autocmd("BufWritePre", {
		pattern = "*.py",
		callback = function()
			if #vim.lsp.get_clients({ bufnr = 0, name = "ruff" }) > 0 then
				vim.lsp.buf.format({ async = false })
			end
		end,
	})

	vim.lsp.enable("ruff")

	--

	vim.lsp.config("superhtml", {
		capabilities = require("cmp_nvim_lsp").default_capabilities(),
		cmd = { "superhtml", "lsp" },
		filetypes = { "html" },
		root_markers = { "package.json", ".git" },
	})
	vim.lsp.enable("superhtml")

	--

	vim.lsp.config("cssls", {
		capabilities = require("cmp_nvim_lsp").default_capabilities(),
		cmd = { "vscode-css-languageserver", "--stdio" },
		filetypes = { "css", "scss", "less" },
		root_markers = { "package.json", ".git" },
		init_options = { provideFormatter = false }, -- formatuje biome
		settings = {
			css = { validate = true },
			scss = { validate = true },
			less = { validate = true },
		},
		on_attach = function(client)
			client.server_capabilities.documentFormattingProvider = false
		end,
	})
	vim.lsp.enable("cssls")

	--

	vim.lsp.config("biome", {
		capabilities = require("cmp_nvim_lsp").default_capabilities(),
		cmd = { "biome", "lsp-proxy" },
		filetypes = {
			"css",
			"javascript",
			"javascriptreact",
			"typescript",
			"typescriptreact",
			"json",
			"jsonc",
		},
		root_markers = { "biome.json", "biome.jsonc", "package.json", ".git" },
	})
	vim.lsp.enable("biome")

	--

	vim.lsp.config("ts_ls", {
		capabilities = require("cmp_nvim_lsp").default_capabilities(),
		cmd = { "typescript-language-server", "--stdio" },
		filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
		root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
		on_attach = function(client)
			client.server_capabilities.documentFormattingProvider = false -- formatuje biome
		end,
	})
	vim.lsp.enable("ts_ls")

	--

	vim.lsp.config("jdtls", {
		capabilities = require("cmp_nvim_lsp").default_capabilities(),

		cmd = { "jdtls" },
		filetypes = { "java" },
		root_markers = { "pom.xml", "build.gradle", ".git" },
	})
	vim.lsp.enable("jdtls")
end

local function setup_cmp()
	local cmp = require("cmp")
	local luasnip = require("luasnip")
	require("luasnip.loaders.from_vscode").lazy_load()

	local kind_icons = {
		Text = "󰉿",
		Method = "󰆧",
		Function = "󰊕",
		Constructor = "",
		Field = "󰜢",
		Variable = "󰀫",
		Class = "󰠱",
		Interface = "",
		Module = "",
		Property = "󰜢",
		Unit = "󰑭",
		Value = "󰎠",
		Enum = "",
		Keyword = "󰌋",
		Snippet = "",
		Color = "󰏘",
		File = "󰈙",
		Reference = "󰈇",
		Folder = "󰉋",
		EnumMember = "",
		Constant = "󰏿",
		Struct = "󰙅",
		Event = "",
		Operator = "󰆕",
		TypeParameter = "",
	}

	cmp.setup({
		snippet = {
			expand = function(args)
				luasnip.lsp_expand(args.body)
			end,
		},
		mapping = cmp.mapping.preset.insert({
			["<C-Space>"] = cmp.mapping.complete(),
			["<CR>"] = cmp.mapping.confirm({ select = true }),
			["<C-e>"] = cmp.mapping.abort(),
			["<C-u>"] = cmp.mapping.scroll_docs(-4),
			["<C-d>"] = cmp.mapping.scroll_docs(4),
			["<Tab>"] = cmp.mapping(function(fallback)
				if cmp.visible() then
					cmp.select_next_item()
				elseif luasnip.expand_or_jumpable() then
					luasnip.expand_or_jump()
				else
					fallback()
				end
			end, { "i", "s" }),
			["<S-Tab>"] = cmp.mapping(function(fallback)
				if cmp.visible() then
					cmp.select_prev_item()
				elseif luasnip.jumpable(-1) then
					luasnip.jump(-1)
				else
					fallback()
				end
			end, { "i", "s" }),
		}),
		sources = cmp.config.sources({
			{ name = "nvim_lsp" },
			{ name = "luasnip" },
		}, {
			{ name = "buffer" },
			{ name = "path" },
		}),
		formatting = {
			format = function(entry, item)
				item.kind = string.format("%s %s", kind_icons[item.kind] or "", item.kind)
				item.menu = ({
					nvim_lsp = "[LSP]",
					luasnip = "[Snip]",
					buffer = "[Buf]",
					path = "[Path]",
				})[entry.source.name]
				return item
			end,
		},
		window = {
			completion = cmp.config.window.bordered(),
			documentation = cmp.config.window.bordered(),
		},
	})

	cmp.setup.cmdline({ "/", "?" }, {
		mapping = cmp.mapping.preset.cmdline(),
		sources = { { name = "buffer" } },
	})

	cmp.setup.cmdline(":", {
		mapping = cmp.mapping.preset.cmdline(),
		sources = cmp.config.sources({ { name = "path" } }, { { name = "cmdline" } }),
	})
end

function M.setup()
	setup_diagnostics()
	setup_lsp_servers()
	setup_cmp()
end

M.setup()

return M
