-- Barre d'onglets : uniquement le nom du fichier (sans le chemin), dans un
-- cadre arrondi. L'onglet sélectionné est plus large et en couleur, pour
-- ressortir des autres. Un ● signale des modifications non sauvegardées.

-- Demi-cercles gauche / droit de la Nerd Font (U+E0B6, U+E0B4)
local LEFT, RIGHT = "\u{E0B6}", "\u{E0B4}"

-- Couleurs prises dans la palette catppuccin ; redéfinies à chaque
-- changement de colorscheme
local function set_highlights()
	local ok, palettes = pcall(require, "catppuccin.palettes")
	if not ok then
		return
	end
	local c = palettes.get_palette()
	local hl = function(name, opts)
		vim.api.nvim_set_hl(0, name, opts)
	end
	hl("TabLineFill", { bg = c.mantle })
	-- Onglet inactif : cadre discret
	hl("TabPill", { fg = c.overlay1, bg = c.surface0 })
	hl("TabPillEdge", { fg = c.surface0, bg = c.mantle })
	hl("TabPillModified", { fg = c.peach, bg = c.surface0 })
	-- Onglet sélectionné : couleur d'accent, texte en gras
	hl("TabPillSel", { fg = c.crust, bg = c.blue, bold = true })
	hl("TabPillSelEdge", { fg = c.blue, bg = c.mantle })
	hl("TabPillSelModified", { fg = c.crust, bg = c.blue, bold = true })
end

vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("tabline_highlights", { clear = true }),
	callback = set_highlights,
})

-- Buffer à afficher pour un onglet : celui de la fenêtre active, sauf si
-- c'est un buffer spécial (Neo-tree, Telescope, quickfix…). Dans ce cas,
-- on prend le premier vrai fichier de l'onglet.
local function tab_buffer(tabnr)
	local buflist = vim.fn.tabpagebuflist(tabnr)
	local current = buflist[vim.fn.tabpagewinnr(tabnr)]
	if vim.bo[current].buftype == "" then
		return current
	end
	for _, bufnr in ipairs(buflist) do
		if vim.bo[bufnr].buftype == "" then
			return bufnr
		end
	end
	return current
end

local function file_icon(name)
	local ok, devicons = pcall(require, "nvim-web-devicons")
	if not ok then
		return ""
	end
	local icon = devicons.get_icon(name, vim.fn.fnamemodify(name, ":e"), { default = true })
	return icon and (icon .. " ") or ""
end

function _G.tabline_filename()
	local parts = {}
	local current_tab = vim.fn.tabpagenr()
	for tabnr = 1, vim.fn.tabpagenr("$") do
		local bufnr = tab_buffer(tabnr)
		local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t")
		if name == "" then
			name = "[Sans nom]"
		end
		local label = file_icon(name) .. name
		-- % est un caractère spécial de 'tabline'
		label = label:gsub("%%", "%%%%")

		local selected = tabnr == current_tab
		local group = selected and "TabPillSel" or "TabPill"
		-- L'onglet sélectionné a plus de marge : il est plus large que les autres
		local pad = selected and "  " or " "
		local modified = vim.bo[bufnr].modified and ("%#" .. group .. "Modified# ●") or ""

		table.insert(parts, ("%%%dT"):format(tabnr)) -- cliquer sélectionne l'onglet
		table.insert(parts, "%#TabLineFill# ")
		table.insert(parts, "%#" .. group .. "Edge#" .. LEFT)
		table.insert(parts, "%#" .. group .. "#" .. pad .. label .. modified .. "%#" .. group .. "#" .. pad)
		table.insert(parts, "%#" .. group .. "Edge#" .. RIGHT)
	end
	table.insert(parts, "%#TabLineFill#%T")
	return table.concat(parts)
end

vim.o.tabline = "%!v:lua.tabline_filename()"
