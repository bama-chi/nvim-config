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
					local function map(lhs, rhs, desc)
						vim.keymap.set("n", lhs, rhs, vim.tbl_extend("force", opts, { desc = desc }))
					end
					local function picker(name, picker_opts)
						return function()
							require("telescope.builtin")[name](picker_opts)
						end
					end
					map("K", vim.lsp.buf.hover, "LSP : documentation")
					map("<leader>ca", vim.lsp.buf.code_action, "LSP : actions de code")
					-- Navigation via Telescope (aperçu du code) ; gd saute directement
					-- s'il n'y a qu'un seul résultat. grr, gri et gO remplacent les
					-- raccourcis natifs de Neovim, qui ouvrent la quickfix.
					map("gd", picker("lsp_definitions"), "LSP : définition")
					-- Comme Ctrl+w gf : la définition dans un nouvel onglet (s'il y a
					-- plusieurs résultats, Telescope s'ouvre ; Ctrl+t y ouvre un onglet)
					map("<C-w>gd", picker("lsp_definitions", { jump_type = "tab" }), "LSP : définition dans un nouvel onglet")
					map("grr", picker("lsp_references"), "LSP : références")
					map("gri", picker("lsp_implementations"), "LSP : implémentations")
					map("gO", picker("lsp_document_symbols"), "LSP : symboles du fichier")
					map("<leader>S", picker("lsp_dynamic_workspace_symbols"), "LSP : symboles du projet")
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
				-- Message affiché en fin de ligne, uniquement sur la ligne du
				-- curseur (les autres lignes gardent juste le signe en marge)
				virtual_text = { current_line = true, spacing = 4, prefix = "●" },
				severity_sort = true,
				-- Pas de mise à jour pendant la frappe, seulement en sortant du mode insertion
				update_in_insert = false,
				-- Icônes Nerd Font en marge (codes Unicode : les glyphes privés se
				-- perdent facilement au copier-coller)
				signs = {
					text = {
						[vim.diagnostic.severity.ERROR] = "\u{F057}",
						[vim.diagnostic.severity.WARN] = "\u{F071}",
						[vim.diagnostic.severity.INFO] = "\u{F05A}",
						[vim.diagnostic.severity.HINT] = "\u{F0335}",
					},
				},
				float = {
					border = "rounded",
					source = true,
					header = "",
					prefix = "",
				},
				-- ]d / [d : sauter au diagnostic suivant / précédent et
				-- afficher son message complet dans une fenêtre flottante
				jump = {
					on_jump = function(diagnostic, bufnr)
						if diagnostic then
							vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
						end
					end,
				},
			})

			-- Message complet des diagnostics de la ligne dans une fenêtre flottante
			vim.keymap.set("n", "<leader>e", function()
				vim.diagnostic.open_float({ scope = "line" })
			end, { desc = "Diagnostics de la ligne" })
		end,
	},
}
