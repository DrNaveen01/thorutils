-- Run before citeproc. Keep the original Cite nodes and their metadata.
local function movable(x)
  if not x or x.t ~= "Cite" then return false end
  for _, c in ipairs(x.citations) do
    if c.mode == "AuthorInText" then return false end
  end
  return true
end

local function gap(x)
  return x and (x.t == "Space" or x.t == "SoftBreak")
end

function Inlines(xs)
  local out = pandoc.List()
  for _, x in ipairs(xs) do
    if x.t == "Str" and x.text == "." and movable(out[#out]) then
      -- Find the start of a run such as [@a] [@b].
      local first = #out
      while first > 1 do
        local j = first - 1
        while gap(out[j]) do j = j - 1 end
        if not movable(out[j]) then break end
        first = j
      end
      while gap(out[first - 1]) do first = first - 1 end
      if first > 1 then
        out:insert(first, x)
      else
        out:insert(x)
      end
    else
      out:insert(x)
    end
  end
  return out
end
