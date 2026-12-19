vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then vim.cmd("syntax reset") end
vim.g.colors_name = "rice"
vim.o.termguicolors = true
vim.o.background = "dark"
local p = { bg = "#0E1013", panel = "#171A1F", raised = "#20242B", line = "#2C313A",
            text = "#F2F4F7", muted = "#8B93A1", accent = "#4C9EFF",
            good = "#3FCF8E", warn = "#F5A524", crit = "#F2555A" }
local groups = {
  Normal = { fg = p.text, bg = p.bg }, NormalNC = { fg = p.text, bg = p.bg },
  NormalFloat = { fg = p.text, bg = p.panel }, FloatBorder = { fg = p.line, bg = p.panel }, FloatTitle = { fg = p.text, bg = p.panel, bold = true },
  Cursor = { fg = p.bg, bg = p.text }, CursorLine = { bg = p.panel }, CursorColumn = { bg = p.panel },
  CursorLineNr = { fg = p.text, bold = true }, LineNr = { fg = p.muted }, SignColumn = { bg = p.bg },
  ColorColumn = { bg = p.panel }, FoldColumn = { fg = p.muted }, Folded = { fg = p.muted, bg = p.panel },
  Visual = { bg = p.raised }, VisualNOS = { bg = p.raised },
  Search = { fg = p.bg, bg = p.accent }, IncSearch = { fg = p.bg, bg = p.accent }, CurSearch = { fg = p.bg, bg = p.accent },
  MatchParen = { fg = p.text, bg = p.raised, bold = true },
  Pmenu = { fg = p.text, bg = p.panel }, PmenuSel = { fg = p.text, bg = p.raised }, PmenuSbar = { bg = p.panel }, PmenuThumb = { bg = p.line },
  StatusLine = { fg = p.text, bg = p.panel }, StatusLineNC = { fg = p.muted, bg = p.panel },
  TabLine = { fg = p.muted, bg = p.panel }, TabLineSel = { fg = p.text, bg = p.bg, bold = true }, TabLineFill = { bg = p.panel },
  WinSeparator = { fg = p.line }, VertSplit = { fg = p.line }, WinBar = { fg = p.text, bg = p.bg }, WinBarNC = { fg = p.muted, bg = p.bg },
  NonText = { fg = p.line }, EndOfBuffer = { fg = p.bg }, Whitespace = { fg = p.line }, SpecialKey = { fg = p.line },
  Conceal = { fg = p.muted }, Directory = { fg = p.text, bold = true }, Title = { fg = p.text, bold = true },
  ErrorMsg = { fg = p.crit }, WarningMsg = { fg = p.warn }, MoreMsg = { fg = p.good }, ModeMsg = { fg = p.text }, Question = { fg = p.text },
  -- syntax
  Comment = { fg = p.muted, italic = true }, SpecialComment = { fg = p.muted, italic = true },
  Constant = { fg = p.text }, String = { fg = p.text }, Character = { fg = p.text },
  Number = { fg = p.text }, Boolean = { fg = p.text, bold = true }, Float = { fg = p.text },
  Identifier = { fg = p.text }, Function = { fg = p.text, bold = true },
  Statement = { fg = p.text, bold = true }, Conditional = { fg = p.text, bold = true }, Repeat = { fg = p.text, bold = true },
  Label = { fg = p.text }, Operator = { fg = p.muted }, Keyword = { fg = p.text, bold = true }, Exception = { fg = p.text, bold = true },
  PreProc = { fg = p.muted }, Include = { fg = p.muted }, Define = { fg = p.muted }, Macro = { fg = p.muted }, PreCondit = { fg = p.muted },
  Type = { fg = p.text, italic = true }, StorageClass = { fg = p.text, bold = true }, Structure = { fg = p.text, italic = true }, Typedef = { fg = p.text, italic = true },
  Special = { fg = p.muted }, SpecialChar = { fg = p.muted }, Tag = { fg = p.text }, Delimiter = { fg = p.muted }, Debug = { fg = p.warn },
  Underlined = { fg = p.text, underline = true }, Error = { fg = p.crit }, Todo = { fg = p.bg, bg = p.warn, bold = true },
  -- state colours
  DiagnosticError = { fg = p.crit }, DiagnosticWarn = { fg = p.warn }, DiagnosticInfo = { fg = p.muted }, DiagnosticHint = { fg = p.muted }, DiagnosticOk = { fg = p.good },
  DiagnosticUnderlineError = { sp = p.crit, undercurl = true }, DiagnosticUnderlineWarn = { sp = p.warn, undercurl = true },
  DiagnosticUnderlineInfo = { sp = p.muted, undercurl = true }, DiagnosticUnderlineHint = { sp = p.muted, undercurl = true },
  DiffAdd = { fg = p.good }, DiffDelete = { fg = p.crit }, DiffChange = { fg = p.warn }, DiffText = { fg = p.text, bg = p.raised },
  Added = { fg = p.good }, Removed = { fg = p.crit }, Changed = { fg = p.warn },
  SpellBad = { sp = p.crit, undercurl = true }, SpellCap = { sp = p.warn, undercurl = true }, SpellRare = { sp = p.muted, undercurl = true }, SpellLocal = { sp = p.muted, undercurl = true },
}
for name, spec in pairs(groups) do vim.api.nvim_set_hl(0, name, spec) end
