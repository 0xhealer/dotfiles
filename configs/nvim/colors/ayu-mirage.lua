-- Ayu Mirage: navy background, orange keywords, yellow functions, lime strings, lilac numbers.
vim.cmd 'highlight clear'
if vim.fn.exists 'syntax_on' == 1 then
  vim.cmd 'syntax reset'
end
vim.o.termguicolors = true
vim.o.background = 'dark'
vim.g.colors_name = 'ayu-mirage'

local c = {
  bg = '#1F2430',
  fg = '#CCCAC2',
  comment = '#707A8C',
  selection = '#34455A',
  cyan = '#5CCFE6',
  green = '#87D96C',
  func = '#FFCD66',
  orange = '#F29E74',
  pink = '#FFA659',
  purple = '#DFBFFF',
  red = '#FF6666',
  yellow = '#FFCC66',
  -- ANSI
  black = '#171B24',
  dim_black = '#242936',
  ansi_green = '#87D96C',
  blue = '#73D0FF',
  magenta = '#DDBBFF',
  ansi_cyan = '#93E2C8',
  dim_white = '#707A8C',
  dim_blue = '#6E7C8F',
  bright_red = '#F28779',
  bright_green = '#D5FF80',
  bright_yellow = '#FFCD66',
  bright_blue = '#73D0FF',
  bright_magenta = '#DFBFFF',
  bright_cyan = '#95E6CB',
  bright_white = '#FFFFFF',
  string = '#D5FF80',
  code_comment = '#6E7C8F',
  cursor = '#FFCC66',
  none = 'NONE',
}

local function hl(group, spec)
  vim.api.nvim_set_hl(0, group, spec)
end

-- Terminal colours (:terminal)
local term = {
  c.black, c.red, c.ansi_green, c.yellow, c.blue, c.magenta, c.ansi_cyan, c.fg,
  c.comment, c.bright_red, c.bright_green, c.bright_yellow, c.bright_blue, c.bright_magenta, c.bright_cyan, c.bright_white,
}
for i, color in ipairs(term) do
  vim.g['terminal_color_' .. (i - 1)] = color
end

-- Editor
hl('Normal', { fg = c.fg, bg = c.none })
hl('NormalNC', { fg = c.fg, bg = c.none })
hl('NormalFloat', { fg = c.fg, bg = c.none })
hl('FloatBorder', { fg = c.dim_blue, bg = c.none })
hl('FloatTitle', { fg = c.purple, bold = true })
hl('Cursor', { fg = c.bg, bg = c.cursor })
hl('CursorLine', { bg = c.black })
hl('CursorLineNr', { fg = c.purple, bold = true })
hl('LineNr', { fg = c.comment })
hl('SignColumn', { bg = c.none })
hl('FoldColumn', { fg = c.dim_blue, bg = c.none })
hl('Folded', { fg = c.comment, bg = c.selection })
hl('ColorColumn', { bg = c.selection })
hl('Visual', { bg = c.selection })
hl('VisualNOS', { bg = c.selection })
hl('Search', { fg = c.bg, bg = c.yellow })
hl('IncSearch', { fg = c.bg, bg = c.pink })
hl('CurSearch', { fg = c.bg, bg = c.pink })
hl('Substitute', { fg = c.bg, bg = c.red })
hl('MatchParen', { fg = c.pink, bold = true, underline = true })
hl('NonText', { fg = c.selection })
hl('Whitespace', { fg = c.selection })
hl('SpecialKey', { fg = c.selection })
hl('EndOfBuffer', { fg = c.bg })
hl('Conceal', { fg = c.comment })
hl('Directory', { fg = c.cyan })
hl('Title', { fg = c.purple, bold = true })
hl('ErrorMsg', { fg = c.red })
hl('WarningMsg', { fg = c.yellow })
hl('ModeMsg', { fg = c.fg, bold = true })
hl('MoreMsg', { fg = c.ansi_green })
hl('Question', { fg = c.cyan })
hl('WinSeparator', { fg = c.selection })
hl('VertSplit', { fg = c.selection })
hl('StatusLine', { fg = c.fg, bg = c.none })
hl('StatusLineNC', { fg = c.comment, bg = c.none })
hl('TabLine', { fg = c.comment, bg = c.none })
hl('TabLineFill', { bg = c.none })
hl('TabLineSel', { fg = c.fg, bold = true })
hl('WinBar', { fg = c.fg, bg = c.none })
hl('WinBarNC', { fg = c.comment, bg = c.none })
hl('Pmenu', { fg = c.fg, bg = c.black })
hl('PmenuSel', { fg = c.fg, bg = c.selection })
hl('PmenuSbar', { bg = c.black })
hl('PmenuThumb', { bg = c.comment })
hl('WildMenu', { fg = c.bg, bg = c.purple })
hl('SpellBad', { undercurl = true, sp = c.red })
hl('SpellCap', { undercurl = true, sp = c.yellow })
hl('SpellLocal', { undercurl = true, sp = c.cyan })
hl('SpellRare', { undercurl = true, sp = c.purple })

