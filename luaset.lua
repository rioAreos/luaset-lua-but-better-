local parser = require("parser")

local function run(file)
  local f = io.open(file, "r")
  if not f then
    print("File tidak ditemukan: " .. file)
    return
  end

  local code = f:read("*a")
  f:close()

  -- 🔥 runtime inject
  local runtime = [[
local err = require("error")

function question(text)
  io.write(text .. " ")
  return io.read()
end

-- =========================
-- CUSTOM TYPE CHECK
-- =========================
function __checkType(val, tipe)
  if tipe == "string" then
    return type(val) == "string"

  elseif tipe == "number" then
    return type(val) == "number"

  elseif tipe == "boolean" then
    return type(val) == "boolean"

  elseif tipe == "int" then
    return type(val) == "number" and val % 1 == 0

  elseif tipe == "float" or tipe == "double" then
    return type(val) == "number" and val % 1 ~= 0
  
  elseif tipe == "name" then
    return type(val) == "string" and val:match("^[A-Za-z]+$")

  else
    return false
  end
end

function __getRecommended(val)
  local t = type(val)

  if t == "number" then
    if val % 1 == 0 then
      return "int"
    else
      return "float"
    end

  elseif t == "string" then
    -- kalau string angka
    local num = tonumber(val)
    if num then
      if num % 1 == 0 then
        return "int"
      else
        return "float"
      end
    end

    -- boolean string
    if val == "true" or val == "false" then
      return "boolean"
    end

    return "string"

  elseif t == "boolean" then
    return "boolean"

  else
    return t
  end
end
]]

  local lua_code = runtime .. "\n" .. parser.parse(code)

  local fn, err_msg = load(lua_code)
  if not fn then
    print("Error compile: " .. err_msg)
    return
  end

  -- ✅ HANDLE ERROR TANPA TRACEBACK
  local ok, runtime_err = pcall(fn)

  if not ok then
    -- buang prefix "lua: " kalau ada
    runtime_err = tostring(runtime_err):gsub("^.-:%d+:%s*", "")
    print(runtime_err)
  end
end

-- CLI
local file = arg[1]

if not file then
  print("Pakai: lua luaset.lua file.ls")
else
  run(file)
end