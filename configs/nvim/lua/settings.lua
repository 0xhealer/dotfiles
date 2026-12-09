-- [[ Options ]]
-- See `:help option-list`

vim.opt.shortmess:append 'I'

vim.o.number = true
vim.o.relativenumber = true
-- cmdheight=0 makes any message printed while the config loads scroll the screen, and Neovim then waits for a key
-- ("Press any key to continue" once noice is up). Keep one line during startup and hide it after VimEnter.
vim.o.cmdheight = 1
vim.api.nvim_create_autocmd('VimEnter', {
  group = vim.api.nvim_create_augroup('user-cmdheight', { clear = true }),
  once = true,
  callback = function()
    vim.o.cmdheight = 0
  end,
})
vim.o.laststatus = 3
vim.o.clipboard = 'unnamedplus'

vim.o.shiftwidth = 2
vim.o.tabstop = 2
vim.o.expandtab = true
vim.o.wrap = false

vim.o.breakindent = true
vim.o.undofile = true
vim.o.writebackup = false
vim.o.autoread = true -- pick up files an agent changed on disk (see agentic.lua)
vim.o.swapfile = false

vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.smartindent = true

vim.o.signcolumn = 'yes'
vim.o.updatetime = 300
vim.o.timeoutlen = 500
vim.o.ttimeoutlen = 0

vim.o.splitright = true
vim.o.splitbelow = true

vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

vim.o.inccommand = 'split'
vim.o.scrolloff = 10
vim.o.sidescrolloff = 8
vim.o.cursorline = true
vim.o.pumheight = 10
vim.o.pumblend = 10
vim.opt.path:append '**'
vim.o.mouse = 'a'
vim.o.winborder = 'rounded'
vim.o.termguicolors = true

-- Folding with treesitter, everything open by default
vim.o.foldmethod = 'expr'
vim.o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.o.foldlevel = 99

-- [[ Autocommands ]]

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('user-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Transparent statusline
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('user-transparent-bg', { clear = true }),
  command = [[
    highlight StatusLine guifg=fg guibg=NONE
    highlight! link StatusLineNC Comment
  ]],
})

-- C / C++: :make works the same on Windows and Linux (no `make` needed on Windows)
--   CMakeLists.txt -> cmake build in ./build (Ninja if present, exports compile_commands.json for clangd)
--   Makefile       -> make
--   otherwise      -> compiles just this file with clang (gcc fallback) into ./build/<name>
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user-c-make', { clear = true }),
  pattern = { 'c', 'cpp' },
  callback = function(ev)
    vim.cmd 'compiler gcc' -- gcc and clang share the same error format
    vim.opt_local.errorformat:append '%-G%.%#'
    local ext = vim.fn.has 'win32' == 1 and '.exe' or ''
    local root = vim.fs.root(ev.buf, { 'Makefile', 'CMakeLists.txt', 'compile_commands.json', '.git' }) or vim.fn.getcwd()
    if vim.uv.fs_stat(root .. '/CMakeLists.txt') then
      local gen = vim.fn.executable 'ninja' == 1 and ' -G Ninja' or ''
      vim.opt_local.makeprg = 'cmake -S . -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON' .. gen .. ' && cmake --build build'
    elseif vim.uv.fs_stat(root .. '/Makefile') and vim.fn.executable 'make' == 1 then
      vim.opt_local.makeprg = 'make'
    else
      local cc = vim.fn.executable 'clang' == 1 and 'clang' or 'gcc'
      if vim.bo[ev.buf].filetype == 'cpp' then
        cc = (cc == 'clang') and 'clang++' or 'g++'
      end
      vim.opt_local.makeprg = cc .. ' -g -Wall -Wextra % -o build/%:t:r' .. ext
      vim.fn.mkdir('build', 'p')
    end
  end,
})

-- Treat .h files as C instead of C++
vim.g.c_syntax_for_h = 1

-- [[ LSP ]]
-- Each server is configured in `lsp/<name>.lua` and turned on here. The binaries are installed by
-- Mason (lua/plugins/core/mason.lua) and end up on $PATH. See `:help lsp-quickstart` and `:checkhealth vim.lsp`.

-- compose files get the filetype the Docker Compose language server and yamlls expect
vim.filetype.add {
  filename = {
    ['compose.yaml'] = 'yaml.docker-compose',
    ['compose.yml'] = 'yaml.docker-compose',
    ['docker-compose.yaml'] = 'yaml.docker-compose',
    ['docker-compose.yml'] = 'yaml.docker-compose',
  },
  pattern = {
    ['compose%..*%.ya?ml'] = 'yaml.docker-compose',
    ['docker%-compose%..*%.ya?ml'] = 'yaml.docker-compose',
  },
}

vim.lsp.enable {
  'rust_analyzer',
  'clangd',
  'gopls',
  'ruff',
  'basedpyright',
  'vtsls',
  'html',
  'cssls',
  'lua_ls',
  'powershell_es',
  'bashls',
  'jsonls',
  'yamlls',
  'taplo',
  'marksman',
  'dockerls',
  'docker_compose_language_service',
  'emmet_language_server',
  'cmake',
}

local icon = vim.fn.nr2char
vim.diagnostic.config {
  virtual_text = false,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = icon(0xf057),
      [vim.diagnostic.severity.WARN] = icon(0xf071),
      [vim.diagnostic.severity.HINT] = icon(0xf0eb),
      [vim.diagnostic.severity.INFO] = icon(0xf05a),
    },
  },
  -- Show the diagnostic message in a float after jumping with ]d / [d
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float { bufnr = bufnr, scope = 'cursor', focus = false }
    end,
  },
}

-- Built-in default LSP keymaps (no need to map them):
--   K hover, grn rename, gra code action, grr references, gri implementation,
--   grt type definition, gO document symbols, <C-k> (insert) signature help (see keymaps.lua, <C-s> saves)
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('user-lsp-attach', { clear = true }),
  callback = function(event)
    local client = assert(vim.lsp.get_client_by_id(event.data.client_id))

    -- Completion comes from blink.cmp (lua/plugins/core/blink.lua)

    -- Format on save through the language server (rustfmt, gofmt, ruff, clang-format, tsserver, ...)
    vim.api.nvim_create_autocmd('BufWritePre', {
      group = vim.api.nvim_create_augroup('user-lsp-format', { clear = false }),
      buffer = event.buf,
      callback = function()
        -- conform.nvim (lua/plugins/ide/format.lua) owns formatting for filetypes it has a formatter for
        local ok, conform = pcall(require, 'conform')
        if ok and #conform.list_formatters(event.buf) > 0 then return end
        if client:supports_method('textDocument/formatting', event.buf) then
          vim.lsp.buf.format { bufnr = event.buf, id = client.id, timeout_ms = 1000 }
        end
      end,
    })
  end,
})
