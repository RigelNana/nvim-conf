
vim.g.no_man_maps = 1
vim.g.no_plugin_maps = 1
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("config.keymap")
require("config.lazy")
require("config.autocmds")
