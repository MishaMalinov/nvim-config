-- lsp config
return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
    },
    lazy = false,
    config = function()
      require("mason").setup()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "intelephense",
          "ts_ls",
          "vue_ls",
          "eslint",
          "lua_ls",
        },
        automatic_installation = true,
      })
      local capabilities = require("blink.cmp").get_lsp_capabilities()
      -- ── Shared on_attach via LspAttach autocmd ─────────────────────────
      -- Nvim 0.11 already provides these built-in LSP keymaps:
      --   K       → hover           grn → rename         gra → code_action
      --   grr     → references      gri → implementation  gO  → document_symbol
      --   <C-s>   → signature_help (insert mode)
      --   [d / ]d → diagnostic jump
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
        callback = function(ev)
          local map  = vim.keymap.set
          local opts = { buffer = ev.buf, silent = true }

          -- Go-to (not covered by 0.11 defaults)
          map("n", "gd", vim.lsp.buf.definition, vim.tbl_extend("force", opts, { desc = "Go to definition" }))
          map("n", "gD", vim.lsp.buf.declaration, vim.tbl_extend("force", opts, { desc = "Go to declaration" }))
          map("n", "gy", vim.lsp.buf.type_definition, vim.tbl_extend("force", opts, { desc = "Go to type definition" }))

          -- Format is handled by conform.nvim (<leader>F), not LSP directly

          -- Diagnostic float (<leader>e, because ]d auto-opens float via jump config)
          map("n", "<leader>e", vim.diagnostic.open_float, vim.tbl_extend("force", opts, { desc = "Diagnostic float" }))
        end,
      })

      -- ── Extend server configs via vim.lsp.config() ─────────────────────
      -- nvim-lspconfig's lsp/intelephense.lua already sets cmd/root_dir.
      -- We only override / extend what we need.
      -- PHP / Laravel
      vim.lsp.config("intelephense", {
        capabilities = capabilities,
        settings = {
          intelephense = {
            stubs = {
              "bcmath", "bz2", "calendar", "Core", "curl", "date", "dba", "dom",
              "enchant", "fileinfo", "filter", "ftp", "gd", "gettext", "hash",
              "iconv", "imap", "intl", "json", "ldap", "libxml", "mbstring",
              "mcrypt", "mysql", "mysqli", "password", "pcntl", "pcre", "PDO",
              "pdo_mysql", "Reflection", "session", "SimpleXML", "soap",
              "sockets", "sodium", "SPL", "standard", "superglobals",
              "tokenizer", "xml", "xdebug", "xmlreader", "xmlwriter", "yaml",
              "zip", "zlib", "wordpress", "laravel",
            },
            environment = { phpVersion = "8.2" },
          },
        },
        filetypes = {
          "php",
          "blade"
        }
      })

      local vue_language_server = vim.fn.expand(
        "~/.local/share/nvim/mason/packages/vue-language-server/node_modules/@vue/language-server")
      -- TypeScript / JavaScript
      -- "vue" is added to filetypes so ts_ls attaches to .vue buffers.
      -- vue_ls needs ts_ls present on the same buffer to forward TS requests to it.
      vim.lsp.config("ts_ls", {
        capabilities = capabilities,
        init_options = {
          plugins = {
            {
              name = "@vue/typescript-plugin",
              location = vue_language_server,
              languages = { "vue" },
            }
          }
        },
        filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact", "vue" }
      })

      -- Vue (vue_ls — hybrid mode: ts_ls handles the script block via @vue/typescript-plugin)
      vim.lsp.config("vue_ls", {
        capabilities = capabilities,
      })

      -- eslint: linting only. The upstream lsp/eslint.lua on_attach already
      -- registers the :LspEslintFixAll command per-buffer if you need it manually.
      -- Formatting on save is handled entirely by conform.nvim + prettierd.
      vim.lsp.config("eslint", {
        capabilities = capabilities,
        settings = {
          workingDirectory = { mode = "auto" },
        },
      })

      -- ── Enable all servers ──────────────────────────────────────────────
      vim.lsp.enable({ "intelephense", "ts_ls", "vue_ls", "lua_ls", "eslint" })

      -- ── Diagnostics ─────────────────────────────────────────────────────
      -- virtual_text is OFF by default in Nvim 0.11 — re-enable explicitly.
      -- vim.diagnostic.config({
      --   virtual_text     = { prefix = "●" },
      --   virtual_lines    = false, -- set true for below-line multi-line view
      --   severity_sort    = true,
      --   underline        = true,
      --   update_in_insert = false,
      --   float            = {
      --     border = "rounded",
      --     source = true,
      --   },
      --   jump             = { float = true }, -- auto-open float on ]d / [d
      --   signs            = {
      --     text = {
      --       [vim.diagnostic.severity.ERROR] = " ",
      --       [vim.diagnostic.severity.WARN]  = " ",
      --       [vim.diagnostic.severity.HINT]  = "󰠠 ",
      --       [vim.diagnostic.severity.INFO]  = " ",
      --     },
      --   },
      -- })
    end,
  },
}
