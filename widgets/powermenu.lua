---@diagnostic disable: inject-field, undefined-field
local Widget = require("astal.gtk3.widget")
local tools = require("scripts.tools")
local split, cmd = tools[1], tools[2]

local Gtk = require("astal.gtk3").Gtk
local box = Widget.Box({
    orientation=1,
    children = {
        Widget.Button({
            label="Apagar",
            image = Widget.Icon({icon = split(cmd("/home/brayan/apps/icon-locate system-shutdown.svg"), "\n")[1] }),
            on_click_release = function ()
                cmd("shutdown now")
            end
        }),
        Widget.Button({
            label="Reiniciar",
            image = Widget.Icon({icon = split(cmd("/home/brayan/apps/icon-locate system-reboot.svg"), "\n")[1] }),
            on_click_release = function ()
                cmd("reboot")
            end
        }),
        Widget.Button({
            label="Bloquear",
            image = Widget.Icon({icon = split(cmd("/home/brayan/apps/icon-locate system-suspend.svg"), "\n")[1] }),
            on_click_release = function ()
                cmd("hyprlock --no-fade-in")
            end
        }),
                Widget.Button({
            label="Salir",
            image = Widget.Icon({icon = split(cmd("/home/brayan/apps/icon-locate lock.svg"), "\n")[1] }),
            on_click_release = function ()
                cmd("wayland-logout")
            end
        })
        
    }
})

local button = Widget.Button({
    label="",
    image = Widget.Icon({icon = split(cmd("/home/brayan/apps/icon-locate system-shutdown.svg"), "\n")[1] }),
})
local popover = Gtk.Popover {
    relative_to = button,
    child = box,
}
button.on_clicked = function()
    popover:popup()
end

return button