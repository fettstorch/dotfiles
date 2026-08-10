-- Bootstrap and configure lazy.nvim, the plugin manager.
--
-- On first launch this clones lazy.nvim into the data dir; afterwards it just
-- loads it. Plugins themselves live as one spec file per plugin under
-- lua/plugins/ and are picked up by the { import = "plugins" } line below.
--
-- Exact plugin versions are pinned in lazy-lock.json (committed to this repo);
-- run :Lazy sync to install/update and refresh that lockfile.

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { import = "plugins" }, -- load every file in lua/plugins/
  },
  -- If plugins are still installing at first launch, fall back to this theme.
  install = { colorscheme = { "catppuccin" } },
  -- Don't auto-check for updates; we update deliberately via :Lazy sync.
  checker = { enabled = false },
  change_detection = { notify = false },
})
