local is_linux = vim.fn.has('linux') == 1

return {
  { 'kalvinpearce/ShaderHighlight', lazy = true },
  {
    'mg979/vim-visual-multi',
    init = function()
      vim.g.VM_maps = {
        ['Find Under'] = '<C-g>',
        ['Find Subword Under'] = '<C-g>',
      }
    end,
  },
  {
    -- tmux <-> Neovim pane navigation, Linux only (incl. WSL; no-op
    -- without tmux elsewhere). Its own <C-h/j/k/l> defaults are disabled
    -- and remapped onto <C-w> h/j/k/l to match vanilla Neovim window
    -- navigation.
    'christoomey/vim-tmux-navigator',
    cond = function() return is_linux end,
    init = function()
      vim.g.tmux_navigator_no_mappings = 1
    end,
    config = function()
      local dirs = { h = 'Left', j = 'Down', k = 'Up', l = 'Right' }
      for key, dir in pairs(dirs) do
        vim.keymap.set('n', '<C-w>' .. key, '<cmd>TmuxNavigate' .. dir .. '<CR>',
          { desc = 'Navigate window/pane ' .. dir:lower() })
        vim.keymap.set('t', '<C-w>' .. key, '<C-\\><C-n><cmd>TmuxNavigate' .. dir .. '<CR>',
          { desc = 'Navigate window/pane ' .. dir:lower() .. ' (from terminal)' })
      end
    end,
  },
}
