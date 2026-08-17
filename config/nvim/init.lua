-- Entry point for Neovim configuration.
--
-- Keep this file tiny: it only sets the leader keys (which MUST be set before
-- any mappings load) and then pulls in the modules under lua/config/.
-- New capabilities get their own module and a require() line here.

-- Comma is the leader (matches the Cursor vim-mode leader). Must be set before
-- keymaps load. Bare `,` (repeat f/t backwards) still works after a short delay.
vim.g.mapleader = ","
vim.g.maplocalleader = ","

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.audio")
require("config.fixonsave")
require("config.transparency")
require("config.lazy")
