return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local parsers = { "c", "cpp", "lua", "python", "typescript", "javascript", "rust", "go", "zig" }

    require("nvim-treesitter").setup()

    if vim.fn.executable("tree-sitter") == 1 then
      local installed = {}
      for _, parser in ipairs(require("nvim-treesitter.config").get_installed("parsers")) do
        installed[parser] = true
      end
      local missing = vim.tbl_filter(function(parser)
        return not installed[parser]
      end, parsers)
      if #missing > 0 then
        require("nvim-treesitter").install(missing)
      end
    end

    vim.api.nvim_create_autocmd("FileType", {
      pattern = parsers,
      callback = function()
        if pcall(vim.treesitter.start, 0) then
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
