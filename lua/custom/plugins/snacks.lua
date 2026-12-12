-- [[ Fuzzy finder + file explorer + floating terminal: snacks.nvim ]]
-- https://github.com/folke/snacks.nvim
--
-- Replaces Telescope (+ fzf-native, ui-select), Neo-tree (+ nui) and toggleterm: they used
-- plenary.nvim (archived) or vim.F.if_nil (toggleterm, unmaintained), which break with
-- Neovim 0.15. One maintained plugin, and no `make` build step on a new machine.
-- Only the picker, explorer and terminal modules are used.
-- System tools: ripgrep (grep pickers) and fd (search inside the explorer; also faster file
-- search). On Fedora: sudo dnf install ripgrep fd-find
--
-- Same keys as before: <leader>s… searches, <leader><leader> buffers, \ file explorer,
-- Ctrl+\ terminal (2 Ctrl+\ opens a second one).
-- Inside a picker: type to filter, <C-j>/<C-k> move, <CR> open, <C-v>/<C-s> open in a split,
-- <Esc> close, `?` (in normal mode) shows every key.
-- In the explorer: a add, d delete (to the trash), r rename, c copy, m move, H hidden files.

local function pick(source, opts)
  return function() require('snacks').picker.pick(source, opts) end
end

local function terminal()
  require('snacks').terminal.toggle(nil, {
    win = { position = 'float', border = 'rounded', width = 0.8, height = 0.8, backdrop = false },
  })
end

---@module 'lazy'
---@type LazySpec
return {
  'folke/snacks.nvim',
  priority = 1000,
  lazy = false, -- `nvim .` must open the explorer at startup
  dependencies = { { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font } },
  ---@module 'snacks'
  ---@type snacks.Config
  opts = {
    explorer = { replace_netrw = true }, -- `nvim <folder>` opens the explorer
    picker = {
      sources = {
        -- Also find dotfiles (.github/, .env, .gitignore...), never .git/.
        -- Git-ignored files (.venv, target/, node_modules...) stay hidden: H / I toggle them.
        files = { hidden = true },
        explorer = {
          hidden = true,
          exclude = { '.git' },
          -- floating window with a preview, closed when a file is opened
          layout = { preset = 'default', preview = true },
          auto_close = true,
          jump = { close = true },
        },
      },
    },
  },
  keys = {
    { '<leader>sh', pick 'help', desc = '[S]earch [H]elp' },
    { '<leader>sk', pick 'keymaps', desc = '[S]earch [K]eymaps' },
    { '<leader>sf', pick 'files', desc = '[S]earch [F]iles' },
    { '<leader>ss', pick 'pickers', desc = '[S]earch [S]elect picker' },
    { '<leader>sw', pick 'grep_word', desc = '[S]earch current [W]ord', mode = { 'n', 'x' } },
    { '<leader>sg', pick 'grep', desc = '[S]earch by [G]rep' },
    { '<leader>sd', pick 'diagnostics', desc = '[S]earch [D]iagnostics' },
    { '<leader>sr', pick 'resume', desc = '[S]earch [R]esume' },
    { '<leader>s.', pick 'recent', desc = '[S]earch Recent Files ("." for repeat)' },
    { '<leader>sc', pick 'commands', desc = '[S]earch [C]ommands' },
    { '<leader>st', pick 'todo_comments', desc = '[S]earch [T]ODO/FIXME/NOTE comments' },
    { '<leader>s/', pick 'grep_buffers', desc = '[S]earch [/] in Open Files' },
    { '<leader>sn', pick('files', { cwd = vim.fn.stdpath 'config' }), desc = '[S]earch [N]eovim files' },
    { '<leader>/', pick 'lines', desc = '[/] Fuzzily search in current buffer' },
    { '<leader><leader>', pick 'buffers', desc = '[ ] Find existing buffers' },
    { '\\', function() require('snacks').explorer() end, desc = 'File explorer (toggle)' },
    { '<c-\\>', terminal, mode = { 'n', 'i', 't' }, desc = 'Terminal (toggle)' },
  },
  config = function(_, opts)
    require('snacks').setup(opts)

    -- LSP pickers, set when a language server attaches to a buffer
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('snacks-lsp-attach', { clear = true }),
      callback = function(event)
        local map = function(keys, source, desc) vim.keymap.set('n', keys, pick(source), { buffer = event.buf, desc = desc }) end
        map('grr', 'lsp_references', '[G]oto [R]eferences')
        map('gri', 'lsp_implementations', '[G]oto [I]mplementation')
        map('grd', 'lsp_definitions', '[G]oto [D]efinition') -- jump back with <C-t> or <C-o>
        map('grt', 'lsp_type_definitions', '[G]oto [T]ype Definition')
        map('gO', 'lsp_symbols', 'Open Document Symbols')
        map('gW', 'lsp_workspace_symbols', 'Open Workspace Symbols')
      end,
    })
  end,
}
