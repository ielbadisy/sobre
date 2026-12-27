-- Last filter: writes the body, removes what Quarto and pandoc add around it, and keeps the result as the .tex.
-- The PDF is compiled from this same text. Code is taken out first, so nothing in it can change.
local code = {}
local function hold(s) code[#code + 1] = s; return pandoc.RawBlock("latex", "SOBRECODE" .. #code .. "X") end

local before = {
  CodeBlock = function(b)
    local env = b.classes:includes("r") and "rcode" or #b.classes > 0 and "code" or "routput"
    return hold("\\begin{" .. env .. "}\n" .. b.text .. "\n\\end{" .. env .. "}")
  end,
  RawBlock = function(b)
    if b.format == "latex-merge" then return pandoc.RawBlock("latex", b.text) end
    if b.text == "" then return {} end
  end,
}
local flat = {Div = function(d) return d.content end}

local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end

-- Short tables: longtable -> tabular, inside a table float when there is a caption
local function tables(s)
  return (s:gsub("\\begin{longtable}%[%]{@{}([lrc]+)@{}}(.-)\\end{longtable}", function(cols, x)
    local cap = x:match("\\caption(%b{})")
    local head, rows = x:match("\\toprule\\noalign{}(.-)\\midrule\\noalign{}.-\\endlastfoot(.*)")
    if not head or select(2, rows:gsub("\\\\\n", "")) > 35 then return nil end
    head = head:gsub("\\endfirsthead.*", "")
    local tab = "\\begin{tabular}{" .. cols .. "}\n\\toprule\n" .. trim(head) .. "\n\\midrule\n" .. trim(rows) ..
      "\n\\bottomrule\n\\end{tabular}"
    if not cap then return "\\begin{center}\n" .. tab .. "\n\\end{center}" end
    return "\\begin{table}\n\\centering\n\\caption" .. cap .. "\n" .. tab .. "\n\\end{table}"
  end))
end

local function clean(s)
  -- figures and other floats
  s = s:gsub("\\pandocbounded(%b{})", function(x) return x:sub(2, -2) end)
  s = s:gsub(",height=\\textheight([,%]])", "%1"):gsub("(\\includegraphics)%[keepaspectratio%]", "%1"):gsub("(\\includegraphics%[[^%]]-),keepaspectratio%]", "%1]")
  s = s:gsub("\\centering(%b{})", function(x) return "\\centering\n" .. trim(x:sub(2, -2)) .. "\n" end)
  s = tables(s)
  s = s:gsub("{(\\%l*caption%b{})}", "%1"):gsub("(\\%l*caption)(%b{})", function(cmd, x)
    x = x:gsub("^{{(\\label%b{})}", "{%1")
    local lab, txt = x:match("^{(\\label%b{})(.*)}$")
    if lab then return cmd .. "{" .. trim(txt) .. "}\n" .. lab end
  end)
  s = s:gsub("(\\begin{algo}.-)\\centering\n", "%1"):gsub("(\\begin{codelisting}.-)\\centering\n", "%1"):gsub("(\\end{%a+})%%\n", "%1\n")
  -- equations, theorems, lists
  s = s:gsub("\\begin{equation}\\phantomsection(\\label%b{}){%s*(.-)%s*}\\end{equation}",
    "\\begin{equation}%1\n%2\n\\end{equation}")
  s = s:gsub("([^\n}])\n\n(\\begin{equation})", "%1\n%2"):gsub("(\\end{equation})\n\n(%l)", "%1\n%2") -- same paragraph
  s = s:gsub("\\protect\\hypertarget%b{}{}", "")
  s = s:gsub("[ \t]*\\def\\labelenumi+{\\arabic{enumi+}%.}\n", ""):gsub("[ \t]*\\tightlist\n", ""):gsub("\\item\n%s+", "\\item ")
  -- headings
  s = s:gsub("\\bookmarksetup{startatroot}", ""):gsub("\\markboth%b{}%b{}", ""):gsub("\\markright%b{}", "")
  s = s:gsub("\\cleardoublepage%s+\\phantomsection%s+\\addcontentsline{toc}{part}%b{}%s+\\appendix", "\\appendix")
  s = s:gsub("\\chapter%*", "\\addchap"):gsub("\\section%*", "\\addsec"):gsub("\\addcontentsline{toc}{%a+}%b{}", "")
  local used = {}
  for id in s:gmatch("ref%*?{([^}]*)}") do used[id] = true end
  for id in s:gmatch("\\hyper%a+{([^}]*)}") do used[id] = true end
  for id in s:gmatch("\\hyperref%[([^%]]*)%]") do used[id] = true end
  s = s:gsub("(\\%a+%b{})\\label{([^}]*)}", function(h, id)
    if h:match("^\\%a*section") or h:match("^\\chapter") or h:match("^\\add") then
      return h .. ((id:match("^sec%-") or used[id]) and "\\label{" .. id .. "}" or "")
    end
  end)
  local i = math.min(s:find("\\part{", 1, true) or #s + 1, s:find("\\chapter{", 1, true) or #s + 1)
  s = s:sub(1, i - 1) .. "\\mainmatter\n\n" .. s:sub(i)
  -- blank lines
  for _, e in ipairs({"figure", "table", "algo", "definition", "theorem", "lemma", "corollary", "proposition", "conjecture",
      "example", "exercise", "proof", "note", "tip", "warning", "important", "caution"}) do
    s = s:gsub("(\\begin{" .. e .. "}[^\n]*)\n%s*\n", "%1\n"):gsub("\n%s*\n(\\end{" .. e .. "})", "\n%1")
  end
  s = s:gsub("\n%s*\n(\\caption)", "\n%1"):gsub("(\n\\label%b{})\n%s*\n(\\end)", "%1\n%2")
  return trim(s:gsub("\n[ \t]*\n%s*\n", "\n\n"))
end

-- Preamble: from Quarto's part keep the theorem and float names (they follow lang) of what the book uses;
-- the user's include-in-header is kept as it is
local function preamble(inc, body)
  local out, seen, style = {}, {}, ""
  if not inc then return "" end
  if pandoc.utils.type(inc) ~= "List" then inc = {inc} end
  for _, x in ipairs(inc) do
    local txt = pandoc.write(pandoc.Pandoc(pandoc.utils.type(x) == "Inlines" and pandoc.Plain(x) or x), "latex")
    local quarto = txt:find("@ifpackageloaded", 1, true) or txt:find("\\newtheorem{refremark}", 1, true)
      or txt:find("\\restylefloat", 1, true)
      or trim(txt):match("^\\makeatletter%s*\\makeatother$")
    if not quarto then out[#out + 1] = trim(txt) else
      for l in txt:gmatch("[^\n]+") do
        local env = l:match("^\\newtheorem%*?{(%w+)}") or l:match("^\\floatname{(%w+)}")
        if l:match("^\\theoremstyle") then style = l
        elseif env and not seen[env] and body:find("\\begin{" .. env .. "}", 1, true) then
          if style ~= "" and l:match("^\\newtheorem") then out[#out + 1] = style; style = "" end
          out[#out + 1] = l; seen[env] = true
        end
      end
    end
  end
  return table.concat(out, "\n")
end

function Pandoc(d)
  local o = pandoc.WriterOptions({cite_method = "natbib", wrap_text = "preserve", top_level_division = "top-level-chapter",
    number_sections = true})
  local b = clean(pandoc.write(pandoc.Pandoc(d:walk(before):walk(flat).blocks), "latex", o))
  d.meta.names = pandoc.MetaBlocks({pandoc.RawBlock("latex", preamble(d.meta["header-includes"], b))})
  d.meta["header-includes"] = nil
  b = b:gsub("SOBRECODE(%d+)X", function(i) return code[tonumber(i)] end)
  d.blocks = {pandoc.RawBlock("latex", b)}
  return d
end
