# Plán: start mimo Nauvis (Lignumis), pořadí věd, specializace (Rubia) – 0.2.2

**Cíl:** Lignumis jde hrát od startu, pořadí věd vydrží „ujeté“ výzkumy z modpacků, specializace neobsahují
recepty, které na Nauvisu nejdou vyrobit. **Vanilla, Space Age, Bob's, Angel's, Krastorio 2 a Pyanodon
zůstanou beze změny**: odvozené výstupy (pásma věd, milníky, specializace, zrušené laboratoře) jsou stejné jako
před změnou.

**Hotovo, když:** diff logů data stage proti baseline je u šesti základních sestav prázdný, Lignumis prošel
novou kontrolou „na startu jde zkoumat“ a po odemčení Nauvisu tam vzniká partnerské město.

## Klíčová rozhodnutí

| Rozhodnutí | Důvod |
|---|---|
| Režim „start mimo Nauvis“ se pozná v data stage: existuje použitelný výzkum s efektem `unlock-space-location` = `nauvis` | Obecné (Lignumis, any-planet-start…), ve vanille/SA/overhaulech takový výzkum není → beze změny |
| V tomto režimu se laboratoře neruší; na Nauvisu je zakáže vlastní `surface-property` `rt-towns` (Nauvis = 1, cizí laboratoře `surface_conditions` max 0) | Zákaz hlídá engine: hráč, roboti, duchové i blueprinty; žádné runtime události |
| Klíč pořadí vědy = max(hloubka prvního výzkumu, který ji používá; hloubka výzkumu, který odemyká její recept) | Čisté řazení „podle závislostí“ by nic nezměnilo: dnešní řazení podle nejdelšího řetězu závislosti už splňuje. Chyba z hlášení vzniká, když nějaký výzkum používá vědu dřív, než jde vyrobit. Ve standardních hrách je věda odemčená dřív, než se poprvé použije → stejný výsledek |
| Specializace: vyřadit recepty, jejichž `surface_conditions` Nauvis nesplňuje | Rubia: `biorecycle-…` jen na Rubii; ve vanille bez podmínek → beze změny |

## Tasky

1. **Baseline:** stáhnout chybějící verze pro 2.1 (Angel's, Krastorio2, novější Py) do `.tmp/dl-mods`, spustit
   `vanilla`, `space-age`, `mods bob…`, `mods angels…`, `mods Krastorio2`, `mods pymodpack`, uložit řádky
   `research-towns:` z `create.log` do `.tmp/baseline/<sestava>.txt`. Ověření: šest souborů s pásmy (Py jen
   pokud se na 2.1.25 načte).
1b. **Krastorio 2 (nalezeno při baseline):** `labs.lab_items` bral výsledky vytěžení laboratoře → vrak lodi K2
   „zrušil“ železo, kabely, kola, obvody. Nově jen předměty s `place_result` = laboratoř; compat kontrola přes
   `mod_data.removed_labs`. Ověření: unit + diff baseline (změnit se smí jen K2).
2. **Pořadí věd:** `prototypes/science.lua` – `M.unlock_depths(raw, depths) → table<pack, integer>`, `M.bands`
   použije max obou. Unit test s falešným stromem (věda použitá dřív, než jde vyrobit). Ověření: unit + diff
   baseline prázdný.
3. **Laboratoře mimo Nauvis:** `prototypes/labs.lua` – `M.starts_elsewhere(raw) → boolean`,
   `M.forbid_on(raw, property)` (podmínka na cizí laboratoře; radnice/ruiny ne); `data-final-fixes.lua` volí
   `remove` nebo `forbid_on`; `surface-property` + hodnota na Nauvisu; locale en+cs. Unit testy. Ověření: unit +
   diff baseline prázdný + Lignumis compat.
4. **Nauvis smazaný jiným modem:** `on_surface_cleared` → vyřadit města Nauvisu ze `storage`, první město
   znovu, až se na Nauvis dostane hráč (`on_player_changed_surface`) nebo se tam vygeneruje spawn. Nová
   kontrola v `compat.lua`: „na startu jde zkoumat“ (existuje dostupný výzkum, jehož vědy umí postavitelná
   laboratoř nebo radnice). Ověření: Lignumis compat + vanilla.
5. **Specializace:** `prototypes/specializations.lua` – filtr receptů podle `surface_conditions` proti
   vlastnostem Nauvisu (výchozí hodnoty ze `surface-property`). Ověření: unit + diff baseline + Rubia compat.
6. **Vydání 0.2.2:** changelog (Compatibility: Lignumis, Rubia), `docs/mod-portal.md`, `docs/development.md`
   (s čím ověřeno), STATUS. Plné testy podle CLAUDE.md.

## Body napojení

- **Stage:** vše v `data-final-fixes` (po Lignumisu i `pypostprocessing`); Lignumis závisí na `PlanetsLib` –
  pořadí final-fixes ověřit v `create.log`.
- **Prototypy:** `surface-property` `rt-towns` (`default_value = 0`), `data.raw.planet.nauvis.surface_properties`;
  `surface_conditions` jen na cizí `lab` – pozor, aby je nedostaly naše radnice a ruiny (taky typ `lab`).
- **Locale:** `[surface-property-name] rt-towns` en i cs (ukazuje se v tooltipu „nelze postavit“).
- **Runtime:** `on_surface_cleared` (Lignumis volá `clear()` na Nauvisu ve svém `on_init`, tedy před naším) a
  `on_player_changed_surface`; `storage.worldgen_done` dnes zabrání opakování → upravit.
- **Starý save:** `on_configuration_changed` – mrtvá města (neplatná radnice) uklidit; laboratoře, které už ve
  světě stojí, zůstávají.
- **Kompatibilita:** Lignumis mění strom podle startup nastavení – hlášené pořadí věd zatím nereprodukováno.
- **Testy:** unit (science, labs, specializations), `vanilla` + `space-age`, `mods lignumis`, `mods rubia`,
  baseline diff šesti sestav.
