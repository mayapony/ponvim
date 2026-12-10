return {
	{ -- Formatting
		"stevearc/conform.nvim",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			local conform = require("conform")

			-- 获取项目格式化状态的存储路径
			local function get_format_state_path()
				return vim.fn.stdpath("data") .. "/project_format_states.json"
			end

			-- 加载项目格式化状态
			local function load_format_states()
				local path = get_format_state_path()
				local file = io.open(path, "r")
				if file then
					local content = file:read("*all")
					file:close()
					local ok, states = pcall(vim.json.decode, content)
					if ok then
						return states
					end
				end
				return {}
			end

			-- 保存项目格式化状态
			local function save_format_states(states)
				local path = get_format_state_path()
				local file = io.open(path, "w")
				if file then
					file:write(vim.json.encode(states))
					file:close()
				end
			end

			-- 获取当前项目路径
			local function get_project_path()
				return vim.fn.getcwd()
			end

			-- 检查当前项目是否启用格式化
			local function is_format_enabled()
				local states = load_format_states()
				local project = get_project_path()
				-- 默认启用格式化
				return states[project] ~= false
			end

			-- 切换当前项目的格式化状态
			local function toggle_format()
				local states = load_format_states()
				local project = get_project_path()
				states[project] = not is_format_enabled()
				save_format_states(states)

				local status = states[project] and "enabled" or "disabled"
				vim.notify(string.format("Formatting %s for project: %s", status, project), vim.log.levels.INFO)
			end

			conform.setup({
				formatters_by_ft = {
					javascript = { "prettierd", "eslint_d" },
					typescript = { "prettierd", "eslint_d" },
					javascriptreact = { "prettierd", "eslint_d" },
					typescriptreact = { "prettierd", "eslint_d" },
					svelte = { "prettierd" },
					css = { "prettierd" },
					html = { "prettierd" },
					json = { "prettierd" },
					yaml = { "prettierd" },
					markdown = { "prettierd" },
					graphql = { "prettierd" },
					lua = { "stylua" },
					python = { "isort", "black" },
				},
				format_on_save = function(bufnr)
					-- 检查当前项目是否启用格式化
					if not is_format_enabled() then
						return
					end
					-- 返回格式化配置
					return {
						async = false,
						timeout_ms = 500,
					}
				end,
			})

			-- 设置快捷键
			vim.keymap.set("n", "<leader>tf", toggle_format, { desc = "[T]oggle [F]ormat" })
		end,
	},

	{ -- lint
		"mfussenegger/nvim-lint",
		event = {
			"BufReadPre",
			"BufNewFile",
		},
		config = function()
			local lint = require("lint")

			lint.linters_by_ft = {
				javascript = { "eslint" },
				typescript = { "eslint" },
				javascriptreact = { "eslint" },
				typescriptreact = { "eslint" },
				svelte = { "eslint" },
				python = { "pylint" },
			}

			-- Fix Eslint Error
			-- 1. Could not parse linter output due to: Expected value but found invalid token at character 1 output: Error: Could not find config file.
			-- https://github.com/mfussenegger/nvim-lint/issues/462
			-- lint.linters.eslint = require("lint.util").wrap(lint.linters.eslint, function(diagnostic)
			-- 	-- try to ignore "No ESLint configuration found" error
			-- 	if diagnostic.message:find("Error: Could not find config file") then
			-- 		return nil
			-- 	end
			-- 	return diagnostic
			-- end)

			-- 只跑本机装了的 linter：缺二进制时 nvim-lint 会用 ERROR 级 notify，
			-- 在 autocmd 里会变成 "Error in BufEnter Autocommands" 中断操作
			local function available(linter)
				if vim.fn.executable(linter.name) == 1 then
					return true
				end
				-- eslint 自己会优先用项目内的 node_modules/.bin/eslint
				local bin = vim.fn.getcwd() .. "/node_modules/.bin/" .. linter.name
				return (vim.uv or vim.loop).fs_stat(bin) ~= nil
			end

			local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

			vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
				group = lint_augroup,
				callback = function()
					lint.try_lint(nil, { filter = available })
				end,
			})
		end,
	},
}
