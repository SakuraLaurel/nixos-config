assert(vim.fn.has('nvim-0.12') == 1, 'This configuration requires Neovim 0.12+')
vim.loader.enable()

vim.g.mapleader = ' '

vim.o.number = true
vim.o.cursorline = true
vim.o.signcolumn = 'yes'
vim.o.scrolloff = 10
vim.o.list = true
vim.o.listchars = 'tab:» ,trail:·,nbsp:␣'
vim.o.breakindent = true
vim.o.expandtab = true
vim.o.tabstop = 4
vim.o.shiftwidth = 0
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.inccommand = 'split'
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.undofile = true
vim.o.updatetime = 250
vim.o.confirm = true
vim.o.winborder = 'rounded'
vim.o.smoothscroll = true
-- 把系统剪贴板初始化移出同步启动流程。
vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

vim.cmd('packadd! nvim.undotree')

vim.cmd.colorscheme('rose-pine-dawn')

require('mini.icons').setup()
require('oil').setup()
local gitsigns = require('gitsigns')
gitsigns.setup({
    on_attach = function(buf)
        local function map_hunk(lhs, direction, desc)
            vim.keymap.set('n', lhs, function()
                if vim.wo.diff then
                    vim.cmd.normal({ args = { vim.v.count1 .. lhs }, bang = true })
                else
                    -- Gitsigns 默认只跳转未暂存的改动。
                    gitsigns.nav_hunk(direction, { target = 'all' })
                end
            end, { buf = buf, desc = desc })
        end

        map_hunk(']c', 'next', 'Next change')
        map_hunk('[c', 'prev', 'Previous change')
    end,
})
require('nvim-autopairs').setup()
require('autolist').setup()
vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'markdown', 'text', 'tex', 'plaintex', 'norg' },
    callback = function(ev)
        vim.keymap.set('i', '<CR>', '<CR><cmd>AutolistNewBullet<cr>', { buf = ev.buf, desc = 'Continue list' })
    end,
})

require('render-markdown').setup({
    -- HTML 和 LaTeX 需要额外解析器，LaTeX 还需要转换工具。
    html = { enabled = false },
    latex = { enabled = false },
    -- YAML front matter 显示源文本。
    yaml = { enabled = false },
    sign = { enabled = false },
})

require('blink.cmp').setup({
    -- Markdown 中实测补全效果较差，因此禁用 blink.cmp。
    enabled = function()
        return vim.bo.filetype ~= 'markdown'
    end,
    signature = { enabled = true },
})
local fzf = require('fzf-lua')
fzf.setup({ fzf_colors = true })
fzf.register_ui_select()
local conform = require('conform')
conform.setup({
    default_format_opts = { lsp_format = 'fallback' },
    format_on_save = {},
    formatters_by_ft = {
        c = { 'clang_format' },
        cpp = { 'clang_format' },
        python = { 'ruff_organize_imports', 'ruff_format' },
        json = { 'biome' },
        jsonc = { 'biome' },
        toml = { 'tombi' },
        markdown = { 'rumdl' },
    },
})

vim.api.nvim_create_autocmd('FileType', {
    callback = function(ev)
        local lang = vim.treesitter.language.get_lang(ev.match)
        if lang and vim.treesitter.language.add(lang) then vim.treesitter.start(ev.buf, lang) end
    end,
})

