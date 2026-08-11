-- Treesitter: parses code into a syntax tree for accurate, structural
-- highlighting (far better than Vim's regex `syntax`).
--
-- We track the `main` branch because it's the one compatible with Neovim 0.12;
-- the old `master` branch crashes on 0.12 (its query-directive handlers use
-- node APIs that changed). The main branch has a smaller API:
--   * install() builds parsers via the `tree-sitter` CLI (added in flake.nix)
--   * highlighting is turned on per-buffer via core's vim.treesitter.start()
--   * it does NOT ship an indent module (we rely on autoindent/smartindent
--     plus the formatter added later)

local parsers = {
  -- your languages
  "typescript",
  "tsx",
  "javascript",
  "vue",
  "svelte",
  "nix",
  "lua",
  "kotlin",
  "markdown",
  "markdown_inline",
  -- common companions
  "bash",
  "json", -- jsonc files use this parser too; there is no separate jsonc parser
  "yaml",
  "toml",
  "vim",
  "vimdoc",
  "query",
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate", -- recompile installed parsers on plugin update
  config = function()
    require("nvim-treesitter").install(parsers)

    -- Turn on Treesitter highlighting for any buffer whose parser is installed.
    -- pcall guards filetypes that have no parser (yet) instead of erroring.
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("treesitter-highlight", { clear = true }),
      callback = function(ev)
        pcall(vim.treesitter.start, ev.buf)
      end,
    })
  end,
}
