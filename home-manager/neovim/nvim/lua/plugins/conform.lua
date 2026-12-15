return {
  'stevearc/conform.nvim',
  event = { 'BufWritePre' },
  cmd = { 'ConformInfo' },
  keys = {
    {
      '<leader>fm',
      function()
        require('conform').format({ async = true, lsp_fallback = true })
      end,
      mode = 'n',
      desc = 'Conform: format (async)',
    },
  },
  opts = {
    notify_on_error = false,
    format_on_save = function(bufnr)
      -- Disable autoformat on certain filetypes
      local ignore_filetypes = { 'javascript', 'typescript', 'javascriptreact', 'typescriptreact', 'php', 'json', 'jinja' }
      if vim.tbl_contains(ignore_filetypes, vim.bo[bufnr].filetype) then
        return
      end
      -- Disable with a global or buffer-local variable
      if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
        return
      end
      -- Disable autoformat for files in a certain path
      local bufname = vim.fn.resolve(vim.api.nvim_buf_get_name(bufnr))
      if bufname:match('/node_modules/') then
        return
      end

      -- Only autoformat Nix files inside the dotfiles repo
      if vim.bo[bufnr].filetype == 'nix' then
        local dotfiles = vim.fn.expand('~/dotfiles')
        if bufname:sub(1, #dotfiles + 1) ~= dotfiles .. '/' then
          return
        end
      end

      return { timeout_ms = 500, lsp_fallback = true }
    end,
    formatters_by_ft = {
      lua = { 'stylua' },
      python = { 'ruff_organize_imports', 'ruff_format' },
      go = { 'goimports', 'gofumpt' },
      nix = { 'alejandra' },
      gleam = { 'gleam' },
      jinja = { 'djlint' },

      terraform = { 'terraform_fmt' },
      tf = { 'terraform_fmt' },
      ['terraform-vars'] = { 'terraform_fmt' },
      hcl = { 'terraform_fmt' },

      javascript = { 'prettierd', 'prettier', 'biome', stop_after_first = true },
      typescript = { 'prettierd', 'prettier', 'biome', stop_after_first = true },
      javascriptreact = { 'prettierd', 'prettier', 'biome', stop_after_first = true },
      typescriptreact = { 'prettierd', 'prettier', 'biome', stop_after_first = true },
      -- typescriptreact = { 'biome', 'eslint', 'prettierd', 'prettier', stop_after_first = true },
    },
    formatters = {
      gleam = {
        command = 'gleam',
        args = { 'format', '--stdin' },
        stdin = true,
      },
      ruff_format = {
        prepend_args = { '--line-length', '120' },
      },
      djlint = {
        prepend_args = { '--profile=jinja' },
      },
    },
  },
}
