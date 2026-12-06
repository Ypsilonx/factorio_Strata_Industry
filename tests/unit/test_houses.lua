--- Jednotkové testy výběru domu k vylepšení.
local A = require("assert")
local houses = require("scripts.houses")

local CANDIDATES = {
  { key = 10, level = 2, depth = 1 },
  { key = 11, level = 1, depth = 3 },
  { key = 12, level = 1, depth = 2 },
  { key = 9, level = 1, depth = 2 },
}

return {
  { "nejnižší úroveň, pak nejmenší hloubka, pak klíč", function()
    A.eq(houses.pick(CANDIDATES, 3).key, 9, "vybraný dům")
  end },
  { "dům na úrovni města se nevylepšuje", function()
    A.eq(houses.pick({ { key = 1, level = 2, depth = 1 } }, 2), nil, "nic k vylepšení")
    A.eq(houses.upgradable(CANDIDATES, 2), 3, "pod úrovní 2 jsou tři domy")
    A.eq(houses.upgradable(CANDIDATES, 1), 0, "na úrovni 1 nic")
  end },
  { "požadavky domu bez vědy; bez surovin žádné vylepšení", function()
    local upgrade = { { type = "item", name = "red", amount = 200, science = true }, { type = "item", name = "wood", amount = 5 } }
    local list = houses.requirements(upgrade)
    A.eq(#list, 1, "jen dřevo")
    A.eq(list[1].name, "wood", "dřevo")
    A.eq(houses.requirements({ upgrade[1] }), nil, "jen věda → nic")
    A.eq(houses.requirements(nil), nil, "bez milníku")
  end },
  { "startovní surovina (starter) se na vylepšení domu nechce", function()
    local list = houses.requirements({ { type = "item", name = "wood", amount = 200, starter = true },
      { type = "item", name = "iron-plate", amount = 400 } })
    A.eq(#list, 1, "jen železo")
    A.eq(list[1].name, "iron-plate", "dřevo vynechané")
    A.eq(houses.requirements({ { type = "item", name = "wood", amount = 200, starter = true } }), nil, "jen starter → nic")
  end },
}
