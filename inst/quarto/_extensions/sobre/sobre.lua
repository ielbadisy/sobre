-- Prepares the YAML variables for the LaTeX style: colours without #, paths without escaping
local COLORS = {"maincolor", "titlecolor", "blue", "green", "red"}
local str = pandoc.utils.stringify
local function raw(x) return pandoc.MetaInlines({pandoc.RawInline("latex", x)}) end

function Meta(m)
  for _, k in ipairs(COLORS) do if m[k] then m[k] = raw((str(m[k]):gsub("#", ""))) end end
  if m.logo then
    local l = str(m.logo)
    if l == "cm6ri" or l == "um6ss" then l = quarto.utils.resolve_path("logos/" .. l .. ".png") end
    m.logo = raw(l)
  end
  return m
end
