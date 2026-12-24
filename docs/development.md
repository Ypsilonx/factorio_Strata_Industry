# Research Towns – vývoj

## Prostředí
- Factorio 2.1 (Steam; od modu 0.2.0, verze 0.1.x jsou pro 2.0), cesta v `tools/run-tests.sh` (proměnná `FACTORIO_EXE`).
- VSCode + sumneko.lua + FMTK (`justarandomgeek.factoriomod-debug`); ladění: `bash tools/link-mod.sh`, pak F5 („Factorio – Research Towns“).
- Lua 5.3 v PATH pro unit testy (hra běží na Lua 5.2 – v modu nepoužívat `//`).

## Struktura
Mapa modulů viz `CLAUDE.md`. `control.lua` jen napojuje události.

## Kde ladit hodnoty
| Co | Kde |
|---|---|
| Rychlost radnice (první/poslední věda) | `research-towns/shared/levels.lua` → `SPEED_FIRST`, `SPEED_LAST` |
| Domy s bonusem a podmínka povýšení | `shared/levels.lua` → `HOUSES_PER_LEVEL`, `HOUSE_LIMIT_MAX` |
| Bonus domu, strop rychlosti | `shared/levels.lua` → `house_bonus`, `SPEED_BONUS_CAP` |
| Příkon města | `shared/levels.lua` → `POWER_FIRST_MW`, `POWER_LAST_MW`, `POWER_INFINITE_GROWTH` |
| Suroviny milníků (pásma kandidátů), kusů vědy, růst množství | `shared/levels.lua` → `TIERS`, `SCIENCE_PACKS`, `MILESTONE_GROWTH` |
| Produktivita nekonečných úrovní | `shared/levels.lua` → `PRODUCTIVITY_MAX`, `PRODUCTIVITY_DECAY` |
| Průběžná spotřeba, zásoba | `shared/levels.lua` → `UPKEEP_RATE`, `HOUSE_UPKEEP_SHARE`, `UPKEEP_BUFFER_SECONDS`; ve hře startup nastavení „Násobič spotřeby surovin“ |
| Pohlcování znečištění (radnice při výzkumu, domy nejvyšší úrovně) | `shared/levels.lua` → `HALL_ABSORB_FIRST`, `HALL_ABSORB_LAST`, `HOUSE_ABSORB`; ve hře startup nastavení „Násobič pohlcování znečištění“ |
| Max. domů v sérii, dosah domů a překladišť | `shared/levels.lua` → `MAX_HOUSE_DEPTH`, `HOUSE_REACH`, `DEPOT_REACH` |
| Spojení budov: barva drátu, prověšení, úchyty na střechách, místa sloupků u radnice, od které úrovně lávka | `scripts/network.lua` → `WIRE_TINT`; `scripts/links.lua` → `SAG_MAX`, `SAG_PER_TILE`, `HOUSE_ANCHORS`, `POLE_SPOTS`, `style` |
| Interval zpracování města | `shared/levels.lua` → `TOWN_INTERVAL` |
| Krok bonusu, sloty beaconu | `shared/levels.lua` → `BONUS_STEP`, `BONUS_SLOTS` |
| Pořadí věd → úrovně (algoritmus) | `prototypes/science.lua` → `bands` |
| Recepty domu, překladišť a tabule | `prototypes/house.lua`, `prototypes/depots.lua` |
| Překladiště v Blenderu (zboží na paletách, nádrž, průzor) | `blender/rt_depots.py` → `PALLETS`, `PALLET_ITEMS`, `ITEM_SCALE`, `TANK`, `GAUGE` |
| Grafika z Blenderu (počet vzhledů, modely, paleta, světla) | `shared/levels.lua` → `VARIANTS`; `blender/rt_hall.py`, `rt_house.py`, `rt_depots.py` (modely), `rt_materials.py` → `PALETTE`, `blender/camera.toml` (projekce, světla); build `blender/build_hall.py` |
| Vzhled jako vanilla (kontrast, sytost, hrany, kouty, rez, mech, tašky) | `blender/camera.toml` → `[sun]`, `[fill]`, `[world]` `strength`, `[grade]` `saturation`, `contrast`; `blender/rt_materials.py` → `PALETTE_SATURATION`, `EDGE_HIGHLIGHT`, `EDGE_LIGHTEN`, `CREVICE_DEPTH`, `RUST`, `MOSS`, `ROOF_TINTS`, `GROUND_TINT` |
| Textury ze hry (terén, sprity strojů, stíny) | `blender/rt_terrain.py` → `TERRAINS`; `blender/rt_sprites.py` → `MACHINES`, `SHADOWS`, `SHADOW_ALPHA`, `CARD_LIFT`; stín budov na spritech `blender/rt_render.py` → `CARD_SHADOW`, `CARD_TILT_DEG`; vyznění stínů u okraje `fade_edges` |
| Rozložení radnice (domy, statky, stromy, bedny) | `blender/rt_hall.py` → `ERA_SITES`, `ERA_RESERVE`, `POLE_CLEAR`, `FREE_TREES`, `FARM_MIN_ZONE`, `CHEST_SCALE`, `MAX_HOUSES` |
| Ruina (cena obnovy, vzhled trosek) | `shared/levels.lua` → `REPAIR_SHARE`; `blender/rt_ruin.py` → `GONE`, `KEEP`, `STUMP`, `CHARRED`, `RUBBLE_*`; render `build_hall.py --ruin N --install` |
| Specializace měst (počet materiálů, bonus za úroveň, strop, klesající přínos) | `shared/levels.lua` → `SPEC_COUNT`, `SPEC_START_LEVEL`, `SPEC_STEP`, `SPEC_TOWN_MAX`, `SPEC_DECAY`, `SPEC_MAX`; ve hře mapové nastavení „Síla specializací měst“ (za běhu); výběr materiálů `prototypes/specializations.lua` |
| Noční světla (barva, dosah, síla, od jaké tmy; sloučení svítidel) | `scripts/lights.lua` → `STYLE`, `MIN_DARKNESS`; pozice generuje `blender/build_hall.py --lights` (nebo `--install`) do `shared/night_lights.lua`, sloučení `LIGHT_CLUSTER` |
| Kouř z komínů zkoumající radnice (interval, druh, rozptyl) | `scripts/smoke.lua` → `TICKS`, `NAME`, `SPREAD`; místa komínů generuje `blender/build_hall.py --lights` (`SMOKE_OBJECTS`) do `shared/night_lights.lua` |
| Panel radnice: slotů na řádek, šířka progress baru | `scripts/gui.lua` → `SLOT_COLUMNS`, `BAR_WIDTH` |
| Rozmístění měst, dar, objevení, první město | `shared/worldgen.lua` → `TOWN_CELL_BASE`, `TOWN_CELL_MAX`, `TOWN_CELL_MARGIN`, `TOWN_SITE_WINDOW`, `TOWN_SPAWN_CLEAR`, `TOWN_NEST_CLEAR`, `TOWN_PLAYER_CLEAR`, `DISCOVERY_RADIUS`, `GIFT_SHARE`, `FIRST_TOWN_*`, barva na mapě `MAP_COLOR` |
| Spojení budov (chodník, šňůra, praporky, lucerny, lávky) | `scripts/network.lua` → `PATH_COLOR`, `PATH_WIDTH`, `ROPE_COLOR`, `ROPE_SHADOW_OFFSET`, `LANTERN_COLOR`, `WALKWAY_LAYER`; tvar a styl podle úrovně `scripts/links.lua` → `SAG_*`, `ANCHOR`, `FLAG_*`, `style`; textura lávek `blender/build_hall.py` → `skywalk_model` |
| Barva popisků města | `scripts/towns.lua` → `LABEL_COLOR` |

