-- Integração do Yazi como gerenciador de arquivos principal no Neovim
-- Documentação: https://github.com/mikavilpas/yazi.nvim
return {
  {
    "mikavilpas/yazi.nvim",
    version = "*",
    event = "VeryLazy",
    dependencies = {
      { "nvim-lua/plenary.nvim", lazy = true },
    },
    keys = {
      {
        "<leader>e",
        mode = { "n", "v" },
        "<cmd>Yazi<cr>",
        desc = "Explorer Yazi (arquivo atual)",
      },
      {
        "<leader>E",
        "<cmd>Yazi cwd<cr>",
        desc = "Explorer Yazi (cwd)",
      },
      {
        "<leader>-",
        mode = { "n", "v" },
        "<cmd>Yazi<cr>",
        desc = "Abrir Yazi no arquivo atual",
      },
      {
        "<leader>cw",
        "<cmd>Yazi cwd<cr>",
        desc = "Abrir Yazi no diretório de trabalho (cwd)",
      },
      {
        "<c-up>",
        "<cmd>Yazi toggle<cr>",
        desc = "Retomar última sessão do Yazi",
      },
    },
    opts = {
      -- Mantém false para que `nvim .` continue abrindo a Dashboard do Snacks
      open_for_directories = false,
      floating_window_scaling_factor = 0.9,
      yazi_floating_window_border = "rounded",
      keymaps = {
        show_help = "<f1>",
      },
      integrations = {
        grep_in_directory = "snacks.picker",
        grep_in_selected_files = "snacks.picker",
      },
    },
  },
}
