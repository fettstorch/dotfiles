-- Helpers for running each project's OWN formatter/linter: resolve the
-- project-local binary (node_modules/.bin) and detect whether a tool's config
-- exists. This is what makes formatting/linting respect per-project tooling,
-- versions, and rulesets instead of any global install.

local M = {}
local uv = vim.uv or vim.loop

-- Nearest project-local binary above `dirname`, or nil.
local function nearest_bin(dirname, name)
  local nm = vim.fs.find("node_modules", { path = dirname, upward = true, type = "directory" })[1]
  if nm then
    local bin = nm .. "/.bin/" .. name
    if uv.fs_stat(bin) then
      return bin
    end
  end
  return nil
end

-- conform `command`: project-local binary if present, else bare name (PATH).
function M.local_bin(name)
  return function(_, ctx)
    return nearest_bin(ctx.dirname, name) or name
  end
end

-- conform `condition`: true when one of `files` exists at/above the buffer.
function M.has_config(files)
  return function(_, ctx)
    return vim.fs.find(files, { path = ctx.dirname, upward = true })[1] ~= nil
  end
end

-- Plain variants for nvim-lint (no conform ctx).
function M.bin_for(bufnr, name)
  local dir = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":h")
  return nearest_bin(dir, name) or name
end

function M.config_present(bufnr, files)
  local dir = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":h")
  return vim.fs.find(files, { path = dir, upward = true })[1] ~= nil
end

return M
