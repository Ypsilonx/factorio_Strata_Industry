--- Obecné kontroly platné s jakýmkoli overhaul modem (pouští je i `tools/run-tests.sh mods …`).
local levels = require("__research-towns__/shared/levels")
local worldgen = require("__research-towns__/shared/worldgen")
local H = require("helpers")

--- Množina z pole.
local function set(list)
  local result = {}
  for _, value in ipairs(list) do result[value] = true end
  return result
end

--- Vědy, které přijímá radnice dané vědecké úrovně.
local function inputs(tier)
  return prototypes.entity[levels.hall_name(tier)].lab_inputs
end

--- Existuje předmět/kapalina požadavku?
local function exists(req)
  return (req.type == "fluid" and prototypes.fluid[req.name] or prototypes.item[req.name]) ~= nil
end

return {
  { name = "radnice všech úrovní existují a každá další přidá právě jednu vědu", steps = { { ticks = 1, run = function()
    local count = H.level_count()
    H.check(count >= 2, "jen " .. count .. " úroveň")
    local previous
    for tier = 1, count do
      local proto = prototypes.entity[levels.hall_name(tier)]
      H.check(proto and proto.type == "lab", "chybí radnice " .. tier)
      if previous then H.check(#proto.lab_inputs == previous + 1, "úroveň " .. tier .. " nepřidala jednu vědu") end
      previous = #proto.lab_inputs
    end
    H.check(prototypes.entity[levels.hall_name(count + 1)] == nil, "radnice nad počtem věd")
  end } } },
  { name = "úroveň 1 přijímá nejvýš polovinu věd nejvyšší úrovně", steps = { { ticks = 1, run = function()
    -- Hlídá pořadí final-fixes: když pásma vzniknou před dopočtem stromu overhaulu, skončí skoro vše na úrovni 1.
    local first, top = #inputs(1), #inputs(H.level_count())
    H.check(first * 2 <= top, "úroveň 1: " .. first .. " věd, nejvyšší: " .. top)
  end } } },
  { name = "nejvyšší radnice umí všechny vědy výzkumů", steps = { { ticks = 1, run = function()
    local top = set(inputs(H.level_count()))
    for name, tech in pairs(prototypes.technology) do
      if tech.enabled and not tech.hidden then
        for _, ingredient in pairs(tech.research_unit_ingredients) do
          H.check(top[ingredient.name], "věda " .. ingredient.name .. " výzkumu " .. name .. " není v žádné úrovni")
        end
      end
    end
  end } } },
  { name = "žádný výzkum neodemyká laboratoř", steps = { { ticks = 1, run = function()
    if H.levels_data().restricted_labs then return end -- start mimo Nauvis: laboratoře zůstávají
    for name, tech in pairs(prototypes.technology) do
      for _, effect in pairs(tech.effects) do
        if effect.type == "unlock-recipe" then
          for _, product in pairs(prototypes.recipe[effect.recipe].products) do
            local item = prototypes.item[product.name]
            local result = item and item.place_result
            H.check(not (result and result.type == "lab"), "výzkum " .. name .. " odemyká laboratoř " .. product.name)
          end
        end
      end
    end
  end } } },
  { name = "žádný výzkum se nespouští výrobou ani stavbou laboratoře", steps = { { ticks = 1, run = function()
    -- Chrání: Krastorio 2 Spaced Out v 0.2.2 – jeho final-fixes po nás nastavil automation-science-pack
    -- na výrobu laboratoře, kterou jsme zrušili → červená věda nešla nikdy odemknout.
    if H.levels_data().restricted_labs then return end -- start mimo Nauvis: laboratoře zůstávají
    -- ItemIDFilter / EntityIDFilter přichází jako tabulka s name.
    local function id(value) return type(value) == "table" and value.name or value end
    for name, tech in pairs(prototypes.technology) do
      local trigger = tech.research_trigger
      local item = trigger and trigger.type == "craft-item" and prototypes.item[id(trigger.item)]
      local entity = (item and item.place_result)
        or (trigger and trigger.type == "build-entity" and prototypes.entity[id(trigger.entity)])
      if entity and entity.type == "lab" then
        H.check(false, "výzkum " .. name .. " se spouští laboratoří " .. entity.name)
      end
    end
  end } } },
  { name = "každou vědu radnic jde vyrobit a chce ji aspoň jeden výzkum", steps = { { ticks = 1, run = function()
    -- Chrání: Krastorio 2 Spaced Out v 0.2.2 – kr-basic-tech-card skryl a vyřadil z výzkumů až po nás,
    -- radnice úrovně 1 ji dál chtěly.
    local used = {}
    for _, tech in pairs(prototypes.technology) do
      if tech.enabled and not tech.hidden then
        for _, ingredient in pairs(tech.research_unit_ingredients) do used[ingredient.name] = true end
      end
    end
    for _, pack in ipairs(inputs(H.level_count())) do
      H.check(not prototypes.item[pack].hidden, "věda " .. pack .. " je skrytá")
      H.check(used[pack], "vědu " .. pack .. " nechce žádný výzkum")
    end
  end } } },
  { name = "start mimo Nauvis: cizí laboratoře nejdou postavit na Nauvisu, radnice bez omezení", steps = { { ticks = 1, run = function()
    -- Chrání: Lignumis v 0.2.1 – zrušené laboratoře a hráč na startovní planetě bez možnosti zkoumat.
    local restricted = H.levels_data().restricted_labs
    if not restricted then return end
    H.check(#restricted > 0, "žádná omezená laboratoř")
    H.check(game.surfaces[worldgen.PLANET].get_property(worldgen.NO_LABS_PROPERTY) > 0, "Nauvis nemá vlastnost")
    for _, name in ipairs(restricted) do
      local found = false
      for _, condition in pairs(prototypes.entity[name].surface_conditions or {}) do
        found = found or (condition.property == worldgen.NO_LABS_PROPERTY and condition.max == 0)
      end
      H.check(found, "laboratoř " .. name .. " nemá podmínku")
    end
    for _, condition in pairs(prototypes.entity[levels.hall_name(1)].surface_conditions or {}) do
      H.check(condition.property ~= worldgen.NO_LABS_PROPERTY, "radnice má podmínku")
    end
  end } } },
  { name = "na startu jde zkoumat první vědu (partnerské město nebo postavitelná laboratoř)", steps = { { ticks = 1, run = function()
    -- Chrání: Lignumis v 0.2.1 – Nauvis smazaný, laboratoře zrušené, hráč na startovní planetě nemohl zkoumat.
    for _, t in ipairs(remote.call("research-towns", "list_towns")) do
      if t.state == "partner" then return end
    end
    local first = set(inputs(1))
    local buildable = {}
    for _, recipe in pairs(prototypes.recipe) do
      if not recipe.hidden then
        for _, product in pairs(recipe.products) do
          local item = product.type == "item" and prototypes.item[product.name]
          if item and item.place_result then buildable[item.place_result.name] = true end
        end
      end
    end
    for name, lab in pairs(prototypes.get_entity_filtered({ { filter = "type", type = "lab" } })) do
      if buildable[name] then
        for _, pack in ipairs(lab.lab_inputs) do
          if first[pack] then return end
        end
      end
    end
    H.check(false, "žádné partnerské město ani postavitelná laboratoř pro vědu úrovně 1")
  end } } },
  { name = "povrch měst smazaný jiným modem: záznamy uklizené, první město po příchodu hráče", steps = { { ticks = 120, run = function()
    -- on_object_destroyed po smazání povrchu chodí se zpožděním (v ticku 1 ještě 5 mrtvých měst).
    H.check(remote.call("research-towns", "stale_towns") == 0, "města s neexistující radnicí")
    if not remote.call("research-towns", "first_town_pending") then return end
    remote.call("research-towns", "arrive", worldgen.PLANET, "player")
    local partner = false
    for _, t in ipairs(remote.call("research-towns", "list_towns")) do
      partner = partner or (t.state == "partner" and t.surface == worldgen.PLANET)
    end
    H.check(partner, "po příchodu na " .. worldgen.PLANET .. " nevzniklo první město")
    H.check(not remote.call("research-towns", "first_town_pending"), "čekání na první město nezrušeno")
  end } } },
  { name = "zrušené jsou jen předměty, ze kterých se staví laboratoř", steps = { { ticks = 1, run = function()
    -- Chrání: Krastorio 2 v 0.2.1 – vrak lodi (laboratoř) dával železo, mod skryl recepty železa a obvodů.
    for _, name in ipairs(H.levels_data().removed_labs) do
      local item = prototypes.item[name]
      local result = item and item.place_result
      H.check(result and result.type == "lab", "zrušen předmět " .. name .. ", který není laboratoř")
    end
  end } } },
  { name = "žádný neskrytý recept nemá laboratoř jako surovinu", steps = { { ticks = 1, run = function()
    if H.levels_data().restricted_labs then return end -- start mimo Nauvis: laboratoře zůstávají
    for name, recipe in pairs(prototypes.recipe) do
      if not recipe.hidden then
        for _, ingredient in pairs(recipe.ingredients) do
          local item = ingredient.type == "item" and prototypes.item[ingredient.name]
          local result = item and item.place_result
          H.check(not (result and result.type == "lab"), "recept " .. name .. " chce laboratoř " .. ingredient.name)
        end
      end
    end
  end } } },
  { name = "milník chce vědu další úrovně a existující suroviny", steps = { { ticks = 1, run = function()
    local data, count = H.levels_data(), H.level_count()
    for level = 1, count - 1 do
      local upgrade = data.upgrade[tostring(level)]
      H.check(upgrade and #upgrade > 1, "úroveň " .. level .. " nemá milník se surovinami")
      local here, next_level, sciences = set(inputs(level)), set(inputs(level + 1)), 0
      for _, req in ipairs(upgrade) do
        H.check(exists(req), "surovina " .. req.name .. " neexistuje")
        if req.science then
          sciences = sciences + 1
          H.check(next_level[req.name] and not here[req.name], "věda milníku " .. level .. ": " .. req.name)
        end
      end
      H.check(sciences == 1, "milník " .. level .. " má " .. sciences .. " věd")
    end
    H.check(#data.infinite > 0, "nekonečný milník je prázdný")
    for _, req in ipairs(data.infinite) do H.check(exists(req), "surovina " .. req.name .. " neexistuje") end
  end } } },
  { name = "generátor mapy: posuvník Města a značka místa města na Nauvisu", steps = { { ticks = 1, run = function()
    H.check(prototypes.autoplace_control[worldgen.CONTROL], "chybí autoplace-control " .. worldgen.CONTROL)
    local site = prototypes.entity[worldgen.SITE]
    H.check(site and site.autoplace_specification, "značka nemá autoplace")
    local mgs = game.surfaces.nauvis.map_gen_settings
    H.check(mgs.autoplace_controls[worldgen.CONTROL], "Nauvis nemá posuvník Města")
    H.check(mgs.autoplace_settings.entity.settings[worldgen.SITE], "Nauvis nerozmísťuje značky")
    H.check(prototypes.entity["rt-town-hall-1"].map_color, "radnice nemá barvu na mapě")
  end } } },
}
