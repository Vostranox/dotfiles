-- Ethan Schoonover's Solarized palette with Ned's minimal syntax colors.
local c = {
    bg      = "#002b36",
    surface = "#073642",
    mark    = "#163c46",
    dim     = "#586e75",
    fg      = "#839496",
    cursor  = "#93a1a1",
    yellow  = "#b58900",
    red     = "#dc322f",
    blue    = "#268bd2",
    cyan    = "#2aa198",
    green   = "#859900",
}

vim.o.background = "dark"
vim.cmd("highlight clear")
vim.g.colors_name = "solarized-dark-minimal"

local function hl(names, style)
    for name in names:gmatch("%S+") do
        vim.api.nvim_set_hl(0, name, style)
    end
end

hl("Normal", { fg = c.fg, bg = c.bg })
hl("NormalFloat Pmenu StatusLine TabLineSel", { fg = c.fg, bg = c.surface })
hl("StatusLineNC TabLine TabLineFill", { fg = c.dim, bg = c.bg })
hl("FloatBorder WinSeparator LineNr NonText Conceal", { fg = c.dim })
hl("SignColumn", { bg = c.bg })
hl("EndOfBuffer", { fg = c.bg })
hl("Whitespace", { fg = c.surface })
hl("Cursor", { fg = c.bg, bg = c.cursor })
hl("CursorLine", { bg = "NONE" })
hl("CursorLineNr ModeMsg", { fg = c.fg, bold = true })
hl("Visual CursorColumn ColorColumn PmenuSbar", { bg = c.surface })
hl("PmenuSel WildMenu Search", { fg = c.cursor, bg = c.mark })
hl("PmenuThumb", { bg = c.dim })
hl("IncSearch CurSearch", { fg = c.bg, bg = c.fg })
hl("MatchParen", { fg = c.cyan, bg = c.mark, bold = true })
hl("Title", { fg = c.cyan, bold = true })
hl("Directory", { fg = c.blue })
hl("Underlined", { fg = c.blue, underline = true })

hl("Comment SpecialComment", { fg = c.dim })
hl("Identifier Function Operator Delimiter", { fg = c.fg })
hl("Statement StorageClass Structure Typedef", { fg = c.green })
hl("Type Constant String Special", { fg = c.cyan })
hl("PreProc Todo", { fg = c.yellow })
hl("@variable @module", { link = "Identifier" })
hl("@constructor", { link = "Function" })
hl("@function.builtin @function.macro @constant.macro @keyword.directive", { link = "Macro" })

hl("Error ErrorMsg TrailingSpace Removed DiagnosticError", { fg = c.red })
hl("WarningMsg Changed DiagnosticWarn", { fg = c.yellow })
hl("Question MoreMsg Added DiagnosticOk", { fg = c.green })
hl("DiagnosticInfo", { fg = c.blue })
hl("DiagnosticHint", { fg = c.cyan })
hl("DiffAdd", { bg = "#11392f" })
hl("DiffDelete", { fg = c.red, bg = c.surface })
hl("DiffChange LspReferenceText LspReferenceRead LspReferenceWrite", { bg = c.mark })
hl("DiffText", { fg = c.bg, bg = c.yellow })