-- Syntax
hl('Comment', { fg = c.comment, italic = true })
hl('Constant', { fg = c.purple })
hl('String', { fg = c.string })
hl('Character', { fg = c.string })
hl('Number', { fg = c.purple })
hl('Boolean', { fg = c.purple })
hl('Float', { fg = c.purple })
hl('Identifier', { fg = c.fg })
hl('Function', { fg = c.func })
hl('Statement', { fg = c.pink })
hl('Conditional', { fg = c.pink })
hl('Repeat', { fg = c.pink })
hl('Label', { fg = c.pink })
hl('Operator', { fg = c.pink })
hl('Keyword', { fg = c.pink })
hl('Exception', { fg = c.pink })
hl('PreProc', { fg = c.pink })
hl('Include', { fg = c.pink })
hl('Define', { fg = c.pink })
hl('Macro', { fg = c.cyan })
hl('PreCondit', { fg = c.pink })
hl('Type', { fg = c.blue })
hl('StorageClass', { fg = c.pink })
hl('Structure', { fg = c.cyan })
hl('Typedef', { fg = c.cyan })
hl('Special', { fg = c.pink })
hl('SpecialChar', { fg = c.pink })
hl('Tag', { fg = c.cyan })
hl('Delimiter', { fg = c.fg })
hl('SpecialComment', { fg = c.comment, italic = true })
hl('Debug', { fg = c.red })
hl('Underlined', { fg = c.cyan, underline = true })
hl('Error', { fg = c.red })
hl('Todo', { fg = c.bg, bg = c.yellow, bold = true })

