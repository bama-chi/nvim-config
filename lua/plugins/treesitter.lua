return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	-- La branche main ne supporte pas le lazy-loading
	lazy = false,
	build = ":TSUpdate",
	-- Mason fournit tree-sitter-cli (nécessaire pour compiler les parsers)
	-- et doit avoir ajouté son bin/ au PATH avant l'installation
	dependencies = { "williamboman/mason.nvim" },
	config = function()
		-- Les parsers dbt et sql sont installés par dbt-ft.nvim
		require("nvim-treesitter").install({ "lua", "python", "yaml" })

		-- Le folding est configuré dans vim-options.lua (vim.treesitter.foldexpr)
		vim.api.nvim_create_autocmd("FileType", {
			callback = function(args)
				-- dbt-ft.nvim démarre Tree-sitter et gère l'indentation lui-même
				if vim.bo[args.buf].filetype == "dbt" then
					return
				end
				-- Échoue silencieusement si aucun parser n'existe pour ce filetype
				if not pcall(vim.treesitter.start, args.buf) then
					return
				end
				vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end,
		})
	end,
}
