-- You can add your own plugins here or in other files in this directory!
--  I promise not to create any merge conflicts in this directory :)
--
-- See the kickstart.nvim README for more information

---@module 'lazy'
---@type LazySpec
return {
  -- 1. Catppuccin Theme: installed, only loaded when you run `:colorscheme catppuccin`
  {
    'catppuccin/nvim',
    name = 'catppuccin',
    lazy = true,
  },

  -- 2. OneDark Theme (Installed AND set to launch by default)
  {
    'navarasu/onedark.nvim',
    name = 'onedark',
    priority = 1000,
    config = function()
      require('onedark').setup {
        style = 'dark', -- You can change this to 'dark', 'cool', 'deep', etc.
        -- Readability: comments use onedark's own light grey (contrast 4.1:1 instead of 2.3:1)
        highlights = {
          Comment = { fg = '$light_grey', fmt = 'italic' },
          SpecialComment = { fg = '$light_grey', fmt = 'italic' },
          ['@comment'] = { fg = '$light_grey', fmt = 'italic' },
          ['@comment.documentation'] = { fg = '$light_grey', fmt = 'italic' }, -- Rust ///, doc comments
          ['@lsp.type.comment'] = { fg = '$light_grey', fmt = 'italic' }, -- comments coloured by rust-analyzer
        },
        -- Diagnostic messages in full colour instead of darkened (they were 1.9:1, hard to read)
        diagnostics = { darker = false },
      }
      require('onedark').load() -- This activates OneDark when Neovim opens
    end,
  },

  -- Show colors (#ff8800) as colored backgrounds. Color *names* are off so that words
  -- like "red" or "blue" in code and comments are not highlighted.
  {
    'NvChad/nvim-colorizer.lua',
    event = { 'BufReadPre', 'BufNewFile' },
    opts = {
      options = { parsers = { names = { enable = false } } },
    },
  },

  -- Start screen with recent files when you run `nvim` without arguments
  {
    'goolord/alpha-nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function() require('alpha').setup(require('alpha.themes.startify').config) end,
  },

  -- Jump anywhere on screen: press `s` then 2 characters
  {
    'folke/flash.nvim',
    event = 'VeryLazy',
    ---@type Flash.Config
    opts = {},
    -- stylua: ignore
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
      { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
      { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
    },
  },

  -- Floating terminal (Ctrl + \): provided by snacks.nvim, see snacks.lua

  -- Markdown live in-editor rendering
  {
    'MeanderingProgrammer/render-markdown.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
    ---@module 'render-markdown'
    ---@type render.md.UserConfig
    opts = {},
    ft = { 'markdown' },
    keys = {
      { '<leader>mr', '<cmd>RenderMarkdown toggle<cr>', desc = 'Markdown: Toggle Render' },
    },
  },
}
