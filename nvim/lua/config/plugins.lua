return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    dependencies = {
      "windwp/nvim-ts-autotag",
    },
    config = function()
      local ok, treesitter = pcall(require, "nvim-treesitter")
      if not ok then
        vim.notify("nvim-treesitter failed to load", vim.log.levels.ERROR)
        return
      end

      treesitter.setup()

      local parsers = {
        "css", "html", "java", "javascript", "json", "lua", "php",
        "python", "svelte", "tsx", "typescript", "vue", "xml", "c", "cpp",
      }

      if treesitter.install then
        treesitter.install(parsers)
      else
        vim.notify("Run :TSUpdate and restart Neovim", vim.log.levels.WARN)
      end

      local treesitter_group = vim.api.nvim_create_augroup("TreesitterFtSetup", {
        clear = true,
      })

      vim.api.nvim_create_autocmd("FileType", {
        group = treesitter_group,
        pattern = parsers,
        callback = function(args)
          local started = pcall(vim.treesitter.start, args.buf)
          if started then
            vim.bo[args.buf].indentexpr =
            "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })

      require("nvim-ts-autotag").setup({
        opts = {
          enable_close = true,
          enable_rename = true,
          enable_close_on_slash = false,
        },
      })
    end,
  },

  {
    "andymass/vim-matchup",
    event = "BufReadPost",
  },

  {
    "oxidescheme/nvim",
    name = "oxide",
    lazy = false,
    priority = 1000,
    config = function()
      local function syntax_colors()
        local set = vim.api.nvim_set_hl

        -- variables
        set(0, "@variable", { fg = "#f9e2af" })
        set(0, "@variable.parameter", { fg = "#fab387" })
        set(0, "@variable.member", { fg = "#89dceb" })
        set(0, "@variable.builtin", { fg = "#94e2d5", bold = true })

        -- LSP semantic tokens (override treesitter in Java/TS)
        set(0, "@lsp.type.variable", { fg = "#f9e2af" })
        set(0, "@lsp.type.parameter", { fg = "#fab387" })
        set(0, "@lsp.type.property", { fg = "#89dceb" })
        set(0, "@lsp.typemod.variable.local", { fg = "#f9e2af" })
        set(0, "@lsp.typemod.variable.readonly", { fg = "#f9e2af" })
        set(0, "@lsp.typemod.variable.static", { fg = "#f9e2af" })
        set(0, "@lsp.typemod.variable.defaultLibrary", { fg = "#94e2d5" })

        -- keywords, types, literals
        set(0, "@keyword", { fg = "#cba6f7", bold = true })
        set(0, "@keyword.modifier", { fg = "#cba6f7" })
        set(0, "@keyword.type", { fg = "#cba6f7" })
        set(0, "@type", { fg = "#89b4fa" })
        set(0, "@type.builtin", { fg = "#89b4fa", italic = true })
        set(0, "@string", { fg = "#a6e3a1" })
        set(0, "@number", { fg = "#fab387" })
        set(0, "@boolean", { fg = "#fab387" })
        set(0, "@constant", { fg = "#f38ba8" })
      end

      require("oxide").setup()
      vim.cmd.colorscheme("oxide")

      syntax_colors()
      vim.api.nvim_create_autocmd({ "ColorScheme", "LspAttach" }, {
        callback = function()
          vim.schedule(syntax_colors)
        end,
      })
    end,
  },

  {
    "akinsho/toggleterm.nvim",
    version = "*",
    config = function()
      require("toggleterm").setup({
        open_mapping = [[<C-\>]],
        direction = "float",
        float_opts = {
          border = "rounded",
        },
      })
    end,
  },

  {
    "numToStr/Comment.nvim",
    dependencies = {
      "JoosepAlviste/nvim-ts-context-commentstring",
    },
    config = function()
      require("Comment").setup({
        pre_hook = require(
          "ts_context_commentstring.integrations.comment_nvim"
        ).create_pre_hook(),
      })
    end,
  },

  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    config = function()
      require("ibl").setup({
        indent = {
          char = "│",
        },
        scope = {
          enabled = true,
          show_start = false,
          show_end = false,
        },
      })
    end,
  },

  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    config = function()
      require("neo-tree").setup({})
      vim.keymap.set("n", "<leader>e", "<cmd>Neotree toggle<CR>", {
        silent = true,
        desc = "Toggle file explorer",
      })
    end,
  },

  {
    "nvim-tree/nvim-web-devicons",
    lazy = true,
  },

  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    config = function()
      require("telescope").setup({
        defaults = {
          layout_strategy = "horizontal",
          layout_config = {
            horizontal = {
              preview_cutoff = 0,
              preview_width = 0.55,
            },
          },
          preview = {},
        },
      })

      local builtin = require("telescope.builtin")

      vim.keymap.set("n", "<leader>ff", builtin.find_files, {
        desc = "Find files",
      })
      vim.keymap.set("n", "<leader>fg", builtin.live_grep, {
        desc = "Live grep",
      })
      vim.keymap.set("n", "<leader>fb", builtin.buffers, {
        desc = "Find buffers",
      })
    end,
  },

  {
    "williamboman/mason.nvim",
    opts = {},
  },

  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = {
      "williamboman/mason.nvim",
      "neovim/nvim-lspconfig",
    },
  },

  {
    "neovim/nvim-lspconfig",
  },

  {
    "nvim-java/nvim-java",
    ft = { "java" },
    dependencies = {
      "MunifTanjim/nui.nvim",
      "mfussenegger/nvim-dap",
      "neovim/nvim-lspconfig",
    },
    config = function()
      require("java").setup({
        jdk = {
          auto_install = false,
          path = "/usr/lib/jvm/java-21-openjdk",
        },
      })

      vim.lsp.config("jdtls", {
        capabilities = require("cmp_nvim_lsp").default_capabilities(),
      })
      vim.lsp.enable("jdtls")
    end,
  },

  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
    },
    config = function()
      local cmp = require("cmp")

      cmp.setup({
        window = {
          completion = cmp.config.window.bordered({ border = "rounded" }),
          documentation = cmp.config.window.bordered({ border = "rounded" }),
        },

        performance = {
          max_view_entries = 5,
        },

        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping.select_next_item(),
        }),

        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "path" },
          { name = "buffer",  keyword_length = 3 },
        }),
      })
    end,
  },

  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/nvim-cmp",
    },
    config = function()
      local autopairs = require("nvim-autopairs")
      autopairs.setup({
        check_ts = true,
        enable_check_bracket_line = true,
        map_cr = true,
      })

      local cmp = require("cmp")
      local cmp_autopairs = require("nvim-autopairs.completion.cmp")
      cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
    end,
  },

  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    config = function()
      require("conform").setup({
        formatters_by_ft = {
          javascript = { "prettier" },
          javascriptreact = { "prettier" },
          typescript = { "prettier" },
          typescriptreact = { "prettier" },
          html = { "prettier" },
          css = { "prettier" },
          json = { "prettier" },
        },
        format_on_save = {
          timeout_ms = 500,
          lsp_format = "fallback",
        },
      })
    end,
  },

  {
    "nvim-lualine/lualine.nvim",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      local theme      = require("lualine.themes.oxide")

      theme.normal.a   = { fg = "#111318", bg = "#89b4fa", gui = "bold" }
      theme.insert.a   = { fg = "#111318", bg = "#a6e3a1", gui = "bold" }
      theme.visual.a   = { fg = "#111318", bg = "#cba6f7", gui = "bold" }
      theme.replace.a  = { fg = "#111318", bg = "#f38ba8", gui = "bold" }
      theme.command.a  = { fg = "#111318", bg = "#f9e2af", gui = "bold" }
      theme.terminal.a = { fg = "#111318", bg = "#94e2d5", gui = "bold" }

      require("lualine").setup({
        options = {
          theme = theme,
          globalstatus = true,
          component_separators = "",
          section_separators = "",
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = {},
          lualine_c = {
            { "filename", path = 1 },
            {
              "diagnostics",
              sources = { "nvim_diagnostic" },
              sections = { "error", "warn", "info", "hint" },
              symbols = { error = " ", warn = " ", info = " ", hint = " " },
              update_in_insert = true,
              always_visible = true,
            },
          },
          lualine_x = { "filetype" },
          lualine_y = { "progress" },
          lualine_z = { "location" },
        },
      })
    end,
  },

  {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      require("bufferline").setup({
        options = {
          mode = "buffers",
          separator_style = "slant",
          show_buffer_close_icons = true,
          show_close_icon = false,
          color_icons = true,
          enforce_regular_tabs = false,
          always_show_bufferline = true,
        },
      })
    end,
  },

  {
    "abecodes/tabout.nvim",
    event = "InsertEnter",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "hrsh7th/nvim-cmp",
    },
    config = function()
      require("tabout").setup({
        tabkey = "<S-Tab>",
        backwards_tabkey = "<C-S-Tab>", -- placeholder, unused
        act_as_tab = false,
        act_as_shift_tab = false,
        completion = false,
        tabouts = {
          { open = "'", close = "'" },
          { open = '"', close = '"' },
          { open = "`", close = "`" },
          { open = "(", close = ")" },
          { open = "[", close = "]" },
          { open = "{", close = "}" },
          { open = "<", close = ">" },
        },
        ignore_beginning = true,
        exclude = {},
      })
    end,
  },
}
