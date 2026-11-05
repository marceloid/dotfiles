return {
  {
    "folke/snacks.nvim",
    opts = {
      explorer = {
        enabled = false, -- Desativa o explorer do Snacks (substituído pelo Yazi)
        replace_netrw = false, -- Não abre o explorer automaticamente ao abrir diretórios
      },
    },
    keys = {
      { "<leader>fe", false },
      { "<leader>fE", false },
      { "<leader>e", false },
      { "<leader>E", false },
    },
  },
}
