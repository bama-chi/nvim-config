return {
	{
		"williamboman/mason.nvim",
		build = ":MasonUpdate",
		cmd = "Mason",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			require("mason").setup({
				ui = {
					border = "rounded",
					height = 0.8,
				},
			})

			-- Outils hors LSP installés automatiquement (les serveurs LSP
			-- sont gérés par mason-lspconfig)
			local registry = require("mason-registry")
			registry.refresh(function()
				for _, name in ipairs({ "tree-sitter-cli" }) do
					local pkg = registry.get_package(name)
					if not pkg:is_installed() then
						pkg:install()
					end
				end
			end)
		end,
	},
	{
		"williamboman/mason-lspconfig.nvim",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			require("mason-lspconfig").setup({
				ensure_installed = { "lua_ls", "pylsp", "dbt", "yamlls" },
				-- stylua est un formatter (none-ls), pas un serveur LSP
				automatic_enable = { exclude = { "stylua" } },
			})
		end,
	},
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			-- Configuration commune pour tous les serveurs
			vim.lsp.config("*", {
				capabilities = capabilities,
				flags = {
					debounce_text_changes = 150,
				},
			})

			-- Keymaps et formatage via LspAttach plutôt qu'un on_attach dans "*" :
			-- un serveur qui définit son propre on_attach (comme dbt, pour
			-- :LspDbtCompile et :LspDbtShow) remplacerait celui de "*"
			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(args)
					local client = vim.lsp.get_client_by_id(args.data.client_id)
					local bufnr = args.buf

					-- Désactiver le formatage LSP : c'est none-ls qui formate
					-- (on n'y touche donc pas pour le client null-ls lui-même)
					if client and client.name ~= "null-ls" then
						client.server_capabilities.documentFormattingProvider = false
						client.server_capabilities.documentRangeFormattingProvider = false
					end

					local opts = { noremap = true, silent = true, buffer = bufnr }
					vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
					vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
					vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
				end,
			})

			-- Serveur dbt (fourni par dbt v2, installé via Mason)
			-- --no-manage-state : ne dépend pas de dbt State (fonction payante),
			--   un login expiré sur la plateforme ne fait donc pas planter le serveur
			-- --lint-enabled true : active le linter dbt (suit la config SQLFluff du projet)
			vim.lsp.config("dbt", {
				cmd = { "dbt", "lsp", "--no-manage-state", "--lint-enabled", "true" },
			})

			-- Configuration spécifique pour lua_ls
			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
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

			-- Configuration pour pylsp
			vim.lsp.config("pylsp", {
				settings = {
					pylsp = {
						plugins = {
							pycodestyle = {
								ignore = { "W391" },
								maxLineLength = 100,
							},
						},
					},
				},
			})

			-- mason-lspconfig (automatic_enable) active déjà les serveurs
			-- installés ; cet appel couvre le cas d'un serveur présent hors Mason
			vim.lsp.enable({ "lua_ls", "pylsp", "dbt", "yamlls" })

			-- Configuration des diagnostics
			vim.diagnostic.config({
				virtual_text = false,
				severity_sort = true,
				float = {
					border = "rounded",
					source = "always",
					header = "",
					prefix = "",
				},
			})
		end,
	},
}
