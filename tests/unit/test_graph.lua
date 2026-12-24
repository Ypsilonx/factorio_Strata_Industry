--- Jednotkové testy grafu sítě města: komponenty a přiřazení měst s hloubkou.
local A = require("assert")
local graph = require("scripts.graph")

--- Sestaví uzly z hran; první písmeno H = radnice.
local function build(edges)
  local nodes = {}
  local function node(key)
    nodes[key] = nodes[key] or { kind = key:sub(1, 1) == "H" and "hall" or "house", links = {} }
    return nodes[key]
  end
  for _, edge in ipairs(edges) do
    node(edge[1]).links[edge[2]] = true
    node(edge[2]).links[edge[1]] = true
  end
  return nodes
end

return {
  { "řetěz domů dostane hloubky 1..n", function()
    local nodes = build({ { "H1", "a" }, { "a", "b" }, { "b", "c" } })
    local result = graph.assign(nodes, { { key = "H1", town = 1 } })
    A.eq(result.a.depth, 1, "a")
    A.eq(result.c.depth, 3, "c")
    A.eq(result.c.town, 1, "město")
  end },
  { "nepropojený dům nemá město", function()
    local nodes = build({ { "H1", "a" }, { "x", "y" } })
    local result = graph.assign(nodes, { { key = "H1", town = 1 } })
    A.eq(result.x, nil, "x")
  end },
  { "dva zdroje: bližší vyhrává, remíza nižší id", function()
    local nodes = build({ { "H1", "a" }, { "a", "m" }, { "m", "b" }, { "b", "H2" } })
    local result = graph.assign(nodes, { { key = "H1", town = 1 }, { key = "H2", town = 2 } })
    A.eq(result.a.town, 1, "a u H1")
    A.eq(result.b.town, 2, "b u H2")
    A.eq(result.m.town, 1, "m remíza (hloubka 2 od obou) → nižší id")
    A.eq(result.m.depth, 2, "hloubka m")
  end },
  { "radnice se BFS nepřebírá", function()
    local nodes = build({ { "H1", "a" }, { "a", "H2" } })
    local result = graph.assign(nodes, { { key = "H1", town = 1 } })
    A.eq(result.H2, nil, "cizí radnice bez města")
  end },
  { "kreslí se jen nejkratší spojení: hustý blok má kostru, dvojice domů nezůstane bez radnice", function()
    -- Chrání: a–b i c–d jsou si navzájem nejbližší, přesto musí vést spojení až k radnici.
    local nodes = build({ { "H1", "a" }, { "H1", "b" }, { "a", "b" }, { "b", "c" }, { "a", "c" }, { "c", "d" },
      { "b", "d" } })
    local gaps = { H1a = 3, H1b = 4, ab = 1, bc = 2, ac = 5, cd = 1, bd = 6 }
    local members = graph.component(nodes, "H1")
    local found = {}
    for _, edge in ipairs(graph.spanning_forest(nodes, members, function(a, b) return gaps[a .. b], 0 end)) do
      found[#found + 1] = edge.a .. edge.b
    end
    table.sort(found)
    A.eq(table.concat(found, " "), "H1a ab bc cd", "vybraná spojení")
  end },
  { "mezi budovami různých měst se spojení nekreslí", function()
    local nodes = build({ { "H1", "a" }, { "a", "b" }, { "b", "H2" } })
    nodes.H1.town, nodes.a.town, nodes.b.town, nodes.H2.town = 1, 1, 2, 2
    local edges = graph.spanning_forest(nodes, graph.component(nodes, "a"), function() return 1, 1 end)
    A.eq(#edges, 2, "H1–a a H2–b, ne a–b")
  end },
  { "komponenta", function()
    local nodes = build({ { "a", "b" }, { "b", "c" }, { "x", "y" } })
    local set = graph.component(nodes, "a")
    A.truthy(set.a and set.b and set.c, "a-b-c")
    A.eq(set.x, nil, "x mimo")
  end },
}
