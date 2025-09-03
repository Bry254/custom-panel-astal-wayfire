---@diagnostic disable: undefined-field, inject-field, need-check-nil
local Widget = require("astal.gtk3.widget")
local astal = require("astal")

local tools = require("scripts.tools")
local split, cmd = tools[1], tools[2]
local exec = astal.exec

local bateriaget = require("scripts.bateria")
local Wifi = require("widgets.wifi")
local batery = require("widgets.batery")
local SysTray = require("widgets.tray")
local powermenu = require("widgets.powermenu")

local lgi = require("lgi")
local Gtk = lgi.require("Gtk", "3.0")

local bateria = Widget.Label({ label = "" })
local hora = Widget.Label({ label = "HORA\nFECHA", class_name = "hora" })
local function actualizarbarra()
	hora.label = " " .. exec("date '+%I:%M%P %A '") .. "\n " .. exec("date '+%d/%B/%Y '")
	bateria.label = " ☰" .. exec("/home/brayan/apps/panel/scripts/menu.sh ram") .. "% " .. bateriaget()
end

local _ = astal.interval(5000, actualizarbarra)

local Launchers_copy = {}
local Launchers = Widget.Box({ expand = true })
local theme = Gtk.IconTheme.get_default()

local icondefault = "/usr/share/icons/Tela-blue-dark/scalable/places/grey-folder-script.svg"
local listafunciones = {
	function(name)
		local r = theme:lookup_icon(name, 48, 0)
		if r then
			return r:get_filename()
		end
	end,
	function(name)
		local r = theme:lookup_icon(string.lower(name), 48, 0)
		if r then
			return r:get_filename()
		end
	end,
	function(name)
		return split(cmd("/home/brayan/apps/icon-locate " .. string.lower(name) .. ".svg"), "\n")[1]
	end,
	function(name)
		return split(cmd("/home/brayan/apps/icon-locate " .. string.lower(name)), "\n")[1]
	end,
	function(name)
		local r = exec("fd -i '" .. name:gsub(".exe", "") .. "' /home/brayan/.local/share/icons/hicolor/48x48/apps/")
		return split(r, "\n")[1]
	end,
}
local function findicon(name)
	for _, v in ipairs(listafunciones) do
		local r = v(name)
		if r then
			return Widget.Icon({ icon = r })
		end
	end
	return Widget.Icon({ icon = icondefault })
end

local function LauncherAppend(title, id, app)
	Launchers_copy[id] = Widget.Button({
		label = string.sub(title, 1, 15),
		on_click_release = function(_, event)
			if event.button == "PRIMARY" then
				exec("/home/brayan/apps/wfctl focus id=" .. id)
			elseif event.button == "SECONDARY" then
				exec("/home/brayan/apps/wfctl set close id=" .. id)
			end
		end,
		image = findicon(app),
		class_name = "launcher",
	})
	Launchers:add(Launchers_copy[id])
end

local ventanas = {
	add = function(id, title, app)
		LauncherAppend(title, id, app)
	end,
	remove = function(id)
		if Launchers_copy[id] then
			Launchers:remove(Launchers_copy[id])
			Launchers_copy[id] = nil
		end
	end,
	title = function(id, title, app)
		if Launchers_copy[id] then
			Launchers_copy[id].label = string.sub(title, 1, 15)
		end
	end,
	crear = function()
		local datos = split(cmd("/home/brayan/apps/panel/bin/wflist| rg toplevel"), "\n")
		for _, v in ipairs(datos) do
			local id, pid, app, title, b = table.unpack(split(v, "||"))
			if id and pid ~= "-1" then
				LauncherAppend(title, id, app)
			end
		end
	end,
}
local function ActualizarLaunchers(texto)
	local evento, id, titulo, app = table.unpack(split(texto, "¦"))
	if evento and titulo ~= "nil" then
		if evento == "view-title-changed" then
			ventanas.title(id, titulo, app)
		elseif evento == "view-mapped" then
			ventanas.add(id, titulo, app)
		elseif evento == "view-unmapped" then
			ventanas.remove(id)
		end
	end
end

local options = Widget.EventBox({
	Widget.Box({
		bateria,
		batery(),
		Wifi(),
		hora,
	}),
	on_click_release = function()
		exec("eww open example --toggle")
	end,
})

ventanas.crear()
local l = Widget.Scrollable({ Launchers })
l:set_size_request(1100, 45)

local box = require("widgets.volumen")
local button = Widget.Button({
	label = "boton",
	image = Widget.Icon({ icon = "/usr/share/icons/Tela-blue-dark/16/panel/audio-ready.svg" }),
})
local popover = Gtk.Popover({
	relative_to = button,
	child = box,
})
button.on_clicked = function()
	popover:popup()
end

astal.interval(1000, function()
	button.label = cmd("pamixer --get-volume"):gsub("\n", "") .. "%"
end)

-- astal.interval(10000, function ()
--     loaunchers_hash) do
--         contar = contar + 1
--         if not nuevos_hashes[id] thencal datos = split(cmd("/home/brayan/apps/panel/bin/wflist | rg toplevel"), "\n")
--     local nuevos_hashes = {}
--     for _, linea in ipairs(datos) do
--         print(linea)
--         local id, app, title, _ = linea:match("(%d+)%|%|(%d+)%|%|([^|]+)%|%|([^|]+)%|%|([^|]+)")
--         local hash = newhash(id, app)
--         if Launchers_hash[id] ~= hash then
--             print("nuevo")
--             LauncherAppend(title, id, app)
--         end
--         nuevos_hashes[id] = true
--     end
--     local contar = 0
--     for id, _ in pairs(L
--             ventanas.remove({nil, id})
--         end
--     end
--     if #Launchers_copy ~= contar then
--         Launchers_hash = {}
--         Launchers_copy = {}
--         for _, v in ipairs( Launchers.children) do
--             Launchers:remove(v)
--         end
--         ventanas.crear()
--     end
-- end)

astal.subprocess("/home/brayan/apps/panel/bin/wf-watch-std", function(line)
	if line and #line > 0 then
		ActualizarLaunchers(split(line, "\n")[1])
	end
end, function(err)
	print("Error: ", err)
end)

local reload_button = Widget.Button({
	label = "󰑙",
	on_click_release = function()
		print(#Launchers_copy)
		print(#Launchers.children)
		Launchers_copy = {}
		for _, v in ipairs(Launchers.children) do
			Launchers:remove(v)
		end
		local datos = split(cmd("/home/brayan/apps/panel/bin/wflist | rg toplevel"), "\n")
		for _, v in ipairs(datos) do
			local id, pid, app, title, b = table.unpack(split(v, "||"))
			if id and pid ~= "-1" then
				LauncherAppend(title, id, app)
			end
		end
	end
})

return Widget.CenterBox({
	Widget.Box({
		halign = "START",
		l,
	}),
	Widget.Box({}),
	Widget.Box({
		halign = "END",
		SysTray(),
		reload_button,
		button,
		options,
		powermenu,
	}),
})
