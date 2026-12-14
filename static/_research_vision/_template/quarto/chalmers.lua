-- chalmers.lua: Beamer-like helpers for the Chalmers reveal.js theme
--   # Section             -> centred small-caps section slide (\heading)
--   ::: {.popup .fragment} -> pop-up over a faded slide (\popup)
--   [@a; @b]{.slidecite}   -> full references at the bottom of the slide (\slidecite)
--   last-slide: "..."      -> purple closing slide with emblem (\lastslide); false to disable
--   short-title: "..."     -> title shown in the footer (\insertshorttitle)

local stringify = pandoc.utils.stringify
local here = PANDOC_SCRIPT_FILE:match("(.*/)") or "./"

local function html_escape(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function author_name(a)
  if a == nil then return "" end
  if pandoc.utils.type(a) == "List" then a = a[1] end
  if type(a) == "table" and a.name ~= nil then return stringify(a.name) end
  return stringify(a)
end

-- ---- Slide citations ----

local function format_refs(cites, meta)
  if #cites == 0 or meta.bibliography == nil then return nil end
  local m = {
    bibliography = meta.bibliography,
    csl = pandoc.MetaString(here .. "slidecite.csl"),
    nocite = pandoc.MetaInlines(cites),
    ["link-citations"] = false,
    lang = pandoc.MetaString("de"),  -- non-English: keeps BibTeX titles as written (as biblatex does)
  }
  local ok, doc = pcall(pandoc.utils.citeproc, pandoc.Pandoc({}, pandoc.Meta(m)))
  if not ok then
    io.stderr:write("chalmers.lua: slidecite failed: " .. tostring(doc) .. "\n")
    return nil
  end
  local paras = {}
  doc:walk({
    Div = function(d)
      if d.identifier:match("^ref%-") then
        paras[#paras + 1] = pandoc.Para(pandoc.utils.blocks_to_inlines(d.content))
      end
    end,
  })
  return pandoc.Div(paras, { class = "slidecite-refs" })
end

local function process_slide(blocks, meta)
  local cites = {}
  local slide = pandoc.Div(blocks):walk({
    Span = function(s)
      if s.classes:includes("slidecite") then
        s:walk({ Cite = function(c) cites[#cites + 1] = c end })
        return {}
      end
    end,
  })
  local out = slide.content
  local refs = format_refs(cites, meta)
  if refs then out:insert(refs) end
  return out
end

local function is_boundary(b)
  return (b.t == "Header" and b.level <= 2) or b.t == "HorizontalRule"
end

-- ---- Last slide ----

local function last_slide(meta)
  local msg = meta["last-slide"]
  if msg == false or (msg ~= nil and stringify(msg) == "false") then return {} end
  msg = msg ~= nil and stringify(msg) or "Thanks, questions?"
  local author = meta["short-author"] and stringify(meta["short-author"]) or author_name(meta.author)
  local contact = meta.contact and stringify(meta.contact) or ""
  local html = string.format([[
<p class="message">%s</p>
<img class="emblem" src="_template/assets/figures/chalmers_emblem_white.svg" alt="Chalmers emblem">
<p class="last-footer"><span>%s</span><span>%s</span></p>]],
    html_escape(msg), html_escape(author), html_escape(contact))
  return {
    pandoc.Header(2, {}, pandoc.Attr("last-slide", { "chalmers-last" },
      { ["background-color"] = "#472CBE", visibility = "uncounted" })),
    pandoc.RawBlock("html", html),
  }
end

-- ---- Main ----

function Pandoc(doc)
  local meta = doc.meta

  local short = meta["short-title"] or meta.title
  if short ~= nil and quarto ~= nil then
    quarto.doc.include_text("in-header",
      '<meta name="chalmers-short-title" content="' .. html_escape(stringify(short)) .. '">')
  end

  -- Split into slides to attach the slide citations
  local out, current = pandoc.List(), pandoc.List()
  local function flush()
    if #current > 0 then out:extend(process_slide(current, meta)) end
    current = pandoc.List()
  end
  for _, b in ipairs(doc.blocks) do
    if is_boundary(b) then
      flush()
      out:insert(b)
    else
      current:insert(b)
    end
  end
  flush()

  out:extend(last_slide(meta))
  doc.blocks = out
  return doc
end

function Header(h)
  if h.level == 1 then h.classes:insert("chalmers-section") end
  return h
end

function Div(d)
  -- Pandoc turns a div that starts with a heading into a <section>, which reveal.js treats as a
  -- slide: an HTML comment in front keeps it a div whose title is a plain <h3>
  local first = d.content[1]
  if first and first.t == "Header" and first.level > 2 then
    d.content:insert(1, pandoc.RawBlock("html", "<!-- title -->"))
  end
  if d.classes:includes("popup") then
    d.content = { pandoc.Div(d.content, { class = "popup-box" }) }
    return d
  end
  return d
end

return {
  { Header = Header, Div = Div },
  { Pandoc = Pandoc },
}
