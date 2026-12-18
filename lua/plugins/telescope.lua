-- Dossiers et fichiers exclus de toutes les recherches (fichiers et grep).
-- Syntaxe .gitignore : « dossier/ » exclut ce dossier à n'importe quelle
-- profondeur, « *.ext » tous les fichiers de cette extension.
-- Les fichiers listés dans le .gitignore (dans un dépôt git) ou dans un
-- .ignore à la racine du projet sont aussi exclus.
local excluded = {
	".git/",
	"node_modules/",
	"target/",
	"dbt_packages/",
	"logs/",
	"*.log",
}

-- --hidden : inclure les fichiers cachés (.env.example, .sqlfluff…)
local rg_filters = { "--hidden" }
for _, glob in ipairs(excluded) do
	table.insert(rg_filters, "--glob=!" .. glob)
end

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
		{
			"<leader>F",
			-- on_input_filter_cb remplacé : le prompt part tel quel à ripgrep
			builtin("live_grep", {
				prompt_title = "Live Grep (regex)",
				on_input_filter_cb = function(prompt)
					return { prompt = prompt }
				end,
			}),
			desc = "Telescope : grep regex dans le projet",
		},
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

				set_env = { COLORTERM = "truecolor" },
				-- Exclusions passées à ripgrep (liste `excluded` en haut du fichier)
				vimgrep_arguments = vim.list_extend({
					"rg",
					"--color=never",
					"--no-heading",
					"--with-filename",
					"--line-number",
					"--column",
					"--smart-case",
				}, rg_filters),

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
				find_files = {
					find_command = vim.list_extend({ "rg", "--files", "--color=never" }, rg_filters),
				},
				live_grep = {
					-- Recherche du texte tel quel : les caractères spéciaux des regex
					-- sont échappés, sinon « ref( » est une regex invalide et ripgrep
					-- ne renvoie rien. Les espaces deviennent ".*" : « foo bar »
					-- trouve les lignes contenant foo puis bar.
					-- Pour une vraie regex : <leader>F
					on_input_filter_cb = function(prompt)
						local escaped = prompt:gsub("[\\%.%+%*%?%(%)|%[%]{}%^%$]", "\\%0")
						return { prompt = (escaped:gsub("%s+", ".*")) }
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
