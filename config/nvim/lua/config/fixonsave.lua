-- Auto-fix on save with each project's OWN tool. These fixers modify files in
-- place, so (unlike conform's stdin formatters) they must run on the REAL file
-- for the tool to discover the project config. We run them after write, then
-- reload the buffer. Each runs only when its config exists, via the local binary.
--   oxlint --fix        apply safe lint fixes
--   biome check --write  format + apply safe lint fixes

local p = require("config.project")
local uv = vim.uv or vim.loop

local web = {
  javascript = true, javascriptreact = true, typescript = true,
  typescriptreact = true, vue = true, json = true, jsonc = true,
}

local fixers = {
  { bin = "oxlint", config = { ".oxlintrc.json", "oxlint.json", ".oxlintrc" }, args = function(f) return { "--fix", f } end },
  { bin = "biome", config = { "biome.json", "biome.jsonc" }, args = function(f) return { "check", "--write", f } end },
}

vim.api.nvim_create_autocmd("BufWritePost", {
  group = vim.api.nvim_create_augroup("fix-on-save", { clear = true }),
  callback = function(ev)
    local buf = ev.buf
    if not web[vim.bo[buf].filetype] or p.is_dependency(buf) then
      return
    end
    local file = vim.api.nvim_buf_get_name(buf)
    if file == "" or not uv.fs_stat(file) then
      return
    end
    local cwd = vim.fn.fnamemodify(file, ":h")
    local ran = false
    for _, fx in ipairs(fixers) do
      if p.config_present(buf, fx.config) then
        local argv = { p.bin_for(buf, fx.bin) }
        vim.list_extend(argv, fx.args(file))
        vim.system(argv, { cwd = cwd }):wait() -- fast tools; run synchronously
        ran = true
      end
    end
    -- Reload from disk only if the user hasn't started editing since the save.
    if ran and not vim.bo[buf].modified then
      vim.cmd("silent! checktime " .. buf)
    end
  end,
})
