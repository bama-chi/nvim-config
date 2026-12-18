return {
	-- Donne le filetype "dbt" aux .sql d'un projet dbt : coloration Jinja + SQL
	-- (tree-sitter-dbt), gf sur ref(), % entre les tags Jinja, schémas dbt
	-- pour yamlls. Pas de setup().
	"dobsontom/dbt-ft.nvim",
	-- Ne pas lazy-loader : c'est lui qui détecte le filetype dbt
	lazy = false,
	config = function()
		-- Le serveur dbt formate le fichier sur disque et pas le buffer, donc
		-- son formatage est désactivé dans nvim-lspconfig. À la place, on lance
		-- `dbt format` après la sauvegarde, puis on recharge le buffer.
		-- (dbt 2.1 doit corriger le formatage du serveur ; on pourra alors
		-- supprimer cet autocmd.)
		vim.api.nvim_create_autocmd("BufWritePost", {
			group = vim.api.nvim_create_augroup("dbt_format", { clear = true }),
			pattern = "*.sql",
			callback = function(ev)
				local dbt = vim.lsp.get_clients({ bufnr = ev.buf, name = "dbt" })[1]
				if not dbt then
					return
				end
				vim.system(
					{ "dbt", "format", "--no-manage-state", vim.api.nvim_buf_get_name(ev.buf) },
					{ cwd = dbt.root_dir },
					vim.schedule_wrap(function(result)
						vim.cmd("silent! checktime " .. ev.buf)
						if result.code ~= 0 then
							vim.notify("dbt format:\n" .. result.stdout .. result.stderr, vim.log.levels.WARN)
						end
					end)
				)
			end,
		})
	end,
}
