-- Raccourci vers un picker builtin (telescope est chargé au premier appel)
local function builtin(name, opts)
	return function()
		require("telescope.builtin")[name](opts or {})
	end
end

return {
	"nvim-telescope/telescope.nvim",
	tag = "v0.2.2",
	dependencies = {
		"nvim-lua/plenary.nvim",
		{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
	},
	cmd = "Telescope",
	keys = {
		{ "<C-f>", builtin("find_files"), desc = "Telescope : fichiers" },
		{ "<leader>f", builtin("live_grep"), desc = "Telescope : grep dans le projet" },
		{ "<leader>w", builtin("grep_string"), mode = { "n", "v" }, desc = "Telescope : grep du mot / de la sélection" },
		{ "<leader>b", builtin("buffers"), desc = "Telescope : buffers ouverts" },
		{ "<leader>d", builtin("diagnostics"), desc = "Telescope : diagnostics du projet" },
		{ "<leader>r", builtin("resume"), desc = "Telescope : rouvrir la dernière recherche" },
		{ "<leader>/", builtin("current_buffer_fuzzy_find"), desc = "Telescope : chercher dans le fichier" },
	},
	config = function()
		local telescope = require("telescope")
		local actions = require("telescope.actions")

		telescope.setup({
			defaults = {
				-- Grande fenêtre, prompt en haut, résultats de haut en bas,
				-- aperçu du code à droite (ou en dessous si le terminal est étroit)
				layout_strategy = "flex",
				sorting_strategy = "ascending",
				layout_config = {
					width = 0.92,
					height = 0.88,
					prompt_position = "top",
					flex = { flip_columns = 140 },
					horizontal = { preview_width = 0.55 },
					vertical = { preview_height = 0.55, mirror = true },
				},
				-- « fichier.lua  lua/plugins » : le nom du fichier d'abord,
				-- le dossier ensuite, en grisé
				path_display = { "filename_first" },
				dynamic_preview_title = true,
				prompt_prefix = "   ",
				selection_caret = "▍ ",
				entry_prefix = "  ",
				results_title = false,
				winblend = 0,

				file_ignore_patterns = { "%.git/", "node_modules/", "target/", "dbt_packages/" },
				set_env = { COLORTERM = "truecolor" },
				vimgrep_arguments = {
					"rg",
					"--color=never",
					"--no-heading",
					"--with-filename",
					"--line-number",
					"--column",
					"--smart-case",
					"--hidden",
					"--glob=!.git/",
				},

				mappings = {
					i = {
						-- Mêmes touches que la complétion (nvim-cmp)
						["<C-j>"] = actions.move_selection_next,
						["<C-k>"] = actions.move_selection_previous,
						-- Défiler l'aperçu
						["<C-d>"] = actions.preview_scrolling_down,
						["<C-u>"] = actions.preview_scrolling_up,
						-- Envoyer tous les résultats (ou la sélection Tab) en quickfix
						["<C-q>"] = actions.smart_send_to_qflist + actions.open_qflist,
						["<Esc>"] = actions.close,
					},
				},
			},
			pickers = {
				find_files = { hidden = true },
				live_grep = {
					-- Les espaces deviennent ".*" : « foo bar » trouve les lignes
					-- contenant foo puis bar, sans exiger la phrase exacte
					on_input_filter_cb = function(prompt)
						return { prompt = prompt:gsub("%s+", ".*") }
					end,
				},
				buffers = { sort_mru = true, ignore_current_buffer = true },
				-- Pickers LSP : nom de fichier plus large et ligne de code sans indentation
				lsp_references = { fname_width = 50, trim_text = true, include_declaration = false },
				lsp_definitions = { fname_width = 50, trim_text = true },
				lsp_implementations = { fname_width = 50, trim_text = true },
				lsp_document_symbols = { symbol_width = 50 },
				lsp_dynamic_workspace_symbols = { fname_width = 50, symbol_width = 40 },
				diagnostics = { line_width = "full" },
			},
		})
		telescope.load_extension("fzf")
	end,
}