## Grafika (Blender)

Sprity vznikají skriptem `blender/build_hall.py` (headless, z kořene repa), přepínače viz docstring skriptu:

```
"C:/STEAM/steamapps/common/Blender/blender.exe" -b --factory-startup --python blender/build_hall.py -- --variant 3 --draft
```

- `--draft` rychlý náhled → `blender/renders/preview-*.png` (den, noc, vedle vanilla budov); výpis „jas, kontrast,
  stíny, světla, sytost“ srovnávej s vanilla (kontrast ~0,20, sytost ~0,4).
- `--install` zapíše vrstvy (base, light, shadow) a ikony do modu.
- `--scene hall|house N` jen postaví scénu v otevřeném Blenderu přes MCP (prohlížení modelu, bez renderu;
  doladění barev a stín na spritech ze hry vznikají až při skládání vrstev, v náhledu Blenderu nejsou).
- Textury a sprity ze hry se čtou z instalace Factoria a skládají do `blender/renders/sprites` (necommituje se).

## Kompatibilita
- Vědy, suroviny milníků i laboratoře se odvozují z `data.raw` v `data-final-fixes.lua`; v `create.log` je vidět
  výsledek (řádky `research-towns: …`).
- Cizí recepty s laboratoří jako surovinou (např. skleník ze simply-greenhouse) dostanou místo ní suroviny receptu
  laboratoře (`labs.remove`, log `laboratoř rozložená na suroviny v receptech`); recyklace (od 2.1 mod
  `recycler`, odemyká ji výzkum recycling) se pro ně přegeneruje. Hlídá compat kontrola „žádný neskrytý recept nemá laboratoř jako surovinu“.
