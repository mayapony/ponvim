-- vim-herdr-navigation (Neovim side), adapted to this config.
--
-- ctrl+h/j/k/l move between Neovim windows; at a window edge they hand off to
-- herdr so focus crosses into the neighbouring herdr pane. lua/plugins/tools/
-- tmux.lua loads aserowy/tmux.nvim on VeryLazy and installs its own ctrl+hjkl
-- maps, so this re-applies after it and takes the keys over: wrapping with
-- tmux.nvim's move_* was not an option, because its cycle_navigation default
-- jumps to the opposite border window instead of leaving the edge to herdr.
-- Inside tmux, the edge still falls back to TmuxNavigate.
--
-- The herdr side (herdr config.toml) binds the same ctrl chords to the
-- vim-herdr-navigation plugin actions, which forward the key into Vim when the
-- pane's foreground process is vim.

local function herdr_focus(dir, pane)
	local herdr = vim.env.HERDR_BIN_PATH
	if herdr == nil or herdr == "" then
		herdr = "herdr"
	end
	vim.fn.system({ herdr, "pane", "focus", "--direction", dir, "--pane", pane })
end

local function nav(wincmd, dir)
	local prev = vim.api.nvim_get_current_win()
	vim.cmd("wincmd " .. wincmd)
	if vim.api.nvim_get_current_win() ~= prev then
		return -- moved inside Neovim
	end
	-- At an edge: cross into the surrounding multiplexer.
	local pane = vim.env.HERDR_PANE_ID
	if pane and pane ~= "" then
		herdr_focus(dir, pane)
		return
	end
	if vim.env.TMUX and vim.env.TMUX ~= "" then
		local tmux = { left = "Left", down = "Down", up = "Up", right = "Right" }
		pcall(vim.cmd, "TmuxNavigate" .. tmux[dir])
	end
end

local function apply()
	local map = function(lhs, wincmd, dir, desc)
		vim.keymap.set("n", lhs, function()
			nav(wincmd, dir)
		end, { silent = true, noremap = true, desc = desc })
	end
	map("<C-h>", "h", "left", "Navigate left (vim/herdr)")
	map("<C-j>", "j", "down", "Navigate down (vim/herdr)")
	map("<C-k>", "k", "up", "Navigate up (vim/herdr)")
	map("<C-l>", "l", "right", "Navigate right (vim/herdr)")
end

vim.api.nvim_create_autocmd("User", {
	pattern = "VeryLazy",
	once = true,
	callback = function()
		vim.schedule(apply)
	end,
})
