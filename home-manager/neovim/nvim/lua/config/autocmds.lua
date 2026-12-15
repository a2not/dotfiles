-- Neovim only maps *.jinja to the jinja filetype. Cover the other common
-- Jinja template extensions (Ansible, SaltStack, dbt, generic .j2).
vim.filetype.add({
  extension = {
    j2 = 'jinja',
    jinja2 = 'jinja',
    j2c = 'jinja',
    salt = 'jinja',
  },
  -- Ansible files are YAML plus Jinja. The compound `yaml.ansible` filetype is
  -- what ansible-language-server attaches to.
  pattern = {
    -- Lua patterns have no alternation, so one entry per role directory.
    ['.*/roles/[^/]+/tasks/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/roles/[^/]+/handlers/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/roles/[^/]+/defaults/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/roles/[^/]+/vars/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/roles/[^/]+/meta/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/group_vars/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/host_vars/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/playbooks?/.*%.ya?ml'] = 'yaml.ansible',
    ['.*%.ansible%.ya?ml'] = 'yaml.ansible',
  },
})

vim.api.nvim_create_autocmd({ 'TextYankPost' }, {
  group = vim.api.nvim_create_augroup('HighlightYank', { clear = true }),
  callback = function()
    vim.highlight.on_yank({
      higroup = 'IncSearch',
      timeout = 100,
    })
  end,
  desc = 'Highlight Yanked code range',
})

-- vim.api.nvim_create_autocmd(
--   { 'BufWritePost' },
--   {
--     group = vim.api.nvim_create_augroup('ProtobufFormat', { clear = true }),
--     command = 'silent! !clang-format -i <afile>',
--     pattern = '*.proto',
--     desc = 'FormatOnSave .proto file with clang-format',
--   }
-- )