- `info.json` má volitelnou závislost `? pypostprocessing` – Py si v něm teprve dopočítává prerekvizity výzkumů,
  náš final-fixes musí běžet až po něm (jinak skončí všechny vědy na úrovni 1).
- Stejně `? Krastorio2-spaced-out` – K2SO ve final-fixes nastaví výzkumu `automation-science-pack` spouštěč
  „vyrob laboratoř“, přidá výzkum `kr-laboratory` a skryje `kr-basic-tech-card`. Factorio řadí mody podle hloubky
  závislostí (K2SO → Krastorio2 → base je hlubší než my), takže bez závislosti běžel po nás. Obecně hlídají
  compat kontroly „žádný výzkum se nespouští … laboratoře“ a „každou vědu radnic jde vyrobit …“.
- Ověřeno 2026-10-05 (Factorio 2.0.77), plán 1b (úroveň = věda), unit 53/53, vanilla 37/37, Space Age 37/37:
  - Bob's (17 modů `bob*`): odstraněno `lab`, `bob-burner-lab`, `bob-lab-2`, `bob-lab-alien`; 16 úrovní; compat 5/5.
  - `pymodpack`: odstraněno `lab`; 11 úrovní; milníky bez vynechání; compat 5/5.
  - Space Age: odstraněno `lab`, `biolab`; 12 úrovní (modrá na úrovni 4, planetární vědy 8–12).
  - Vanilla: 7 úrovní (vojenská věda je úroveň 3 před modrou – podle stromu, potvrzeno).
  - Krastorio 2 zatím neověřeno (není staženo).
- Ověřeno 2026-10-06, plán 2a (města na mapě), unit 68/68, vanilla 52/52, Space Age 52/52, worldgen 1/1:
  Bob's (17 modů) compat 6/6, `pymodpack` compat 6/6 – posuvník Města a značky na Nauvisu vzniknou,
  první město se umístilo (v `create.log` chybí „první město se nepodařilo umístit“).
- Ověřeno 2026-10-07, plány 2b–2d (znečištění, ruiny, specializace), unit 83/83, vanilla 64/64, Space Age 64/64:
  Bob's (17 modů) compat 6/6, `pymodpack` compat 6/6. Specializace: vanilla ocel, železo, obvody, kola, měď,
  trubky, kabely, LDS; Space Age totéž s litím a wolfram; Bob's titan, hliník, nitinol, kobaltová kola…;
  Py bedding, malé díly, ocel, plasty, obvody (barely vyřazené jako obaly kapalin).
