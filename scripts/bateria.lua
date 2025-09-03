local function mul(word, numero)
  local r = ""
  for i=1, numero do
    r = r .. word
  end
  return r
end

return function()  
  local file = io.open("/sys/class/power_supply/BAT1/capacity", "r")
  if file then
    local data = file:read("*a")
    local num = tonumber(data)
    if num == 100 then
        return ("["..mul("█", 10).. "]")
    else
        local int1 = string.sub(data, 1, 1)
        local int2 = string.sub(data, 2, #data)
        local unidades = {" ", "▁", "▂", "▃", "▄", "▅" , "▆", "▆", "▇", "█"}
        return ("["..mul("█", tonumber(int1)) .. unidades[tonumber(int2+1)].. mul(" ", 10- tonumber(int1)).."]")
    end
end
end