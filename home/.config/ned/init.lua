ned.opt.keys.scheme = "ned-adv360"
ned.opt.server.persistent = true
ned.opt.ui.theme = "gruber-material-dark"

if ned.os ~= "linux" then
    ned.opt.quick_terminal.key           = ned.os == "macos" and "s-`" or "C-`"
    ned.opt.quick_terminal.name          = "quake"
    ned.opt.quick_terminal.size          = 55
    ned.opt.quick_terminal.frame_options = { "frame.opacity=70", "frame.padding_balance=true" }
end

ned.snippet.define{ mode = "cpp", key = "sc", body = "static_cast<$1>($2)$0" }
ned.snippet.define{ mode = "cpp", key = "rc", body = "reinterpret_cast<$1>($2)$0" }
