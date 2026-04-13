local M = {}

local COLOR = {
  reset = "\27[0m",
  darkred = "\27[31m",
  orange = "\27[38;5;208m",
  blue = "\27[34m",
  yellow = "\27[33m",
  pink = "\27[38;5;213m"
}

M.templates = {
  TypeErr = "$namavar has a value that don't match the $type data type you assign to",
  TypeErrExplain = "$namavar has $actual data type, however it's value are $value and didn't match $type data type, you should change it to $recommended data type"
}

M.errors = {}
M.warnings = {}

local function applyColor(key, value)
  if key == "namavar" or key == "value" then
    return COLOR.orange .. value .. COLOR.darkred
  elseif key == "type" or key == "recommended" or key == "actual" then
    return COLOR.blue .. value .. COLOR.darkred
  else
    return value
  end
end

function M.throw(id, vars)
  local template = M.templates[id]
  if not template then return end
  local msg = template:gsub("%$(%w+)", function(k) return applyColor(k, tostring(vars[k] or "nil")) end)
  table.insert(M.errors, { title = "[" .. id .. "]", msg = msg })
end

function M.syntax(title, msg, lineContent, pointerPos)
  table.insert(M.errors, { title = title, msg = msg, line = lineContent, pos = pointerPos })
end

function M.warn(msg) table.insert(M.warnings, msg) end

function M.report()
  for _, w in ipairs(M.warnings) do
    print(COLOR.yellow .. "[Warning]" .. COLOR.reset .. " " .. COLOR.orange .. w .. COLOR.reset)
  end
  for _, e in ipairs(M.errors) do
    print(COLOR.darkred .. e.title .. COLOR.reset)
    print(COLOR.darkred .. e.msg .. COLOR.reset)
    if e.line then
      print(e.line)
      if e.pos then print(string.rep(" ", e.pos - 1) .. COLOR.pink .. "^^^" .. COLOR.reset) end
    end
    print()
  end
  if #M.errors > 0 then os.exit() end
end

return M
