-- Keep Claude's browser automation from stealing focus.
o.window("^google-chrome$", { focus_on_activate = false })
