-- nvim-lint: run each project's OWN CLI linter on save as diagnostics.
-- ESLint is handled by its LSP (see lsp.lua). A linter runs only when its config
-- exists in the project, via the project-local binary.

return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPost", "BufWritePost", "InsertLeave" },
  config = function()
    local lint = require("lint")
    local p = require("config.project")

    -- name = nvim-lint linter, bin = executable, config = files that enable it.
    local linters = {
      oxlint = { bin = "oxlint", config = { ".oxlintrc.json", "oxlint.json", ".oxlintrc" } },
      biomejs = { bin = "biome", config = { "biome.json", "biome.jsonc" } },
    }

    local web = {
      javascript = true, javascriptreact = true, typescript = true,
      typescriptreact = true, vue = true,
    }

    vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
      group = vim.api.nvim_create_augroup("nvim-lint", { clear = true }),
      callback = function(args)
        local buf = args.buf
        if not web[vim.bo[buf].filetype] or p.is_dependency(buf) then
          return
        end
        for name, spec in pairs(linters) do
          if p.config_present(buf, spec.config) then
            lint.linters[name].cmd = p.bin_for(buf, spec.bin)
            lint.try_lint(name)
          end
        end
      end,
    })
  end,
}
