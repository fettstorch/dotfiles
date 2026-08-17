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

    -- Vue (Volar hybrid mode): ts_ls also handles .vue files and loads
    -- @vue/typescript-plugin so it and vue_ls cooperate instead of clashing.
    -- The Nix package ships the plugin as a pnpm workspace package with no
    -- node_modules/@vue/typescript-plugin, so tsserver can't resolve it
    -- directly. Symlink it into the cache dir where node resolution works, and
    -- hand that dir to ts_ls as the plugin `location`.
    local function vue_ts_plugin_location()
      local exe = vim.fn.exepath("vue-language-server")
      if exe == "" then return nil end
      local uv = vim.uv or vim.loop
      local store = vim.fn.resolve(exe):gsub("/bin/vue%-language%-server$", "")
      local src = store .. "/lib/language-tools/packages/typescript-plugin"
      if not uv.fs_stat(src) then return nil end
      local loc = vim.fn.stdpath("cache") .. "/vue-ts-plugin"
      vim.fn.mkdir(loc .. "/node_modules/@vue", "p")
      local link = loc .. "/node_modules/@vue/typescript-plugin"
      vim.fn.delete(link) -- refresh in case the store path changed
      uv.fs_symlink(src, link)
      return loc
    end

    local servers = { "ts_ls", "nixd", "lua_ls", "marksman", "kotlin_language_server", "svelte", "bashls", "eslint" }
    local vue_plugin = vue_ts_plugin_location()
    if vue_plugin then
      vim.lsp.config("ts_ls", {
        filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
        init_options = {
          plugins = {
            { name = "@vue/typescript-plugin", location = vue_plugin, languages = { "vue" } },
          },
        },
      })
      table.insert(servers, "vue_ls")
    end

    -- ESLint's default config attaches on any lockfile/.git, which would start
    -- it in non-ESLint (e.g. oxc) projects. Restrict it to projects that
    -- actually have an ESLint config, and fix on save.
    vim.lsp.config("eslint", {
      root_dir = function(bufnr, on_dir)
        local root = vim.fs.root(bufnr, {
          ".eslintrc", ".eslintrc.js", ".eslintrc.cjs", ".eslintrc.yaml",
          ".eslintrc.yml", ".eslintrc.json", "eslint.config.js",
          "eslint.config.mjs", "eslint.config.cjs", "eslint.config.ts",
        })
        if root then
          on_dir(root) -- omit -> server never starts for this buffer
        end
      end,
    })
    vim.api.nvim_create_autocmd("BufWritePre", {
      group = vim.api.nvim_create_augroup("eslint-fix", { clear = true }),
      callback = function(ev)
        if #vim.lsp.get_clients({ bufnr = ev.buf, name = "eslint" }) > 0 then
          vim.cmd("LspEslintFixAll")
        end
      end,
    })

    -- Turn the servers on. Names match nvim-lspconfig's config names.
    vim.lsp.enable(servers)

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

        -- cmd+b, Cursor-style: on a usage jump to the definition; when already
        -- on the definition, show usages (references) instead.
        local function definition_or_references()
          local buf = vim.api.nvim_get_current_buf()
          local client = vim.lsp.get_clients({ bufnr = buf, method = "textDocument/definition" })[1]
          if not client then return end
          local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
          local results = vim.lsp.buf_request_sync(buf, "textDocument/definition", params, 1500)
          local cur_line = vim.api.nvim_win_get_cursor(0)[1] - 1
          local cur_uri = vim.uri_from_bufnr(buf)
          local at_definition = false
          for _, r in pairs(results or {}) do
            local result = r.result
            if result then
              local locs = (result.uri or result.targetUri) and { result } or result
              for _, loc in ipairs(locs) do
                local uri = loc.uri or loc.targetUri
                local range = loc.range or loc.targetSelectionRange or loc.targetRange
                if uri == cur_uri and range and range.start.line == cur_line then
                  at_definition = true
                end
              end
            end
          end
          if at_definition then
            if not pcall(function() require("telescope.builtin").lsp_references({ bufnr = buf }) end) then
              vim.lsp.buf.references()
            end
          else
            vim.lsp.buf.definition()
          end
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
        map({ "n", "i" }, "<D-b>", definition_or_references, "Definition, or references if on it (cmd+b)")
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
