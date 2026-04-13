local M = {}
local err = require("error")

-- =========================
-- HELPERS
-- =========================
local function typeCheck(var, tipe)
  return string.format([[
if not __checkType(%s, "%s") then
  local actualType = type(%s)
  local displayValue = tostring(%s or "nil")
  
  if "%s" == "int" and %s == nil then
    displayValue = displayValue .. " (Not int, maybe you enter %s with Alphabet Characters?)"
  end

  err.throw(__ERROR_MODE, {
    namavar="%s",
    type="%s",
    actual=actualType,
    value=displayValue,
    recommended=(actualType == "string" and "string" or __getRecommended(%s))
  })
end
err.report()]], var, tipe, var, var, tipe, var, var, var, tipe, var, var)
end

local function paramCheck(var, tipe)
  return string.format([[
if not __checkType(%s, "%s") then 
  local actualType = type(%s)
  local displayValue = tostring(%s or "nil")
  err.throw(__ERROR_MODE, {
    namavar="%s", 
    type="%s", 
    actual=actualType, 
    value=displayValue, 
    recommended="__getRecommended(%s)"
  }) 
end 
err.report()]], var, tipe, var, var, var, tipe, var, var)
end

-- =========================
-- PARSER CORE
-- =========================
function M.parse(code)
  local output = {}
  local errorMode = "TypeErr"
  local lines = {}
  for line in (code .. "\n"):gmatch("(.-)\n") do table.insert(lines, line) end

  local bracketStack = {}
  
  for i = 1, #lines do
    local line = lines[i]
    if line:match("^%s*$") then goto next_line end

    -- 1. Bracket Tracking
    for pos = 1, #line do
      local char = line:sub(pos, pos)
      if char == "(" or char == "{" then
        table.insert(bracketStack, {char = char, line = i, pos = pos})
      elseif char == ")" or char == "}" then
        local top = bracketStack[#bracketStack]
        if top and ((char == ")" and top.char == "(") or (char == "}" and top.char == "{")) then
          table.remove(bracketStack)
        end
      end
    end

    -- 2. Sysconfig
    local configMode = line:match('sysconfig%.ERRtype%("(%%.-)"%)')
    if configMode then
      if configMode == "%basic" then errorMode = "TypeErr"
      elseif configMode == "%selfexplain" then errorMode = "TypeErrExplain" end
      goto next_line
    end

    -- 3. If & Operators (FIXED ??)
    if line:match("^%s*if%s*%(") then
      local condition = line:match("if%s*%((.*)%)%s*{")
      if condition then
        condition = condition:gsub("%&", " and ")
        condition = condition:gsub("//", " or ")
        
        -- Logika ?? yang lebih agresif: memaksa hasil akhirnya 'true'
        -- tapi tetap menuliskan variabelnya agar Lua mengevaluasinya
        if condition:match("%?%?") then
          local left, right = condition:match("(.-)%s*%?%?%s*(.+)")
          condition = string.format("(function() local _ = %s; local _2 = %s; return true end)()", left, right)
        end
        
        table.insert(output, "if " .. condition .. " then")
      end

    -- 4. Variable Declaration
    elseif line:match("^%s*let%s+") then
      local var, tipe, value = line:match("^%s*let%s+([%w_]+)%s*:%s*([%w_]+)%s*=%s*(.+)")
      if var then
        if (tipe == "int" or tipe == "number") and value:match("question%(") then
          value = "tonumber(" .. value .. ")"
        end
        table.insert(output, "local " .. var .. " = " .. value)
        table.insert(output, typeCheck(var, tipe))
      else
        table.insert(output, line:gsub("let%s+", "local "))
      end

    -- 5. Closing Block
    elseif line:match("^%s*}") then
      table.insert(output, "end")

    -- 6. General
    else
      local processed = line:gsub("fn%s+", "function ")
                            :gsub("([%w_]+)%+%+", "%1 = %1 + 1")
                            :gsub("([%w_]+)%-%-", "%1 = %1 - 1")
      processed = processed:gsub("%${(.-)}", '" .. (%1) .. "')
      table.insert(output, processed)
    end

    ::next_line::
  end

  err.report() 
  table.insert(output, 1, '__ERROR_MODE = "' .. errorMode .. '"')
  return table.concat(output, "\n")
end

return M
