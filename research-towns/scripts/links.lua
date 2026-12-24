--- Čistá logika vzhledu spojení budov města (prověšený drát, od vyšších úrovní lávka na zemi).
--- Pozice jsou v dlaždicích mapy; y roste dolů (jako na obrazovce), takže prověšení přičítá k y.
--- Vykreslení (rendering) dělá scripts/network.lua, které vazby se kreslí, vybírá scripts/graph.lua.
local M = {}

--- atan2: hra běží na Lua 5.2 (math.atan2), unit testy na Lua 5.3 (math.atan se dvěma argumenty).
local atan2 = math.atan2 or math.atan

--- Počet úseků drátu, největší prověšení a prověšení na dlaždici délky.
M.WIRE_SEGMENTS = 10
M.SAG_MAX = 0.6
M.SAG_PER_TILE = 0.08
--- Výška úchytu drátu nad středem budovy (dlaždice na obrazovce): střechy domu, radnice.
M.ANCHOR = { house = 1.3, hall = 2.4 }
--- Body prověšeného drátu z a do b (segments + 1 bodů).
--- @param a { x: number, y: number }
--- @param b { x: number, y: number }
--- @return { x: number, y: number }[]
function M.wire(a, b, segments)
  local length = math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
  local sag = math.min(M.SAG_MAX, length * M.SAG_PER_TILE)
  local points = {}
  for i = 0, segments do
    local t = i / segments
    points[#points + 1] = { x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t + sag * 4 * t * (1 - t) }
  end
  return points
end

--- Styl spojení podle vzhledu města (levels.variant): černý drát (osada, automatizace), dřevěná lávka
--- (logistika, chemie), prosklená lávka (město vědy).
--- @return "wire"|"wood"|"glass"
function M.style(variant)
  if variant >= 5 then return "glass" end
  if variant >= 3 then return "wood" end
  return "wire"
end

--- Úseky visuté lávky z a do b: celé dlaždice (textura se neroztahuje víc než o pár procent), každý se středem,
--- délkou a natočením pro rendering.draw_sprite (orientace 0 = sprite na východ, po směru hodin; y dolů).
--- @return { center: { x: number, y: number }, length: number, orientation: number }[]
function M.walkway(a, b)
  local dx, dy = b.x - a.x, b.y - a.y
  local length = math.sqrt(dx * dx + dy * dy)
  local count = math.max(1, math.ceil(length - 1e-9))
  local orientation = (atan2(dy, dx) / (2 * math.pi)) % 1
  local segments = {}
  for i = 1, count do
    local t = (i - 0.5) / count
    segments[i] = { center = { x = a.x + dx * t, y = a.y + dy * t }, length = length / count,
      orientation = orientation }
  end
  return segments
end

return M
