-- Callouts become short LaTeX environments: note -> \begin{note}{title}
local str = pandoc.utils.stringify
function Callout(c)
  local env = c.type
  local out = pandoc.Blocks({pandoc.RawBlock("latex", "\\begin{" .. env .. "}{" .. (c.title and str(c.title) or "") .. "}")})
  out:extend(pandoc.Blocks(c.content)); out:insert(pandoc.RawBlock("latex", "\\end{" .. env .. "}"))
  return out
end
