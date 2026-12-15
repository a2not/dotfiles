-- Jinja ships with a syntax file but no ftplugin, so commentstring and
-- iskeyword stay at their defaults.
vim.bo.commentstring = '{# %s #}'

-- `-` is common in filter/tag names (`my-filter`) and should behave word-like.
vim.opt_local.iskeyword:append('-')

local undo = 'setlocal commentstring< iskeyword<'
if vim.b.undo_ftplugin then
  vim.b.undo_ftplugin = vim.b.undo_ftplugin .. ' | ' .. undo
else
  vim.b.undo_ftplugin = undo
end