if vim.fn.has('linux') == 1 then
    local drivers = {}
    for _, compiler in ipairs({ 'cc', 'c++', 'gcc', 'g++', 'clang', 'clang++' }) do
        local path = vim.fn.exepath(compiler)
        if path ~= '' then
            drivers[#drivers + 1] = path
            -- Nix 的编译数据库可能记录同一编译器在 store 中的路径。
            local resolved = vim.uv.fs_realpath(path)
            if resolved then drivers[#drivers + 1] = resolved end
        end
    end
    if #drivers > 0 then
        vim.lsp.config('clangd', {
            cmd = { 'clangd', '--query-driver=' .. table.concat(vim.list.unique(drivers), ',') },
        })
    end
end
vim.lsp.config('lua_ls', {
    settings = {
        Lua = {
            runtime = { version = 'LuaJIT' },
            workspace = { library = { vim.env.VIMRUNTIME } },
        },
    },
})
vim.lsp.enable({ 'ty', 'ruff', 'clangd', 'lua_ls', 'jsonls', 'tombi', 'rumdl' })
vim.diagnostic.config({ severity_sort = true, virtual_text = true, float = { source = 'if_many' } })

-- 0.13 用 hl_op 取代了 on_yank，0.12 没有前者。
---@diagnostic disable-next-line: deprecated
vim.api.nvim_create_autocmd('TextYankPost', { callback = function() (vim.hl.hl_op or vim.hl.on_yank)() end })

local function map(mode, lhs, rhs, description)
    vim.keymap.set(mode, lhs, rhs, { desc = description })
end

map('n', '<Esc>', '<Cmd>nohlsearch<CR>', 'Clear search highlight')
map('t', '<Esc><Esc>', '<C-\\><C-n>', 'Exit terminal mode')
map('n', '<C-h>', '<C-w><C-h>', 'Focus left window')
map('n', '<C-l>', '<C-w><C-l>', 'Focus right window')
map('n', '<C-j>', '<C-w><C-j>', 'Focus lower window')
map('n', '<C-k>', '<C-w><C-k>', 'Focus upper window')
map('n', '-', '<Cmd>Oil<CR>', 'Open parent directory')
map('n', '<leader>u', '<Cmd>Undotree<CR>', 'Undotree')
map('n', '<leader>q', vim.diagnostic.setloclist, 'Diagnostic list')
map({ 'n', 'x' }, '<leader>f', function() conform.format({ async = true }) end, 'Format buffer or selection')
map('n', '<leader>th', function()
    local hints = vim.lsp.inlay_hint
    hints.enable(not hints.is_enabled())
end, 'Toggle inlay hints globally')
map('n', '<leader>tb', gitsigns.toggle_current_line_blame, 'Toggle line blame')

map('n', '<leader>sh', fzf.helptags, 'Search help')
map('n', '<leader>sk', fzf.keymaps, 'Search keymaps')
map('n', '<leader>sf', fzf.files, 'Search files')
map('n', '<leader>ss', fzf.builtin, 'Search pickers')
map('n', '<leader>sw', fzf.grep_cword, 'Search word')
map('x', '<leader>sw', fzf.grep_visual, 'Search selection')
map('n', '<leader>sg', fzf.live_grep, 'Search by grep')
map('n', '<leader>sd', fzf.diagnostics_workspace, 'Search diagnostics')
map('n', '<leader>sr', fzf.resume, 'Search resume')
map('n', '<leader>s.', fzf.oldfiles, 'Search recent files')
map('n', '<leader>s/', fzf.lines, 'Search open buffers')
map('n', '<leader>sn', function() fzf.files({ cwd = vim.fn.stdpath('config') }) end, 'Search Neovim config')
map('n', '<leader>/', fzf.blines, 'Search current buffer')
map('n', '<leader><leader>', fzf.buffers, 'Find buffers')

map('n', 'grr', fzf.lsp_references, 'References')
map('n', 'gri', fzf.lsp_implementations, 'Implementations')
map('n', 'grd', fzf.lsp_definitions, 'Definitions')
map('n', 'grD', fzf.lsp_declarations, 'Declarations')
map('n', 'grt', fzf.lsp_typedefs, 'Type definitions')
map('n', 'gO', fzf.lsp_document_symbols, 'Document symbols')
map('n', 'gW', fzf.lsp_live_workspace_symbols, 'Workspace symbols')

map('n', '<leader>gb', function() gitsigns.blame_line({ full = true }) end, 'Git blame line')
map('n', '<leader>gd', '<Cmd>CodeDiff<CR>', 'Git changes')
map('n', '<leader>gf', '<Cmd>CodeDiff file HEAD<CR>', 'Git diff file vs HEAD')
map('n', '<leader>gh', '<Cmd>CodeDiff history<CR>', 'Git history')
-- 可视模式下，冒号命令会带上选区的行范围。
map('x', '<leader>gh', ':CodeDiff history<CR>', 'Git history of selection')