-- Treesitter
local ts = {
  ['@variable'] = { fg = c.fg },
  ['@variable.builtin'] = { fg = c.purple, italic = true },
  ['@variable.parameter'] = { fg = c.orange, italic = true },
  ['@variable.member'] = { fg = c.fg },
  ['@constant'] = { fg = c.purple },
  ['@constant.builtin'] = { fg = c.purple },
  ['@constant.macro'] = { fg = c.cyan },
  ['@module'] = { fg = c.cyan },
  ['@string'] = { fg = c.string },
  ['@string.escape'] = { fg = c.pink },
  ['@string.regexp'] = { fg = c.red },
  ['@character'] = { fg = c.string },
  ['@number'] = { fg = c.purple },
  ['@boolean'] = { fg = c.purple },
  ['@type'] = { fg = c.blue },
  ['@type.builtin'] = { fg = c.cyan },
  ['@attribute'] = { fg = c.func, italic = true },
  ['@property'] = { fg = c.fg },
  ['@function'] = { fg = c.func },
  ['@function.builtin'] = { fg = c.func },
  ['@function.call'] = { fg = c.func },
  ['@function.macro'] = { fg = c.cyan },
  ['@constructor'] = { fg = c.cyan },
  ['@operator'] = { fg = c.pink },
  ['@keyword'] = { fg = c.pink },
  ['@keyword.function'] = { fg = c.pink },
  ['@keyword.return'] = { fg = c.pink },
  ['@keyword.import'] = { fg = c.pink },
  ['@punctuation'] = { fg = c.fg },
  ['@punctuation.bracket'] = { fg = c.fg },
  ['@punctuation.delimiter'] = { fg = c.fg },
  ['@comment'] = { fg = c.comment, italic = true },
  ['@comment.todo'] = { fg = c.bg, bg = c.yellow, bold = true },
  ['@comment.error'] = { fg = c.bg, bg = c.red, bold = true },
  ['@comment.warning'] = { fg = c.bg, bg = c.orange, bold = true },
  ['@tag'] = { fg = c.cyan },
  ['@tag.attribute'] = { fg = c.func, italic = true },
  ['@tag.delimiter'] = { fg = c.fg },
  ['@markup.heading'] = { fg = c.purple, bold = true },
  ['@markup.strong'] = { bold = true },
  ['@markup.italic'] = { italic = true },
  ['@markup.link'] = { fg = c.cyan },
  ['@markup.link.url'] = { fg = c.cyan, underline = true },
  ['@markup.raw'] = { fg = c.orange },
  ['@markup.list'] = { fg = c.pink },
  ['@diff.plus'] = { fg = c.green },
  ['@diff.minus'] = { fg = c.red },
  ['@diff.delta'] = { fg = c.orange },
}
for group, spec in pairs(ts) do
  hl(group, spec)
end

-- LSP
hl('LspReferenceText', { bg = c.selection })
hl('LspReferenceRead', { bg = c.selection })
hl('LspReferenceWrite', { bg = c.selection, underline = true })
hl('LspInlayHint', { fg = c.dim_blue, italic = true })
hl('LspSignatureActiveParameter', { fg = c.orange, bold = true })
hl('@lsp.type.parameter', { link = '@variable.parameter' })
hl('@lsp.type.macro', { link = '@function.macro' })
hl('@lsp.type.namespace', { link = '@module' })
hl('@lsp.type.enumMember', { link = '@constant' })

-- Diagnostics
hl('DiagnosticError', { fg = c.red })
hl('DiagnosticWarn', { fg = c.yellow })
hl('DiagnosticInfo', { fg = c.cyan })
hl('DiagnosticHint', { fg = c.purple })
hl('DiagnosticOk', { fg = c.ansi_green })
hl('DiagnosticUnderlineError', { undercurl = true, sp = c.red })
hl('DiagnosticUnderlineWarn', { undercurl = true, sp = c.yellow })
hl('DiagnosticUnderlineInfo', { undercurl = true, sp = c.cyan })
hl('DiagnosticUnderlineHint', { undercurl = true, sp = c.purple })
hl('DiagnosticVirtualTextError', { fg = c.red })
hl('DiagnosticVirtualTextWarn', { fg = c.yellow })
hl('DiagnosticVirtualTextInfo', { fg = c.cyan })
hl('DiagnosticVirtualTextHint', { fg = c.purple })

-- Diff and git
hl('DiffAdd', { bg = '#2A3A2E' })
hl('DiffChange', { bg = '#2E3446' })
hl('DiffDelete', { fg = c.red, bg = '#3B2A33' })
hl('DiffText', { bg = '#45402C' })
hl('Added', { fg = c.green })
hl('Changed', { fg = c.orange })
hl('Removed', { fg = c.red })
hl('GitSignsAdd', { fg = c.green })
hl('GitSignsChange', { fg = c.orange })
hl('GitSignsDelete', { fg = c.red })
hl('GitSignsCurrentLineBlame', { fg = c.dim_blue, italic = true })

