require("config.lazy")
require("config.settings")

require("lazy").setup("plugins")

local theme_path = vim.fn.stdpath("config") .. "/theme"
local default_theme = "gruber-material-dark-intense"
local last_theme
local function apply_theme()
    local ok, lines = pcall(vim.fn.readfile, theme_path, "", 1)
    local theme = ok and vim.trim(lines[1] or "") or ""
    if theme == last_theme then return end
    if theme ~= "" and pcall(vim.cmd.colorscheme, theme) then
        last_theme = theme
    elseif not last_theme and pcall(vim.cmd.colorscheme, default_theme) then
        last_theme = default_theme
    end
end
apply_theme()
vim.api.nvim_create_autocmd({ "FocusGained", "VimResume" }, { callback = apply_theme })
