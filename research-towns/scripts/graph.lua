--- Čistá logika grafu sítě města: uzly = radnice a domy, vazby = visuté chodníky.
local M = {}

--- Množina klíčů dosažitelných ze startu po vazbách (celá komponenta).
--- @param nodes table<any, {links: table<any, true>}>
--- @return table<any, true>
function M.component(nodes, start)
  local seen, queue, head = { [start] = true }, { start }, 1
  while queue[head] do
    local key = queue[head]
    head = head + 1
    for other in pairs(nodes[key].links) do
      if nodes[other] and not seen[other] then
        seen[other] = true
        queue[#queue + 1] = other
      end
    end
  end
  return seen
end

--- Vícezdrojové BFS od radnic: každý dosažitelný dům dostane město nejbližší radnice a hloubku
--- (radnice = 0). Remízu vyhraje radnice dřív v `roots` (volající řadí podle id města).
--- Přes cizí radnici se nepokračuje.
--- @param roots { {key: any, town: integer} }
--- @return table<any, {town: integer, depth: integer}>
function M.assign(nodes, roots)
  local result, queue, head = {}, {}, 1
  for _, root in ipairs(roots) do
    if nodes[root.key] and not result[root.key] then
      result[root.key] = { town = root.town, depth = 0 }
      queue[#queue + 1] = root.key
    end
  end
  while queue[head] do
    local key = queue[head]
    head = head + 1
    local here = result[key]
    for other in pairs(nodes[key].links) do
      local node = nodes[other]
      if node and node.kind ~= "hall" and not result[other] then
        result[other] = { town = here.town, depth = here.depth + 1 }
        queue[#queue + 1] = other
      end
    end
  end
  return result
end

--- Vazby, které se vykreslí: minimální kostra (Kruskal) každé skupiny propojených budov téhož města. Každá budova
--- je tak připojená nejkratším spojením a zbytek vazeb hustě postavených domů se nekreslí. (Jen „každý ke svému
--- nejbližšímu“ by nestačilo – dvojice blízkých domů by zůstala bez spojení k radnici.)
--- @param members table<any, true> uzly, mezi kterými se vybírá
--- @param measure fun(a: any, b: any): number?, number? mezera mezi okraji a vzdálenost středů (při shodě mezer);
---   nil = vazbu nekreslit
--- @return { a: any, b: any }[] vybrané vazby (a < b)
function M.spanning_forest(nodes, members, measure)
  local edges = {}
  for key in pairs(members) do
    for other in pairs(nodes[key].links) do
      if key < other and members[other] and nodes[key].town == nodes[other].town then
        local gap, distance = measure(key, other)
        if gap then edges[#edges + 1] = { a = key, b = other, gap = gap, distance = distance } end
      end
    end
  end
  -- Úplné pořadí (až po klíče), aby byl výběr stejný u všech hráčů a po každém přepočtu.
  table.sort(edges, function(x, y)
    if x.gap ~= y.gap then return x.gap < y.gap end
    if x.distance ~= y.distance then return x.distance < y.distance end
    if x.a ~= y.a then return x.a < y.a end
    return x.b < y.b
  end)
  local parent, result = {}, {}
  local function root(key)
    while parent[key] do
      local up = parent[key]
      if parent[up] then parent[key] = parent[up] end
      key = up
    end
    return key
  end
  for _, edge in ipairs(edges) do
    local ra, rb = root(edge.a), root(edge.b)
    if ra ~= rb then
      parent[ra] = rb
      result[#result + 1] = { a = edge.a, b = edge.b }
    end
  end
  return result
end

return M
