-- Neovim entrypoint. Shares the classic-Vim base config (vim/vimrc) and
-- layers modern Neovim-only tooling (lazy.nvim, treesitter, LSP, telescope)
-- on top. See nvim/lua/user/ for the Lua modules.

-- stdpath('config') may be a symlink into the repo (see install/), so
-- resolve it before walking up to the sibling vim/ directory.
local config_dir = vim.fn.resolve(vim.fn.stdpath('config'))
local shared_vimrc = config_dir .. '/../vim/vimrc'
if vim.fn.filereadable(shared_vimrc) == 1 then
  vim.cmd('source ' .. vim.fn.fnameescape(shared_vimrc))
end

-- GLSL syntax provides a useful baseline for related HLSL and Unity shaders.
vim.filetype.add({ extension = { glsl = 'glsl', glsli = 'glsl', glslv = 'glsl', glslf = 'glsl',
  hlsl = 'glsl', hlsli = 'glsl', shader = 'glsl' } })
local shader_ext = vim.fn.expand('%:e'):lower()
if vim.tbl_contains({ 'glsl', 'glsli', 'glslv', 'glslf', 'hlsl', 'hlsli', 'shader' }, shader_ext) then
  vim.bo.filetype = 'glsl'
end

require('user.options')
require('user.tabline')
require('user.keymaps')
require('user.lazy-bootstrap')

-- Each OS gets its own lockfile: the same nvim/ directory is shared across
-- every configured home (symlinked on Linux/macOS, copied on Windows - see
-- install/enforce.py), and plugin commits (and even which plugins load,
-- e.g. roslyn.nvim vs csharp_ls in user/plugins/lsp.lua) can legitimately
-- differ per platform, so a single shared lazy-lock.json would have each
-- OS fighting the others' updates.
local os_name = 'linux'
if vim.fn.has('win32') == 1 then
  os_name = 'windows'
elseif vim.fn.has('mac') == 1 then
  os_name = 'mac'
end

require('lazy').setup(require('user.plugins'), {
  rocks = { enabled = false },
  lockfile = config_dir .. '/lazy-lock.' .. os_name .. '.json',
})

-- The buffer named on the command line gets its FileType event fired
-- before this file finishes sourcing, so any plugin that hooks FileType to
-- activate itself (LSP's vim.lsp.enable(), treesitter, roslyn.nvim, ...)
-- misses it for that first buffer. Re-fire it now that everything's loaded.
if vim.bo.filetype ~= '' then
  vim.api.nvim_exec_autocmds('FileType', { buffer = 0 })
end
