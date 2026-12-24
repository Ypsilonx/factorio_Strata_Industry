--- Sprity drátu mezi budovami města: výřezy grafiky ze hry (drát, dřevěný sloup a jeho izolátor). Kreslí je
--- scripts/network.lua přes rendering.draw_sprite, nic z toho není entita.
local POLE = "__base__/graphics/entity/small-electric-pole/small-electric-pole"

data:extend({
  -- Vodorovný střed prověšeného drátu, půl dlaždice (32 px, scale 0.5) – skript ho natahuje na délku úseku.
  { type = "sprite", name = "rt-wire", filename = "__core__/graphics/copper-wire.png", x = 208, y = 88, width = 32,
    height = 4, scale = 0.5, flags = { "no-crop" } },
  { type = "sprite", name = "rt-wire-pole", filename = POLE .. ".png", width = 72, height = 220, scale = 0.5,
    shift = { 1.5 / 32, -42.5 / 32 } },
  { type = "sprite", name = "rt-wire-pole-shadow", filename = POLE .. "-shadow.png", width = 256, height = 52,
    scale = 0.5, shift = { 51 / 32, 3 / 32 } },
  -- Bílý izolátor z levého konce ramene sloupu.
  { type = "sprite", name = "rt-wire-insulator", filename = POLE .. ".png", x = 3, y = 26, width = 13, height = 17,
    scale = 0.5, shift = { 0, 0.08 } },
})
