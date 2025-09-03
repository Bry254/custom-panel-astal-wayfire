---@diagnostic disable: inject-field, undefined-field
local Widget = require("astal.gtk3.widget")
local json = require("dkjson")

local function Cmd(comando)
    local handle = io.popen(comando)
    if handle then
        local output = handle:read("*a")
        handle:close()
        return output
    end
end

-- local function Split(str, sep)
--   local result = {}
--   for part in string.gmatch(str, "([^" .. sep .. "]+)") do
--     table.insert(result, part)
--   end
--   return result
-- end

local function get_speakers()
    local dat =  Cmd([[pw-dump | jq '.[] | select(.type == "PipeWire:Interface:Node" and .info.props."media.class" == "Audio/Sink") | {id: .id, name: .info.props."node.name", description: .info.props."node.description"}']])
    local t = "["..dat:gsub("\n",""):gsub("}{", "}, {").."]"
    return  json.decode(t)
end

local function get_default_speaker()
    local dat = Cmd("pw-dump | rg default.audio.sink")
    return json.decode(dat)
end

local combobox =  Widget.Box({
    orientation=1,
    visible = false
})

local speakers = {}
local names = {}
local name = get_default_speaker().value.name

local combobox_activate = Widget.Button({
    label = "[Audio Interno]",
})

local function updatespeakers()
    name = get_default_speaker().value.name
    for i, _ in pairs(speakers) do
        combobox:remove(speakers[i])
    end
    speakers = {}
    names = {}
    name = get_default_speaker().value.name
    for _, v in ipairs(get_speakers()) do
        if not string.find(v.description, "HDMI") then
            speakers[v.id] = Widget.Button({
                label = v.description,
                class_name="option",
                on_click_release = function ()
                Cmd("wpctl set-default "..v.id)
                combobox_activate.label ="[" ..names[v.id] .. "]"
            end
            })
            combobox:add(speakers[v.id])
            if v.name == name then
                combobox_activate.label ="[" ..v.description .. "]"
                combobox.visible = false
            end
            names[v.id] = v.description
        end
    end
end


combobox_activate.on_click_release = function()
    if not combobox.visible then
        updatespeakers()
    end
    combobox.visible = not combobox.visible
end

local global = Widget.Slider(
    {value = tonumber(Cmd("pamixer --get-volume")),
    max = 125,
    on_value_changed = function (self)
        Cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ "..tostring(self.value/100))
    end
})

local function actualizarvol()
    global.value = tonumber(Cmd("pamixer --get-volume"))
end

local astal = require("astal")
local _ = astal.interval(2000,actualizarvol)

return Widget.Box({
    orientation = 1,
    children = {
        combobox_activate,
        combobox,
        global
    }
})