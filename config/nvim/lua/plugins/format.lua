-- conform.nvim: format on save with each project's OWN formatter.
--
-- Per web filetype it tries oxfmt -> prettier and runs the FIRST whose config
-- exists in the project (stop_after_first), via the project-local binary.
-- (biome formats via the fix-on-save hook in lua/config/fixonsave.lua.)
-- lsp_format = "never" + config-gated conditions mean a project with no
-- formatter config is never reformatted.

return {
  "stevearc/conform.nvim",
  event = { "BufWritePre" },
  cmd = { "ConformInfo" },
  opts = function()
    local p = require("config.project")
    local web = {
      "javascript", "javascriptreact", "typescript", "typescriptreact", "vue",
      "json", "jsonc", "css", "scss", "less", "html", "yaml", "markdown", "graphql",
    }
    local formatters_by_ft = {}
    for _, ft in ipairs(web) do
      formatters_by_ft[ft] = { "oxfmt", "prettier", stop_after_first = true }
    end

    return {
      formatters_by_ft = formatters_by_ft,
      -- Only conform formatters run (no LSP-format fallback), and never inside
      -- node_modules -> projects without a matching config are left untouched.
      format_on_save = function(bufnr)
        if p.is_dependency(bufnr) then
          return
        end
        return { timeout_ms = 3000, lsp_format = "never" }
      end,
      formatters = {
        prettier = {
          command = p.local_bin("prettier"),
          condition = p.has_config({
            ".prettierrc", ".prettierrc.json", ".prettierrc.yaml", ".prettierrc.yml",
            ".prettierrc.js", ".prettierrc.cjs", ".prettierrc.mjs",
            "prettier.config.js", "prettier.config.cjs", "prettier.config.mjs",
          }),
        },
        oxfmt = {
          command = p.local_bin("oxfmt"),
          args = { "--stdin-filepath", "$FILENAME" },
          stdin = true,
          condition = p.has_config({ ".oxfmtrc.json", "oxfmt.json" }),
        },
      },
    }
  end,
}
