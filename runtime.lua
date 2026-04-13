-- =========================
-- TYPE CHECK
-- =========================
function __checkType(value, t)
  if value == nil then return false end -- Jangan biarkan nil lewat
  
  local actual = type(value)
  if t == "any" then return true end

  if t == "string" then return actual == "string"
  elseif t == "number" or t == "float" or t == "double" then return actual == "number"
  elseif t == "int" then return actual == "number" and value % 1 == 0
  elseif t == "bool" then return actual == "boolean"
  elseif t == "name" then return actual == "string" and value:match("^[%a_][%w%d_]*$")
  end
  return true
end

-- =========================
-- RECOMMEND TYPE
-- =========================
function __getRecommended(value)
  if value == nil then return "any" end
  local t = type(value)
  if t == "number" then return (value % 1 == 0) and "int" or "float"
  elseif t == "boolean" then return "bool"
  elseif t == "string" then
    if value:match("^[%a_][%w%d_]*$") then return "name" end
    return "string"
  end
  return t
end

-- =========================
-- INPUT
-- =========================
function question(msg)
  io.write(msg .. " ")
  io.flush()
  local res = io.read()
  return res or ""
end
