vim.g.mapleader = " "

-- Numérotation hybride : numéro absolu sur la ligne courante,
-- distance relative sur les autres (pratique pour 5j, 3k, d7j…)
vim.opt.number = true
vim.opt.relativenumber = true

-- Configuration de la persistance de l'historique
local undodir = vim.fn.expand("~/.local/share/nvim/undodir")

-- Créer le répertoire s'il n'existe pas
if vim.fn.isdirectory(undodir) == 0 then
	vim.fn.mkdir(undodir, "p")
end

-- Activer la persistance de l'historique
vim.opt.undofile = true
vim.opt.undodir = undodir
vim.opt.undolevels = 1000
vim.opt.undoreload = 10000

vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldenable = true
vim.opt.foldlevel = 99
