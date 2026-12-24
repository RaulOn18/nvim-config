-- AI Assistant Plugins

local suggestion_filetypes = {
  "lua",
  "javascript",
  "javascriptreact",
  "typescript",
  "typescriptreact",
  "go",
  "dart",
  "kotlin",
  "java",
}

return {
  {
    "rcarriga/nvim-notify",
    lazy = false,
    opts = {
      render = "compact",
      stages = "static",
      timeout = 3000,
      minimum_width = 1,
      max_width = 80,
      background_colour = "NormalFloat",
    },
    config = function(_, opts)
      local notify = require "notify"
      notify.setup(opts)

      local highlights = {
        NotifyBackground = "NormalFloat",
        NotifyERRORBorder = "DiagnosticError",
        NotifyERRORIcon = "DiagnosticError",
        NotifyERRORTitle = "DiagnosticError",
        NotifyERRORBody = "NormalFloat",
        NotifyWARNBorder = "DiagnosticWarn",
        NotifyWARNIcon = "DiagnosticWarn",
        NotifyWARNTitle = "DiagnosticWarn",
        NotifyWARNBody = "NormalFloat",
        NotifyINFOBorder = "DiagnosticInfo",
        NotifyINFOIcon = "DiagnosticInfo",
        NotifyINFOTitle = "DiagnosticInfo",
        NotifyINFOBody = "NormalFloat",
        NotifyDEBUGBorder = "Comment",
        NotifyDEBUGIcon = "Comment",
        NotifyDEBUGTitle = "Comment",
        NotifyDEBUGBody = "NormalFloat",
        NotifyTRACEBorder = "DiagnosticHint",
        NotifyTRACEIcon = "DiagnosticHint",
        NotifyTRACETitle = "DiagnosticHint",
        NotifyTRACEBody = "NormalFloat",
      }
      for group, target in pairs(highlights) do
        vim.api.nvim_set_hl(0, group, { link = target })
      end

      vim.notify = notify
    end,
  },

  -- pi.nvim: minimal CLI agent integration (https://github.com/pablopunk/pi.nvim)
  {
    "pablopunk/pi.nvim",
    cmd = { "PiAsk", "PiAskSelection", "PiCancel", "PiToggleSession", "PiLog" },
    keys = {
      { "<leader>ai", ":PiAsk<CR>", desc = "Ask pi", mode = { "n", "v" } },
    },
    config = function()
      require("pi").setup()
    end,
  },

  -- AI ghost text via A6; Blink.cmp handles the regular completion menu.
  {
    "milanglacier/minuet-ai.nvim",
    ft = suggestion_filetypes,
    cmd = "Minuet",
    keys = {
      { "<leader>at", "<cmd>Minuet virtualtext toggle<cr>", desc = "Toggle AI ghost text" },
    },
    config = function()
      if not vim.env.A6API_KEY or vim.env.A6API_KEY == "" then
        return
      end

      local endpoint = (vim.env.A6API_URL or "https://a6api.cc/v1"):gsub("/+$", "")
      if not endpoint:match "/chat/completions$" then
        endpoint = endpoint:gsub("/v1$", "") .. "/v1/chat/completions"
      end

      require("minuet").setup {
        provider = "openai_compatible",
        n_completions = 1,
        virtualtext = {
          auto_trigger_ft = {},
          keymap = {
            next = "<A-]>",
            accept = "<A-f>",
            accept_word = "<A-w>",
            dismiss = "<A-c>",
          },
        },
        provider_options = {
          openai_compatible = {
            name = "A6",
            api_key = "A6API_KEY",
            end_point = endpoint,
            model = "gemini-3.5-flash-lite",
            optional = { max_tokens = 96 },
          },
        },
      }
    end,
  },
}
