local root = vim.fn.stdpath("data") .. "/lazy/"
-- Keep plugin clones on HTTPS even when Git rewrites https://github.com/ to SSH.
local github = "https://github.com:443/%s.git"

local function bootstrap(repo)
	local name = vim.fs.basename(repo)
	local path = root .. name
	if vim.uv.fs_stat(path) then
		return
	end
	local lock = vim.json.decode(table.concat(vim.fn.readfile(vim.fn.stdpath("config") .. "/lazy-lock.json"), "\n"))
	local commit = lock[name].commit
	local url = github:format(repo)
	local tmp = path .. ".tmp-" .. vim.fn.getpid()
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--no-checkout", url, tmp })
	if vim.v.shell_error == 0 then
		out = vim.fn.system({ "git", "-C", tmp, "checkout", "--detach", commit })
	end
	if vim.v.shell_error ~= 0 or vim.fn.rename(tmp, path) ~= 0 then
		vim.fn.delete(tmp, "rf")
		error("Failed to install " .. name .. " at " .. commit .. ": " .. out)
	end
end

-- Load LazyVim's specs before Lazy's first install pass. Otherwise that pass
-- rewrites the lockfile before the imported plugins have been discovered.
bootstrap("folke/lazy.nvim")
bootstrap("LazyVim/LazyVim")
vim.opt.rtp:prepend(root .. "lazy.nvim")

require("lazy").setup({
	git = { url_format = github },
	spec = {
		-- add LazyVim and import its plugins
		{ "LazyVim/LazyVim", import = "lazyvim.plugins" },
		-- import/override with your plugins
		{ import = "plugins" },
	},
	defaults = {
		-- By default, only LazyVim plugins will be lazy-loaded. Your custom plugins will load during startup.
		-- If you know what you're doing, you can set this to `true` to have all your custom plugins lazy-loaded by default.
		lazy = false,
		-- It's recommended to leave version=false for now, since a lot the plugin that support versioning,
		-- have outdated releases, which may break your Neovim install.
		version = false, -- always use the latest git commit
		-- version = "*", -- try installing the latest stable version for plugins that support semver
	},
	install = { colorscheme = { "eldritch", "habamax" } },
	checker = {
		enabled = true, -- check for plugin updates periodically
		notify = false, -- notify on update
	}, -- automatically check for plugin updates
	performance = {
		rtp = {
			-- disable some rtp plugins
			disabled_plugins = {
				"gzip",
				-- "matchit",
				-- "matchparen",
				-- "netrwPlugin",
				"tarPlugin",
				"tohtml",
				"tutor",
				"zipPlugin",
			},
		},
	},
})
