--- Čistá logika vzhledu spojení budov města (prověšený drát, od vyšších úrovní lávka na zemi).
--- Pozice jsou v dlaždicích mapy; y roste dolů (jako na obrazovce), takže prověšení přičítá k y.
--- Vykreslení (rendering) dělá scripts/network.lua, které vazby se kreslí, vybírá scripts/graph.lua.
local M = {}

--- atan2: hra běží na Lua 5.2 (math.atan2), unit testy na Lua 5.3 (math.atan se dvěma argumenty).
local atan2 = math.atan2 or math.atan

--- Nejdelší úsek drátu (dlaždice), největší prověšení a prověšení na dlaždici délky.
M.WIRE_STEP = 0.5
M.SAG_MAX = 0.7
M.SAG_PER_TILE = 0.12
--- Úchyt drátu na domě: roh střechy nad průčelím podle vzhledu domu (x = vzdálenost od osy domu, y od středu;
--- dlaždice na obrazovce, odečteno ze spritů house-N-base.png).
M.HOUSE_ANCHORS = {
  { x = 1.2, y = -0.95 }, { x = 1.2, y = -0.95 }, { x = 1.15, y = -1.05 }, { x = 1.15, y = -1.75 },
  { x = 1.15, y = -2.5 },
}
--- Místa pro sloupek na pozemku radnice (od středu): volná zem u okraje, ne střechy ani stroje. Odečteno ze spritů
--- hall-1/2-base.png – vyšší vzhledy mají místo drátů lávky.
M.POLE_SPOTS = {
  { x = 7.1, y = -2.6 }, { x = 7.1, y = 3.6 }, { x = 7.1, y = 6.9 }, { x = 4, y = 7.1 }, { x = -4, y = 7.1 },
  { x = -6.2, y = 7.1 }, { x = -7.1, y = 4.6 }, { x = -7.1, y = -2.8 }, { x = -7.2, y = -4.6 }, { x = 7.2, y = -7 },
}
--- Výška izolátoru nad patou sloupku.
M.POLE_HEIGHT = 2.55
--- Domy posunuté do strany méně než o tolik dlaždic jsou nad sebou – drát visí po stejné straně obou domů.
M.SIDE_MIN = 1.5

--- Úchyt drátu na domě: roh střechy na straně obrácené k druhé budově (nad sebou stojící domy pravý roh).
--- @param position { x: number, y: number } střed domu
--- @param variant integer vzhled domu (levels.house_variant)
--- @param other { x: number, y: number } střed druhé budovy
--- @return { x: number, y: number }
function M.house_anchor(position, variant, other)
  local spot = M.HOUSE_ANCHORS[variant]
  local side = other.x - position.x <= -M.SIDE_MIN and -1 or 1
  return { x = position.x + side * spot.x, y = position.y + spot.y }
end

--- Pata sloupku u radnice: volné místo pozemku nejblíž druhé budově.
--- @param position { x: number, y: number } střed radnice
--- @param other { x: number, y: number } střed druhé budovy
--- @return { x: number, y: number }
function M.pole_base(position, other)
  local best, best_distance
  for _, spot in ipairs(M.POLE_SPOTS) do
    local x, y = position.x + spot.x, position.y + spot.y
    local distance = (other.x - x) ^ 2 + (other.y - y) ^ 2
    if not best or distance < best_distance then best, best_distance = { x = x, y = y }, distance end
  end
  return best
end

--- Body prověšeného drátu z a do b, úseky nejvýš WIRE_STEP dlouhé.
--- @param a { x: number, y: number }
--- @param b { x: number, y: number }
--- @return { x: number, y: number }[]
function M.wire(a, b)
  local length = math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
  local segments = math.max(4, math.ceil(length / M.WIRE_STEP))
  local sag = math.min(M.SAG_MAX, length * M.SAG_PER_TILE)
  local points = {}
  for i = 0, segments do
    local t = i / segments
    points[#points + 1] = { x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t + sag * 4 * t * (1 - t) }
  end
  return points
end

--- Úsek mezi dvěma body pro rendering.draw_sprite: střed, délka a natočení (0 = sprite na východ, po směru hodin).
--- @return { center: { x: number, y: number }, length: number, orientation: number }
function M.segment(a, b)
  local dx, dy = b.x - a.x, b.y - a.y
  return { center = { x = (a.x + b.x) / 2, y = (a.y + b.y) / 2 }, length = math.sqrt(dx * dx + dy * dy),
    orientation = (atan2(dy, dx) / (2 * math.pi)) % 1 }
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
