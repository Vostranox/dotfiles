-- keybinds
ned.opt.keys.scheme = "ned-adv360"

-- color theme
ned.opt.ui.theme = "gruber-material-dark"

-- delete to trash
if ned.os ~= "linux" then
    ned.opt.dir.delete_by_moving_to_trash = true
end

ned.opt.server.persistent = true

-- quick terminal
if ned.os ~= "linux" then
    ned.opt.quick_terminal.key           = ned.os == "macos" and "s-`" or "C-`"
    ned.opt.quick_terminal.name          = "quake"
    ned.opt.quick_terminal.size          = 55
    ned.opt.quick_terminal.frame_options = { "frame.opacity=70", "frame.padding_balance=true" }
end

-- snippets
ned.snippet.define{ mode = "cpp", key = "sc", body = "static_cast<$1>($2)$0" }
ned.snippet.define{ mode = "cpp", key = "rc", body = "reinterpret_cast<$1>($2)$0" }