- Ověřeno 2026-10-23, port na Factorio 2.1.23: unit 84/84, vanilla 67/67, Space Age 67/67, Bob's 3.0 (16 modů `bob*`)
  compat 7/7 (16 úrovní), `pymodpack` 3.1 compat 7/7. Změny 2.1: recyklace v modu `recycler`, kategorie receptu jen
  `categories`, vědy typu `item` (specializace je vyřazují podle surovin výzkumů), kapaliny `get_fluid`/`remove_fluid(1, …)`.
- Ověřeno 2026-12-19 (Factorio 2.1.25), oprava Krastoria 2 (předmět laboratoře = `place_result` laboratoř, ne výsledek
  vytěžení – vrak lodi K2 dával železo a obvody): unit 88/88, vanilla 71/71, Space Age 71/71, compat 8/8 s Bob's 3.0
  (17 modů), Angel's 2.1 (`angelsbioprocessing` + závislosti, 8 úrovní), Krastorio 2 2.1.4 (11 úrovní), `pymodpack`
  3.1 (Py 3.1.9 se na 2.1.25 už načte, 11 úrovní), Lignumis 2.13.4, Rubia 0.69.163. Log `research-towns:` je proti
  stavu před opravou beze změny u všech sestav kromě Krastoria (jen ty laboratoře, milníky a specializace, které chyba
  rozbila).
- Ověřeno 2026-12-19, pořadí věd (klíč = max(první použití, odemčení receptu vědy + 1)): unit 89/89, vanilla 71/71,
  Space Age 71/71, compat 8/8 všech 8 sestav. Beze změny vanilla, SA, Angel's, Krastorio 2, Py, Rubia. Změna záměrně:
  Bob's (toolbelt-2/3/4 používají modrou, adv. logistickou a utility vědu v hloubce 9–11, recepty se odemykají
  v hloubce 17–20) → červená, zelená, vojenská, modrá, production, adv. logistická, utility; Lignumis
  (`active-noise-cancelling` používá vesmírnou vědu před jejím odemčením) → utility před vesmírnou.
- Ověřeno 2026-12-19, start mimo Nauvis (`labs.starts_elsewhere` – výzkum s `unlock-space-location` = nauvis →
  laboratoře zůstávají, `surface-property` `rt-town-research` = 1 na Nauvisu a podmínka `max 0` na cizích
  laboratořích): unit 91/91, vanilla 72/72, Space Age 72/72, compat 9/9 všech 8 sestav, logy beze změny kromě
  Lignumisu (laboratoře ponechány, specializace: přibylo dřevo-řezivo a cihly, protože recepty laboratoří se
  už nerozkládají). Sonda: `can_place_entity` (ruční stavba) laboratoře na Lignumisu true, na Nauvisu false.
- Ověřeno 2026-12-19, povrch měst smazaný jiným modem (Lignumis volá `clear()` na Nauvisu ve svém `on_init`):
  záznamy uklidí `on_object_destroyed` (se zpožděním – v ticku 1 ještě 5 mrtvých měst, v ticku 121 žádné),
  `on_surface_cleared` nastaví `storage.first_town_pending`, první město postaví `on_player_changed_surface`
  (Lignumis hráče teleportuje k (2, 2)). Nové compat kontroly „na startu jde zkoumat první vědu“ a „povrch měst
  smazaný …“ (`remote arrive`); unit 91/91, vanilla 74/74, Space Age 74/74, compat 11/11 všech 8 sestav, logy
  beze změny.
- Ověřeno 2026-12-19, specializace jen z receptů vyrobitelných na Nauvisu (`surface_conditions` proti
  `planet.surface_properties`, chybějící vlastnost = `default_value` surface-property): unit 92/92, vanilla 74/74,
  Space Age 74/74, compat 11/11 všech 8 sestav; logy beze změny kromě Rubie (ze specializace železa vypadl
  `biorecycle-bacteria-A-firearm-magazine`).
