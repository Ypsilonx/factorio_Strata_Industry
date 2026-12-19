-- Research Towns – vše odvozené z obsahu hry: odstranění laboratoří, úrovně podle věd, milníky, radnice, mod-data.
-- Běží až po final-fixes modů s „menším“ jménem (např. pypostprocessing), takže vidí konečný strom věd.
local levels = require("shared.levels")
local science = require("prototypes.science")
local labs = require("prototypes.labs")
local hall = require("prototypes.hall")
local specializations = require("prototypes.specializations")
local worldgen = require("shared.worldgen")

-- Hra začíná mimo Nauvis (Lignumis): hráč musí zkoumat dřív, než se k městům dostane → laboratoře zůstanou,
-- jen se nesmí stavět na Nauvisu (omezení se přidá na konci, až po vzniku radnic z kopie vanilla laboratoře).
local keep_labs = data.raw.planet and data.raw.planet[worldgen.PLANET] ~= nil
  and labs.starts_elsewhere(data.raw, worldgen.PLANET)
local lab_names = {}
if not keep_labs then
  local removed, expanded = labs.remove(data.raw, "rt-house")
  for name in pairs(removed) do lab_names[#lab_names + 1] = name end
  table.sort(lab_names)
  log("research-towns: odstraněné laboratoře: " .. table.concat(lab_names, ", "))
  log("research-towns: laboratoř rozložená na suroviny v receptech: " .. table.concat(expanded, ", "))
  -- Recyklace (od 2.1 vestavěný mod recycler) vznikla v data-updates ze starých surovin – vracela by laboratoř
  -- a labs.remove ji proto vypnul. Přegenerovat ze surovin po rozkladu.
  if mods["recycler"] then
    local recycling = require("__recycler__.recycling")
    for _, name in ipairs(expanded) do recycling.generate_recycling_recipe(data.raw.recipe[name]) end
  end
end

local bands, count = science.bands(data.raw)
local sciences = science.sciences(bands, count)
local availability = science.availability(data.raw, science.tech_levels(data.raw, bands))
local exists = science.exists_in(data.raw)

--- Vyřeší pásmo surovin pro milník level → level+1 a zaloguje výsledek.
local function milestone(level)
  local resolved, dropped = science.resolve(levels.TIERS[levels.tier_index(level, count)], availability, level, exists)
  local names = {}
  for _, req in ipairs(resolved) do names[#names + 1] = req.name .. "×" .. req.amount end
  log("research-towns: suroviny milníku " .. level .. "→" .. (level + 1) .. " (základ): " .. table.concat(names, ", ")
    .. (#dropped > 0 and (" | vynecháno: " .. table.concat(dropped, ", ")) or ""))
  return resolved
end

-- removed_labs čtou jen testy (compat: zrušit se smí jen předmět, ze kterého se staví laboratoř).
local mod_data = { level_count = count, sciences = {}, upgrade = {}, removed_labs = lab_names }
log("research-towns: " .. count .. " úrovní (věd)")
for level = 1, count do
  hall.create(level, count, sciences[level])
  mod_data.sciences[tostring(level)] = sciences[level]
  log("research-towns: úroveň " .. level .. " vědy: " .. table.concat(sciences[level], ", "))
  if level < count then
    local upgrade = levels.scaled(milestone(level), level)
    table.insert(upgrade, 1,
      { type = "item", name = science.new_at(bands, level + 1), amount = levels.SCIENCE_PACKS, science = true })
    mod_data.upgrade[tostring(level)] = upgrade
  end
end
-- Nekonečné úrovně: základ posledního pásma, runtime ho násobí milestone_scale(úroveň).
mod_data.infinite = milestone(count)

-- Specializace měst: nejpoužívanější vyrobitelné meziprodukty a recepty, kterým město dá bonus k produktivitě.
mod_data.specializations = specializations.collect(data.raw, function(key) return availability[key] ~= nil end,
  levels.SPEC_COUNT, worldgen.PLANET)
for _, entry in ipairs(mod_data.specializations) do
  log("research-towns: specializace " .. entry.type .. "/" .. entry.name .. ": " .. table.concat(entry.recipes, ", "))
end

-- Až po radnicích (hall.create kopíruje vanilla laboratoř) – ty podmínku dostat nesmí.
if keep_labs then
  data:extend({ { type = "surface-property", name = worldgen.NO_LABS_PROPERTY, default_value = 0 } })
  local planet = data.raw.planet[worldgen.PLANET]
  planet.surface_properties = planet.surface_properties or {}
  planet.surface_properties[worldgen.NO_LABS_PROPERTY] = 1
  local restricted = labs.forbid_on(data.raw, worldgen.NO_LABS_PROPERTY, "rt-")
  log("research-towns: hra začíná mimo " .. worldgen.PLANET .. ", laboratoře zůstávají, na " .. worldgen.PLANET
    .. " je nejde postavit: " .. table.concat(restricted, ", "))
  -- restricted_labs čtou jen testy.
  mod_data.restricted_labs = restricted
end

data:extend({ { type = "mod-data", name = "rt-levels", data = mod_data } })

-- Generátor mapy: posuvník Města a značky míst měst na Nauvisu.
require("prototypes.worldgen")
