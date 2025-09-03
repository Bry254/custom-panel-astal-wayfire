package.path = package.path .. ";/home/brayan/apps/panel/?.lua"
local App = require("astal.gtk3.app")
local Anchor = require("astal.gtk3").Astal.WindowAnchor
local Widget = require("astal.gtk3.widget")
local mainbox = require("widgets.mainbox")

local Gtk = require("astal.gtk3").Gtk
local Gdk = require("astal.gtk3").Gdk

local css_provider = Gtk.CssProvider.new()
css_provider:load_from_path("/home/brayan/apps/panel/style.css") -- ejemplo: "style.css"
local screen = Gdk.Screen.get_default()

Gtk.StyleContext.add_provider_for_screen(
    screen,
    css_provider,
    Gtk.STYLE_PROVIDER_PRIORITY_USER
)

App:start({
    instance_name = "my-instance",
    main = function()
        Widget.Window({
            name = "panel",
            monitor = 0,
            anchor = Anchor.BOTTOM + Anchor.LEFT + Anchor.RIGHT,
            exclusivity = "EXCLUSIVE",
            mainbox
        })
    end

})

local astal = require("astal")
astal.exec("pkill -f /home/brayan/apps/panel/bin/wf-watch-std")