- Revize kódu 0.2.2 (2026-12-19), opravy: `forbid_on` nemění sdílenou tabulku `surface_conditions` cizího modu;
  `worldgen.apply_start_elsewhere` – save z 0.2.1 s Lignumisem dostane `reset_technology_effects` a čekání na první
  město (ověřeno: save 0.2.1 s vyzkoumaným `wood-science-pack` → po aktualizaci `wood-lab` odemčený, čekání
  nastavené); hráč stojící na smazaném Nauvisu dostane první město hned. Unit 92/92, vanilla 74/74, SA 74/74,
  Lignumis compat 11/11, log beze změny.
- Ověřeno 2026-12-20 (Factorio 2.1.25), 0.2.3 – `? Krastorio2-spaced-out`: unit 92/92, vanilla 76/76, Space Age
  76/76, worldgen 1/1, compat 13/13 s K2SO 2.0.19 (15 úrovní, úroveň 1 = červená věda; bez opravy 3 selhání),
  Krastorio2 2.1.4, Bob's 3.0, `pymodpack` 3.1, Angel's 2.1 (8 úrovní), Lignumis 2.13.4 (14), Rubia 0.69.163 (14).
  Ostatní sestavy K2SO nenačítají, pořadí final-fixes se u nich nemění.
- Ověřeno 2026-12-24 (Factorio 2.1.28), 0.2.4 – jen vykreslení spojení, odvozování beze změny: unit 92/92, vanilla
  77/77, Space Age 77/77, worldgen 1/1, compat 13/13 všech 7 sestav (verze a počty úrovní jako u 0.2.3). Save z 0.2.3
  se načte a spojení se překreslí na drát.
- Ověřeno 2026-12-24 (Factorio 2.1.28), 0.2.5 – vzhled drátů (`prototypes/wire.lua`, výřezy grafiky ze hry): unit 93/93,
  vanilla 78/78, Space Age 78/78, worldgen 1/1, compat 13/13 všech 7 sestav, snímky ze hry.
- **Regresní porovnání logů:** před změnou odvozování uložit řádky `research-towns:` z `.test-run/<varianta>/create.log`
  každé sestavy, po změně porovnat (bez řádku `Checksum`, ten se mění s každou úpravou modu).

## Testy
- `bash tools/run-unit.sh` – čistá logika.
- `bash tools/run-tests.sh vanilla` a `space-age` – integrační testy.
- `bash tools/run-tests.sh mods <mod>…` – kompatibilita (jen `cases/compat.lua`). Mody, které nejsou
  v `%APPDATA%/Factorio/mods`, stáhne `bash tools/fetch-mods.sh <mod>…` (i se závislostmi, release pro 2.1)
  do `.test-run/mods-cache`, kde je `run-tests.sh` najde sám. Krastorio: `Krastorio2` a `Krastorio2-spaced-out`.
- `bash tools/run-tests.sh worldgen` – pomalý test minima měst (nejnižší četnost, 3 seedy, ~1,5 min);
  2026-10-06: 25 / 31 / 30 měst do 1 500 dlaždic.
- Náhled mapy s modem (po `run-tests.sh vanilla`): `factorio --config .test-run/vanilla/config.ini
  --mod-directory .test-run/vanilla/mods --generate-map-preview preview.png --map-gen-seed 123`.

## Vydání na portál
- Před vydáním: unit, vanilla, Space Age, `worldgen` a compat (Bob's, Angel's, Krastorio2, Krastorio2-spaced-out, `pymodpack`, Lignumis,
  Rubia) zelené + regresní porovnání logů (viz Kompatibilita), ruční kontrola níže, `version`
  v `info.json` a sekce v `changelog.txt`.
- API klíč: výchozí `~/.factorio-api-key/all_api_key.txt`, jiný přes `FACTORIO_API_KEY_FILE`.
- `bash tools/publish.sh --new --dry-run` – kontroly bez odeslání; `--new` první vydání (založí mod, nastaví
  kategorii, licenci, tagy, titul, shrnutí z `info.json` a popis z `docs/mod-portal.md`), bez přepínače nová
  verze, `--details` nová verze + údaje. Kategorie, licence a tagy jsou nahoře v `tools/publish.sh`.
