local astal = require("astal")
local Tray = astal.require("AstalTray")
local Widget = require("astal.gtk3.widget")
local bind = astal.bind
return function()
    local tray = Tray.get_default()
    return Widget.Box({
        class_name = "SysTray",
        bind(tray, "items"):as(function(items)
            local buttons = {}
            for _, item in ipairs(items) do
                table.insert(buttons, Widget.MenuButton({
                    tooltip_markup = bind(item, "tooltip_markup"),
                    use_popover = false,
                    menu_model = bind(item, "menu-model"),
                    action_group = bind(item, "action-group"):as(function(ag)
                        return { "dbusmenu", ag }
                    end),
                    Widget.Icon({
                        gicon = bind(item, "gicon"),
                    }),
                }))
            end
            return buttons
        end),
    })
end