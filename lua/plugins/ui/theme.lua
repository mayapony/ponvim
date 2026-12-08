return {
	{
		"projekt0n/github-nvim-theme",
		name = "github-theme",
		priority = 10000,
		lazy = false,
		config = function()
			-- 让插件/状态栏按深色背景处理
			vim.o.background = "dark"
			require("github-theme").setup({
				options = {
					-- 不再透明：VS Code Dark 2026 的编辑器底色 #121314 要自己画出来
					transparent = false,
					terminal_colors = true,
					styles = {
						comments = "italic",
						keywords = "NONE",
						functions = "NONE",
						strings = "NONE",
						variables = "NONE",
					},
				},
			})

			vim.cmd.colorscheme("github_dark_default")

			-- ===== VS Code "Dark 2026" 配色覆盖 =====
			-- 取自 VSCode 1.149 内置主题 theme-defaults/themes/2026-dark.json。
			-- 语法色（注释 #8b949e / 常量 #79c0ff / 函数 #d2a8ff / 标签 #7ee787 /
			-- 字符串 #a5d6ff / 变量 #ffa657）本身就和 github_dark_default 一致，
			-- 所以这里只重画界面色，外加 2026 特有的关键字蓝 #569cd6。
			local hl = function(name, val)
				vim.api.nvim_set_hl(0, name, val)
			end

			-- 编辑器底
			hl("Normal", { fg = "#bfbfbf", bg = "#121314" })
			hl("NormalNC", { fg = "#bfbfbf", bg = "#121314" })
			hl("EndOfBuffer", { fg = "#121314", bg = "#121314" })
			hl("SignColumn", { bg = "#121314" })
			hl("Folded", { fg = "#8C8C8C", bg = "#191A1B" })

			-- 行号 / 光标行 / 选区
			hl("LineNr", { fg = "#858889", bg = "#121314" })
			hl("CursorLineNr", { fg = "#BBBEBF", bg = "#121314", bold = true })
			hl("CursorLine", { bg = "#242526" })
			hl("CursorColumn", { bg = "#242526" })
			hl("ColorColumn", { bg = "#242526" })
			hl("Cursor", { fg = "#121314", bg = "#BBBEBF" })
			hl("TermCursor", { fg = "#121314", bg = "#BBBEBF" })
			hl("Visual", { bg = "#276782" })
			hl("VisualNOS", { bg = "#276782" })
			hl("Search", { fg = "#bfbfbf", bg = "#276782" })
			hl("IncSearch", { fg = "#121314", bg = "#3994BC", bold = true })
			hl("CurSearch", { link = "IncSearch" })
			hl("MatchParen", { fg = "#121314", bg = "#3994BC", bold = true })

			-- 分栏 / 状态栏 / 标签页
			hl("WinSeparator", { fg = "#2A2B2C", bg = "#121314" })
			hl("VertSplit", { link = "WinSeparator" })
			hl("WinBar", { fg = "#bfbfbf", bg = "#191A1B", bold = true })
			hl("WinBarNC", { fg = "#8C8C8C", bg = "#191A1B" })
			hl("StatusLine", { fg = "#8C8C8C", bg = "#191A1B" })
			hl("StatusLineNC", { fg = "#8C8C8C", bg = "#121314" })
			hl("TabLine", { fg = "#8C8C8C", bg = "#191A1B" })
			hl("TabLineSel", { fg = "#bfbfbf", bg = "#121314" })
			hl("TabLineFill", { bg = "#191A1B" })

			-- 浮窗 / 补全 / 命令行
			hl("NormalFloat", { fg = "#bfbfbf", bg = "#202122" })
			hl("FloatBorder", { fg = "#2A2B2C", bg = "#202122" })
			hl("FloatTitle", { fg = "#bfbfbf", bg = "#202122", bold = true })
			hl("Pmenu", { fg = "#bfbfbf", bg = "#202122" })
			hl("PmenuSel", { fg = "#ededed", bg = "#2C2D2E" })
			hl("PmenuSbar", { bg = "#191A1B" })
			hl("PmenuThumb", { bg = "#4B4C4D" })
			hl("WinSeparator", { fg = "#2A2B2C" })

			-- 提示类
			hl("Directory", { fg = "#48A0C7" })
			hl("Title", { fg = "#48A0C7", bold = true })
			hl("ErrorMsg", { fg = "#f48771" })
			hl("WarningMsg", { fg = "#e5ba7d" })
			hl("MoreMsg", { fg = "#3994BC" })
			hl("Question", { fg = "#3994BC" })
			hl("DiagnosticError", { fg = "#f48771" })
			hl("DiagnosticWarn", { fg = "#e5ba7d" })
			hl("DiagnosticInfo", { fg = "#48A0C7" })
			hl("DiagnosticHint", { fg = "#8C8C8C" })

			-- neo-tree（侧边栏跟随编辑器底色，目录/图标用 Dark 2026 链接蓝）
			hl("NeoTreeNormal", { fg = "#bfbfbf", bg = "#121314" })
			hl("NeoTreeNormalNC", { fg = "#bfbfbf", bg = "#121314" })
			hl("NeoTreeWinSeparator", { fg = "#2A2B2C", bg = "#121314" })
			hl("NeoTreeEndOfBuffer", { fg = "#121314", bg = "#121314" })
			hl("NeoTreeTitleBar", { fg = "#48A0C7", bg = "#191A1B", bold = true })
			hl("NeoTreeRootName", { fg = "#48A0C7", bold = true })
			hl("NeoTreeDirectoryName", { fg = "#48A0C7" })
			hl("NeoTreeDirectoryIcon", { fg = "#48A0C7" })
			hl("NeoTreeExpander", { fg = "#8C8C8C" })

			-- 2026 把关键字/存储类换成蓝色 #569cd6（github_dark_default 是红 #ff7b72）
			for _, g in ipairs({
				"Keyword",
				"Statement",
				"Conditional",
				"Repeat",
				"StorageClass",
				"Exception",
				"@keyword",
				"@keyword.function",
				"@keyword.return",
				"@storageclass",
			}) do
				hl(g, { fg = "#569cd6" })
			end
		end,
	},
}