- Obrázky na stránku modu: `bash tools/portal-images.sh` nahraje `docs/screenshots/*.png` v pořadí podle jména
  (01–05 rendery z Blenderu, 06–09 snímky ze hry; co už na portálu je, znovu nenahrává). Zdrojový kód a domovská stránka
  na portálu: `SOURCE_URL` v `tools/publish.sh` (GitHub).

## Ruční kontrola ve hře (headless ji neověří)
1. Nová hra, `/rt-create-town` (admin) – radnice 15×15 s popiskem a jménem, popisek i na mapě.
2. Postavit dům u radnice – chodník se vykreslí; dům daleko – ikona varování. V Alt režimu číslo úrovně nad domem;
   po vylepšení domu se zvýší.
3. Otevřít radnici – panel vpravo: úroveň, domy, elektřina, milník s ikonami, tlačítko Povýšit neaktivní.
4. Přejmenovat město v panelu (Enter) – změní se popisek.
5. Bez městské rozvodny: panel „Chybí městská rozvodna …“, stav radnice (okno entity) „Chybí městská rozvodna“ místo
   „zakázáno skriptem“. Rozvodna bez elektřiny → záhlaví „Nedostatek elektřiny: X / Y MW“ s progress barem, stav
   „Nedostatek elektřiny“; s elektřinou zkoumá. V okně elektrické sítě (klik na sloup) je spotřeba jako „Město (výzkum)“
   s ikonou radnice; spotřebič není ve Factoriopedii.
6. Dodat milník (vč. zelené vědy) + 4 domy → Povýšit → radnice změní barvu, panel ukazuje úroveň 2; domy si drží vlastní úroveň.
7. Výzkum „Automation science pack“ se spustí vyrobením domu.
8. Panel radnice: úroveň s počtem věd, produktivita (jen nad poslední vědou), domy k vylepšení s požadavky,
   suroviny jako sloty (číslo = kolik chybí, splněné zeleně, tooltip „Dodáno X / Y“ pod popupem suroviny), spotřeba
   jako sloty (číslo = za minutu, tooltip se zásobou, červeně když dojde). Záhlaví „Další úroveň“ a „Domy k vylepšení“
   s progress barem a procenty vpravo – nic se nepřekrývá. Při plném bonusu domů hláška „Domy dávají plný bonus“.
9. Městská tabule: okno s volbou režimu (Radnice / Dům / Spotřeba), signály v obvodové síti (připojit lampu nebo
   kombinátor; Spotřeba = celá zásoba na 5 minut; signály postupu úrovně a domu v %), Shift+klik kopíruje režim
   na jinou tabuli, plán (blueprint) s tabulí si pamatuje režim. Taky: přeplánovat plán v knihovně
   (Znovu vybrat oblast) si režim zachová; Shift+klik z obyčejného kombinátoru na tabuli – signály tabule se hned
   obnoví; přiřadit sekci tabule do logistické skupiny – tabule ji odpojí a skupina u jiných kombinátorů zůstane.
10. Nastavení modů → Startup: „Násobič spotřeby surovin“ (0 vypne spotřebu).
11. Tipy a triky: kategorie Research Towns s aktualizovanými texty (úrovně, spotřeba, tabule).
12. Nad poslední vědou (`/c remote.call("research-towns", "set_level", <id>, 8)`): Povýšit v panelu – okno zůstane
    otevřené a panel ukáže novou úroveň a produktivitu.
13. Nová mapa: v okně generátoru posuvník „Města“, v náhledu mapy oranžové čtverečky měst; četnost mění jejich počet.
14. Start hry: první město 100–200 dlaždic od přistání, partnerské, se jménem na mapě.
15. Dojít k cizímu městu: zpráva s GPS, značka na mapě, panel radnice (jde neutrální radnici otevřít?) ukazuje dar;
    překladiště u radnice dar sebere, po dodání zpráva o partnerství, radnice začne zkoumat s elektřinou, domy se
    připojí.
