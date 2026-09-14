hl.config({
    input = {
        kb_layout = "es,us",
        kb_options = "grp:win_space_toggle",
    },
})



local vars = require("variables")


--binds 
hl.bind(vars.kbObsidian, hl.dsp.exec_cmd(vars.obsidian))

hl.window_rule({
    match = { class = "equibop" },
    opaque = false,
})