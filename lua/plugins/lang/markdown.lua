--@module "lazy"
--@type LazySpec

return {
	{
		"OXY2DEV/markview.nvim",
		ft = "markdown",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		opts = {},
	},
	{
		"iamcco/markdown-preview.nvim",
		cmd = { "MarkdownPreview", "MarkdownPreviewToggle", "MarkdownPreviewStop" },
		ft = { "markdown" },
		-- 预编译二进制，不走 app/ 的 npm 依赖（缺 node_modules 时 node fallback 只打印一行版本号就退出）
		-- 必须写成 ":" 开头的 build：lazy 只在 cmd 形式里先把插件加进 rtp，函数形式会 E117: Unknown function
		build = ":call mkdp#util#install_sync(v:true)",
		init = function()
			-- 默认跟随系统深浅色，这里固定亮色
			vim.g.mkdp_theme = "light"
			-- 预览固定开在独立 profile 的 Chrome 实例里，不打扰日常 Chrome 和 9333 那个调试 Chrome
			-- g:mkdp_browserfunc 走 rpc 调用，只认 vimscript 函数名（写 v:lua.* 会 E117），所以下面套一层
			_G.MkdpOpenBrowser = function(url)
				vim.fn.jobstart({
					"/mnt/c/Program Files/Google/Chrome/Application/chrome.exe",
					"--user-data-dir=C:\\Users\\mashuhao1\\AppData\\Local\\mdp-profile",
					url,
				}, { detach = true })
			end
			vim.cmd([[function! MkdpOpenBrowser(url) abort
				call v:lua.MkdpOpenBrowser(a:url)
			endfunction]])
			vim.g.mkdp_browserfunc = "MkdpOpenBrowser"
		end,
	},
}
