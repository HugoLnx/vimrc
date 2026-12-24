local parsers = {
  'c', 'cpp', 'c_sharp', 'html', 'css', 'javascript', 'typescript',
  'lua', 'vim', 'vimdoc', 'go', 'python', 'hlsl', 'glsl', 'elixir', 'yaml', 'json',
  'markdown', 'dockerfile',
}

if vim.uv.os_uname().sysname == 'Linux' then
  table.insert(parsers, 'ruby')
end

-- Some parser names differ from the filetype they handle; the autocmd below
-- needs the actual filetype instead.
local parser_filetypes = { vimdoc = 'help', c_sharp = 'cs' }
local filetypes = vim.tbl_map(function(parser)
  return parser_filetypes[parser] or parser
end, parsers)

return {
  'nvim-treesitter/nvim-treesitter',
  -- master was frozen for Nvim 0.11 and doesn't support 0.12; main is now
  -- the only maintained branch (and Nvim's default), but it dropped the
  -- old nvim-treesitter.configs setup() API in favor of explicit
  -- vim.treesitter.start()/indentexpr wiring below.
  branch = 'main',
  build = ':TSUpdate',
  config = function()
    require('nvim-treesitter').install(parsers)

    local function attach(buf)
      -- Parser installation is asynchronous; keep ordinary syntax available
      -- until the parser can be loaded, and retry on the next FileType event.
      local ok = pcall(vim.treesitter.start, buf)
      if not ok then return end
      local query_ok, query = pcall(vim.treesitter.query.get, vim.treesitter.language.get_lang(vim.bo[buf].filetype), 'indents')
      if query_ok and query then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end

    vim.api.nvim_create_autocmd('FileType', {
      pattern = filetypes,
      callback = function(args)
        attach(args.buf)
      end,
    })

    -- The first buffer named on the command line gets its FileType event
    -- fired before init.lua (and thus this config()) even runs, so the
    -- autocmd above always misses it; attach to it directly here too.
    if vim.tbl_contains(filetypes, vim.bo.filetype) then
      attach(0)
    end
  end,
}