-- Telescope
hl('TelescopeNormal', { fg = c.fg, bg = c.none })
hl('TelescopeBorder', { fg = c.dim_blue, bg = c.none })
hl('TelescopePromptBorder', { fg = c.purple, bg = c.none })
hl('TelescopePromptPrefix', { fg = c.pink })
hl('TelescopeSelection', { fg = c.fg, bg = c.selection })
hl('TelescopeSelectionCaret', { fg = c.pink, bg = c.selection })
hl('TelescopeMatching', { fg = c.yellow, bold = true })
hl('TelescopeTitle', { fg = c.purple, bold = true })

-- Oil
hl('OilDir', { fg = c.cyan })
hl('OilDirIcon', { fg = c.cyan })
hl('OilLink', { fg = c.purple })
hl('OilFile', { fg = c.fg })
hl('OilCreate', { fg = c.ansi_green })
hl('OilDelete', { fg = c.red })
hl('OilMove', { fg = c.yellow })
hl('OilChange', { fg = c.yellow })

-- blink.cmp
hl('BlinkCmpMenu', { fg = c.fg, bg = c.black })
hl('BlinkCmpMenuBorder', { fg = c.dim_blue, bg = c.black })
hl('BlinkCmpMenuSelection', { fg = c.fg, bg = c.selection })
hl('BlinkCmpLabelMatch', { fg = c.yellow, bold = true })
hl('BlinkCmpLabelDeprecated', { fg = c.comment, strikethrough = true })
hl('BlinkCmpDoc', { fg = c.fg, bg = c.black })
hl('BlinkCmpDocBorder', { fg = c.dim_blue, bg = c.black })
hl('BlinkCmpSignatureHelp', { fg = c.fg, bg = c.black })
hl('BlinkCmpKind', { fg = c.purple })

-- snacks.nvim
hl('SnacksIndent', { fg = c.selection })
hl('SnacksIndentScope', { fg = c.dim_blue })
hl('SnacksNotifierInfo', { fg = c.fg, bg = c.black })
hl('SnacksNotifierWarn', { fg = c.yellow, bg = c.black })
hl('SnacksNotifierError', { fg = c.red, bg = c.black })
hl('SnacksNotifierBorderInfo', { fg = c.cyan })
hl('SnacksNotifierBorderWarn', { fg = c.yellow })
hl('SnacksNotifierBorderError', { fg = c.red })
hl('SnacksNotifierTitleInfo', { fg = c.cyan, bold = true })
hl('SnacksNotifierTitleWarn', { fg = c.yellow, bold = true })
hl('SnacksNotifierTitleError', { fg = c.red, bold = true })
hl('SnacksWord', { bg = c.selection })

-- mini.icons
hl('MiniIconsAzure', { fg = c.cyan })
hl('MiniIconsBlue', { fg = c.blue })
hl('MiniIconsCyan', { fg = c.ansi_cyan })
hl('MiniIconsGreen', { fg = c.ansi_green })
hl('MiniIconsGrey', { fg = c.comment })
hl('MiniIconsOrange', { fg = c.orange })
hl('MiniIconsPurple', { fg = c.purple })
hl('MiniIconsRed', { fg = c.red })
hl('MiniIconsYellow', { fg = c.yellow })

-- token colours
hl('Comment', { fg = c.code_comment, italic = true })
hl('@comment', { fg = c.code_comment, italic = true })
hl('SpecialComment', { fg = c.code_comment, italic = true })
hl('String', { fg = c.string })
hl('@string', { fg = c.string })
hl('Operator', { fg = c.orange })
hl('@operator', { fg = c.orange })
hl('Conditional', { fg = c.pink })
hl('Repeat', { fg = c.pink })
hl('Exception', { fg = c.pink })
hl('@keyword.conditional', { link = 'Conditional' })
hl('@keyword.repeat', { link = 'Repeat' })
hl('@keyword.exception', { link = 'Exception' })
hl('@keyword.return', { fg = c.pink })
hl('@variable.parameter', { fg = c.purple })
hl('@punctuation.bracket', { fg = c.fg })
hl('LineNr', { fg = '#4B5567' })
hl('CursorLineNr', { fg = c.cursor })
