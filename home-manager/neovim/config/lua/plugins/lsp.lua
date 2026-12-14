require("lz.n").load({
  {
    "nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    after = function()
      vim.diagnostic.config({
        severity_sort = true,
        virtual_text = { source = "if_many" },
        float = { border = "rounded", source = "if_many" },
      })

      -- No require("lspconfig"): vim.lsp.enable reads lsp/<name>.lua off the runtimepath.
      vim.lsp.config("*", {
        on_attach = function(client, bufnr)
          if client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
          end
        end,
      })

      vim.lsp.config("nixd", {
        settings = {
          nixd = {
            options = {
              ["home-manager"] = {
                expr = '(builtins.getFlake (builtins.toString ./.)).homeConfigurations."earlgray".options',
              },
            },
          },
        },
      })

      vim.lsp.config("yamlls", {
        settings = {
          yaml = {
            schemaStore = { enable = false, url = "" },
            schemas = require("schemastore").yaml.schemas(),
          },
        },
      })

      vim.lsp.enable({
        "biome",
        "cssls",
        "docker_language_server",
        "gopls",
        "html",
        "lua_ls",
        "markdown_oxide",
        "nixd",
        "sqruff",
        "tailwindcss",
        "taplo",
        "terraformls",
        "ts_ls",
        "yamlls",
      })
    end,
  },
  {
    "rustaceanvim",
    ft = "rust",
  },
})
