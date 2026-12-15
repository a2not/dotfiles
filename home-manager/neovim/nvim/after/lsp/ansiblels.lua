---@type vim.lsp.Config
return {
  settings = {
    ansible = {
      -- nixpkgs ships `python3`, not `python`.
      python = { interpreterPath = 'python3' },
      ansible = { path = 'ansible' },
      executionEnvironment = { enabled = false },
      validation = {
        enabled = true,
        lint = { enabled = true, path = 'ansible-lint' },
      },
    },
  },
}
