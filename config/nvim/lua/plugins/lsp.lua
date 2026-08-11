-- LSP: the semantic layer. Language servers understand your whole project
-- (types, definitions, references, real errors) where Treesitter only sees one
-- file's grammar.
--
-- The servers themselves are installed via Nix (see flake.nix), so this file
-- only *configures and enables* them. nvim-lspconfig ships the per-server
-- defaults (command, filetypes, root markers); Neovim 0.11+ turns them on with
-- vim.lsp.enable().

return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    -- How diagnostics look.
    vim.diagnostic.config({
      virtual_text = true, -- show the message inline at end of line
      severity_sort = true, -- errors above warnings in the sign column
      float = { border = "rounded" },
    })

    -- Advertise blink.cmp's richer completion capabilities to every server, so
    -- they return full completion/snippet/resolve info. Merged into per-server
    -- configs below via the "*" wildcard.
    vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

    -- Per-server overrides. lua_ls needs to know `vim` is a real global so it
    -- stops flagging it as undefined while we edit this config.
    vim.lsp.config("lua_ls", {
      settings = {
        Lua = {
          diagnostics = { globals = { "vim" } },
        },
      },
    })

    -- Turn the servers on. Names match nvim-lspconfig's config names.
    vim.lsp.enable({
      "ts_ls", -- typescript-language-server (TS/JS)
      "nixd", -- Nix
      "lua_ls", -- lua-language-server
      "marksman", -- Markdown
      "kotlin_language_server", -- Kotlin
    })

    -- Buffer-local keymaps, set only once a server actually attaches.
    -- (Telescope will later upgrade references/definitions/symbols to its
    -- nicer picker UI; these native ones are the baseline.)
    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
      callback = function(ev)
        local function map(mode, keys, fn, desc)
          vim.keymap.set(mode, keys, fn, { buffer = ev.buf, desc = "LSP: " .. desc })
        end

        -- Definition in a vertical split (Cursor: cmd+shift+b / revealDefinitionAside).
        local function definition_split()
          vim.cmd("vsplit")
          vim.lsp.buf.definition()
        end

        -- Vim-native defaults.
        map("n", "gd", vim.lsp.buf.definition, "Go to definition")
        map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
        map("n", "gr", vim.lsp.buf.references, "References")
        map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
        map("n", "K", vim.lsp.buf.hover, "Hover documentation")
        map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
        map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
        map("n", "<leader>e", vim.diagnostic.open_float, "Line diagnostics")

        -- Cursor F-key habits.
        map({ "n", "v" }, "<F6>", vim.lsp.buf.code_action, "Code action (f6)")
        map("n", "<S-F6>", vim.lsp.buf.rename, "Rename symbol (shift+f6)")

        -- Cursor Cmd habits, bridged from Ghostty (see config/ghostty/config).
        map({ "n", "i" }, "<D-b>", vim.lsp.buf.definition, "Go to definition (cmd+b)")
        map({ "n", "i" }, "<D-B>", definition_split, "Definition in split (cmd+shift+b)")
        map({ "n", "i" }, "<M-D-b>", vim.lsp.buf.implementation, "Go to implementation (alt+cmd+b)")

        -- Highlight every use of the symbol under the cursor while it rests there
        -- (LSP documentHighlight). Only if the server supports it.
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client:supports_method("textDocument/documentHighlight") then
          local aug = vim.api.nvim_create_augroup("lsp-doc-highlight", { clear = false })
          vim.api.nvim_clear_autocmds({ group = aug, buffer = ev.buf })
          vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
            group = aug,
            buffer = ev.buf,
            callback = vim.lsp.buf.document_highlight,
          })
          vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
            group = aug,
            buffer = ev.buf,
            callback = vim.lsp.buf.clear_references,
          })
        end
      end,
    })
  end,
}
