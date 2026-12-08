-- Si el HDMI está conectado al iniciar sesión, la NVIDIA dibuja (evita el lag en el monitor)
local function sh(cmd)
    local f = io.popen(cmd)
    if not f then return "" end
    local out = f:read("*l") or ""
    f:close()
    return out
end

local hdmi   = sh("cat /sys/class/drm/card*-HDMI-A-1/status 2>/dev/null")
local nvidia = sh("readlink -f /dev/dri/by-path/pci-0000:01:00.0-card")
local intel  = sh("readlink -f /dev/dri/by-path/pci-0000:00:02.0-card")

if hdmi == "connected" and nvidia ~= "" and intel ~= "" then
    hl.env("AQ_DRM_DEVICES", nvidia .. ":" .. intel)
end

hl.config({
    input = {
        kb_layout = "es,us",
        kb_options = "grp:win_space_toggle",
    },
    render = {
        -- No cambiar el monitor a HDR al poner algo en pantalla completa
        cm_auto_hdr = 0,
    },
})



local vars = require("variables")


--binds 
hl.bind(vars.kbObsidian, hl.dsp.exec_cmd(vars.obsidian))

hl.window_rule({
    match = { class = "equibop" },
    opaque = false,
})

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprsunset")
end)

