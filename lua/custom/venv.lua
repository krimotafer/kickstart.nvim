-- [[ Python virtualenv auto-activation ]]
--
-- When Neovim starts inside a project that has a `.venv` (uv, python -m venv) or `venv`
-- folder, activate it exactly like `source .venv/bin/activate` would:
--   VIRTUAL_ENV is set and .venv/bin is put first in PATH.
-- So language servers (pyright, ruff), `:!python`, the built-in terminal, pytest...
-- all see the project's packages without activating the venv before launching nvim.
--
-- - The folder is searched from the current directory upwards (works from `src/` too),
--   never above $HOME.
-- - A venv you activated yourself in the shell before starting nvim always wins.
-- - `:cd` to another project switches to that project's venv.
-- - `:Venv` shows which virtualenv is active.

local names = { '.venv', 'venv' }
local active = nil -- venv activated by this module (nil when none, or when the shell activated one)

local function find_venv(dir)
  local found = vim.fs.find(names, {
    path = dir,
    upward = true,
    type = 'directory',
    stop = vim.uv.os_homedir(),
    limit = math.huge, -- nearest first; skip folders named venv that are not virtualenvs
  })
  for _, venv in ipairs(found) do
    if vim.fn.executable(venv .. '/bin/python') == 1 then return venv end
  end
end

local function deactivate()
  if not active then return end
  local bin = active .. '/bin'
  local kept = vim.tbl_filter(function(p) return p ~= bin end, vim.split(vim.env.PATH or '', ':', { plain = true }))
  vim.env.PATH = table.concat(kept, ':')
  vim.env.VIRTUAL_ENV = nil
  active = nil
end

local function activate(venv)
  if venv == active then return end
  deactivate()
  vim.env.VIRTUAL_ENV = venv
  vim.env.PATH = venv .. '/bin:' .. (vim.env.PATH or '')
  vim.env.PYTHONHOME = nil
  active = venv
end

local function update(dir)
  -- respect a venv activated in the shell before nvim was started
  if vim.env.VIRTUAL_ENV and vim.env.VIRTUAL_ENV ~= active then return end
  local venv = find_venv(dir)
  if venv then
    activate(venv)
  else
    deactivate()
  end
end

-- At startup: the current directory, or else the folder of the first file given
-- on the command line (`nvim ~/projects/foo/main.py` from anywhere).
-- This runs while init.lua is loading, i.e. before any file or language server is opened.
update(vim.fn.getcwd())
if not vim.env.VIRTUAL_ENV and vim.fn.argc() > 0 then
  local arg = vim.fn.fnamemodify(vim.fn.argv(0), ':p')
  update(vim.fn.isdirectory(arg) == 1 and arg or vim.fs.dirname(arg))
end

vim.api.nvim_create_autocmd('DirChanged', {
  desc = 'Activate the Python virtualenv of the new directory',
  group = vim.api.nvim_create_augroup('custom-venv', { clear = true }),
  callback = function() update(vim.fn.getcwd()) end,
})

vim.api.nvim_create_user_command('Venv', function()
  local venv = vim.env.VIRTUAL_ENV
  if not venv then
    vim.notify 'No Python virtualenv active'
  else
    local how = venv == active and 'auto-activated' or 'activated in the shell'
    vim.notify(('Python virtualenv: %s (%s)\npython: %s'):format(venv, how, vim.fn.exepath 'python'))
  end
end, { desc = 'Show the active Python virtualenv' })
