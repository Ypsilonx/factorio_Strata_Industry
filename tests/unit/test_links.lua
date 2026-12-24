--- Jednotkové testy tvaru spojení budov města: prověšený drát, lávky.
local A = require("assert")
local links = require("scripts.links")

return {
  { "drát vede z bodu do bodu a uprostřed je prověšený dolů", function()
    local points = links.wire({ x = 0, y = 0 }, { x = 4, y = 0 })
    A.eq(#points, 9, "4 dlaždice po WIRE_STEP = 8 úseků")
    A.eq(points[1].x, 0, "začátek")
    A.eq(points[#points].x, 4, "konec")
    local middle = points[5]
    A.truthy(middle.y > 0.1, "prověšení dolů (y roste na obrazovce dolů): " .. middle.y)
    A.truthy(middle.y <= links.SAG_MAX + 1e-9, "nejvýš SAG_MAX")
  end },
  { "drát se chytá na stranách obrácených k sobě, ne uprostřed budov", function()
    local left, right = { x = 0, y = 0 }, { x = 4, y = 0 }
    A.truthy(links.house_anchor(left, 1, right).x > 1, "levý dům pravým rohem")
    A.truthy(links.house_anchor(right, 1, left).x < 3, "pravý dům levým rohem")
    local below = { x = 0, y = 4 }
    A.eq(links.house_anchor(left, 1, below).x, links.house_anchor(below, 1, left).x, "nad sebou po stejné straně")
    A.truthy(links.pole_base(left, { x = -12, y = 0 }).x < -5, "sloupek na straně druhé budovy")
  end },
  { "styl spojení podle vzhledu města: drát, dřevěná lávka, prosklená lávka", function()
    A.eq(links.style(1), "wire", "osada")
    A.eq(links.style(2), "wire", "automatizace")
    A.eq(links.style(3), "wood", "logistika")
    A.eq(links.style(4), "wood", "chemie")
    A.eq(links.style(5), "glass", "město vědy")
  end },
  { "lávka: úseky po celých dlaždicích, natočení po směru spojení", function()
    local segments = links.walkway({ x = 0, y = 0 }, { x = 3.5, y = 0 })
    A.eq(#segments, 4, "3,5 dlaždice → 4 úseky")
    A.truthy(math.abs(segments[1].length - 3.5 / 4) < 1e-9, "délka úseku")
    A.truthy(math.abs(segments[1].center.x - 3.5 / 8) < 1e-9, "střed prvního úseku")
    A.eq(segments[1].orientation, 0, "na východ = bez natočení")
    local down = links.walkway({ x = 0, y = 0 }, { x = 0, y = 2 })
    A.truthy(math.abs(down[1].orientation - 0.25) < 1e-9, "na jih (dolů) = čtvrt otáčky po směru hodin")
    local west = links.walkway({ x = 0, y = 0 }, { x = -1, y = 0 })
    A.truthy(math.abs(west[1].orientation - 0.5) < 1e-9, "na západ = půl otáčky")
  end },
}