16. Rozehraný save bez měst (mod přidaný později): po načtení přibudou města i první město.
17. Grafika radnice: 5 vzhledů (`/c remote.call("research-towns", "set_level", <id>, N)`), výběr sedí na areál 15×15,
    stín doprava dolů, okna svítí jen při výzkumu, ikona v panelu.
18. Domy: vzhled podle úrovně domu 1–5 (chalupa → činžák), okna svítí v noci, ikona předmětu domu.
    Noční světla (`/c game.player.surface.daytime = 0.5`): okolí oken, luceren, lamp a ohně radnice i domů
    je osvětlené, světla sedí na svítidlech spritu a po povýšení domu / města se vymění (žádná nezůstanou viset).
19. Spojení: úroveň města 1–2 černý drát (z izolátorů na rozích střech, u radnice ze sloupku; po vylepšení domu
    se úchyt posune na novou střechu), u hustě postavených domů jen nejkratší spojení (kostra),
    3–4 dřevěná lávka, 5 prosklená lávka (leží na zemi pod budovami, natočená po směru spojení); nic nepřekáží chůzi ani stavbě pásů.
20. Překladiště: sklad 2×2 se zbožím ze hry na paletách (výběr i dosah 2×2), nádrž s domkem obsluhy, ventily
    a pákami – kapalina je vidět v průzoru na plášti nádrže, potrubí se připojí v rozích, rozvodna s rozsvíceným
    oknem, barevná tabule s erbem – dráty se připínají na levý sloupek, kontrolka svítí v lucerně;
    ikony v inventáři odpovídají modelům.
21. Ruina: zničit radnici (`/c game.player.selected.die()` s myší na radnici) – na místě trosky stejného vzhledu
    (bez střech, sutiny), zpráva s odkazem, popisek „(trosky, úroveň N)“, panel ukazuje cenu obnovy, rozvodny
    neodebírají, trosky nejdou zničit ani vytěžit; po dodání materiálu přes překladiště radnice stejné úrovně
    a zpráva o obnově, domy i postup milníku zůstaly.
22. Specializace: panel radnice ukazuje materiál s ikonou, bonus města a celkový bonus síly (u cizího města „jako
    partner +X %“); sousední města mají různé; v okně receptu (např. železné pláty) je vidět bonus produktivity;
    po zničení radnice bonus zmizí, po obnově se vrátí.
23. Městská rozvodna: připoj ji drátem ke své síti – město má elektřinu; odpoj drát (klasická rozvodna ji dál
    přikrývá plochou) – město elektřinu nemá. Najetí myší na dům nebo radnici ukáže chodníky sítě města, bez
    najetí nejsou vidět.
24. Kouř: radnice, která zkoumá, kouří z komínů (ve dne i v noci); bez vědy nebo elektřiny kouř přestane.
    Městská rozvodna nehučí.
25. Přepínač **Vylepšovat domy** v panelu radnice (nad „Domy k vylepšení“, jen u partnerského města): odškrtnout →
    záhlaví „Vylepšování domů je vypnuté“, sloty domů zmizí, překladiště nebere suroviny na domy, tabule v režimu Dům
    posílá nuly; zaškrtnout → vylepšování pokračuje s dřívějším postupem. Stav drží i po zavření okna a uložení.
26. Port 2.1: save z 0.1.1 (Factorio 2.0) se načte ve 2.1 – města, domy, překladiště, tabule a panel radnice zůstanou;
    překladiště kapalin odebírá kapalinu; přepínač domů je zaškrtnutý.
27. Lignumis (hra začíná na jiné planetě): na Lignumisu jde postavit dřevěnou i obyčejnou laboratoř a zkoumat;
    po letu na Nauvis vznikne první partnerské město 100–200 dlaždic od přistání; laboratoř (i dřevěná z vraku)
    na Nauvisu nejde postavit – tooltip ukáže podmínku „Výzkum dělají města“; radnice zkoumá normálně.
