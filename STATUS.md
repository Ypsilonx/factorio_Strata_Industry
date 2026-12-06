# Stav projektu

Aktualizováno: 2026-12-06

## Cíl

Udržovat vydaný mod (0.2.x pro Factorio 2.1, 0.1.x zůstává pro 2.0) a sbírat zpětnou vazbu hráčů; další funkce
viz `ROADMAP.md`.

## Hotovo

- Vydáno 0.1.0 (2026-10-07) a 0.1.1 (2026-10-12) pro Factorio 2.0.
- Vydáno 0.2.0 (2026-10-23, tag `v0.2.0`) pro Factorio 2.1: port (recycler, `categories`, vědy typu item, fluid API),
  přepínač „Vylepšovat domy“, stav radnice (`custom_status`), ukazatel příkonu v panelu, spotřeba města v okně sítě.
- Vydáno 0.2.1 (2026-12-06, podle zpětné vazby hráčů): dřevo jen jako startovní surovina (příznak `starter`
  v `TIERS` – ne v údržbě ani vylepšení domů), rich text ve jméně města + přepis chart tagu při přejmenování,
  nové shrnutí na portálu (dohledatelnost) a tag `fluids`. Testy 2.1.25: unit 87/87, vanilla 70/70,
  Space Age 70/70, Bob's 3.0 compat 7/7, worldgen 1/1; `pymodpack` neověřen (viz níže); ruční kontrola ve hře
  nebyla.

## Rozpracováno

- Nic.

## Další krok

1. Ruční kontrola 0.2.1 ve hře: ikona ve jméně (popisek, mapa, chart tag), dřevo není ve spotřebě ani u domů.
2. `run-tests.sh mods pymodpack`, až Py opraví načítání na 2.1.25.
3. Krastorio 2 (`run-tests.sh mods Krastorio2`) – až bude verze pro 2.1.

## Otevřené otázky / slepé uličky

- Pyanodon 3.1.8 (`pyalienlife`) se na Factoriu 2.1.25 nenačte ani bez našeho modu („vessel“ pipe: Layers
  variation count mismatch) – chyba Py, ne naše; compat test Py zatím nejde spustit.
- Spotřebič města `rt-power-load` už není `hidden` (kvůli oknu elektrické sítě) – pokud by se nevhodně ukazoval
  v nabídkách entit (filtry plánovačů), řešit jinak.
- Název složky repa / GitHubu `factorio_Strata_Industry` neodpovídá modu `research-towns` – přejmenování na `factorio_research-towns` odloženo (postup: paměť `~/.claude/projects/…`, junction `link-mod.sh`, GitHub + `remote set-url`, `SOURCE_URL` v `tools/publish.sh`, `docs/mod-portal.md`, cesty ve skillu `factorio-mod`, smazat `.test-run`).
- ❌ Dvě kapaliny v překladišti kapalin – zamítnuto kvůli složitosti, zůstává jeden vstup.
