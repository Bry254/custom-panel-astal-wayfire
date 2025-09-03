local function split(str, sep)
  local result = {}
  for part in string.gmatch(str, "([^" .. sep .. "]+)") do
    table.insert(result, part)
  end
  return result
end

local function cmd(comando)
    local handle = io.popen(comando)
    if handle then 
        local output = handle:read("*a")
        handle:close()
        return output
    end
end

return {split, cmd}