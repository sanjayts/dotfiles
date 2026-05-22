-- Disable yaml-language-server's built-in formatter at the source. The lang.yaml
-- LazyVim extra adds yamlls to nvim-lspconfig with formatting enabled, which
-- is what conform falls back to (since prettier isn't installed). Setting
-- yaml.format.enable = false makes the server itself stop advertising the
-- formatting capability -- no LspAttach race, no conform cache issues.
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        yamlls = {
          settings = {
            yaml = {
              format = {
                enable = false,
              },
            },
          },
        },
      },
    },
  },
}
