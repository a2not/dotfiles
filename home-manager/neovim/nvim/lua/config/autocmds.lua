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

-- Playbooks can live anywhere (`deploy.yml`, `site.yml`, ...). Spot the
-- canonical `- hosts:` play list and reuse the Ansible filetype there too.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('AnsibleFiletype', { clear = true }),
  pattern = 'yaml',
  callback = function(args)
    for _, line in ipairs(vim.api.nvim_buf_get_lines(args.buf, 0, 30, false)) do
      if line:match('^%-%s+hosts:') then
        vim.bo[args.buf].filetype = 'yaml.ansible'
        return
      end
    end
  end,
  desc = 'Use yaml.ansible for Ansible playbooks',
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
