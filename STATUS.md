# Stav projektu

Aktualizováno: 2026-12-19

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

- 0.2.2 podle `docs/plans/2026-12-19-start-mimo-nauvis.md`: hotové kroky 1 (baseline logů 8 sestav v `.tmp/baseline`,
  po každém kroku aktualizovaná), 1b (Krastorio 2 – vrak lodi „rušil“ železo a obvody; commitnuto), 2 (pořadí věd
  podle odemčení receptu – záměrně změnilo Bob's a Lignumis) a 3 (start mimo Nauvis: laboratoře zůstávají, na
  Nauvisu zakázané přes `surface-property`). Kroky 2 a 3 necommitnuté.

## Další krok

1. Plán krok 4: Nauvis smazaný jiným modem (`on_surface_cleared`) → první město znovu, až tam hráč dorazí;
   compat kontrola „na startu jde zkoumat“.
2. Ruční kontrola 0.2.1 ve hře: ikona ve jméně (popisek, mapa, chart tag), dřevo není ve spotřebě ani u domů.

## Otevřené otázky / slepé uličky

- **Lignumis 2.13.4 (2026-12-19): softlock na startu.** Hráč začíná na Lignumisu, Nauvis je smazaný a zamčený,
  my rušíme i `wood-lab` → po spouštěcím výzkumu `wood-science-pack` nejde nic zkoumat (0 laboratoří, 0 měst;
  ověřeno sondou za běhu). Obecné kontroly `compat.lua` prošly 7/7 – tohle nehlídají. Pořadí věd z hlášení
  hráče (červená, dřevo, zemědělská, modrá, zelená) se s výchozím nastavením nepotvrdilo (vyšlo dřevo, pára,
  červená, zelená, vojenská, modrá…) – asi jiná nastavení nebo mody.
- Rubia 0.69.163: data v pořádku (7/7, pořadí věd rozumné); ve specializaci železa je recept
  `biorecycle-bacteria-A-firearm-magazine`, který jde vyrobit jen na Rubii (`surface_conditions`).
  Hlášení „znečištěné recepty“ zatím nereprodukováno.

- Spotřebič města `rt-power-load` už není `hidden` (kvůli oknu elektrické sítě) – pokud by se nevhodně ukazoval
  v nabídkách entit (filtry plánovačů), řešit jinak.
- Název složky repa / GitHubu `factorio_Strata_Industry` neodpovídá modu `research-towns` – přejmenování na `factorio_research-towns` odloženo (postup: paměť `~/.claude/projects/…`, junction `link-mod.sh`, GitHub + `remote set-url`, `SOURCE_URL` v `tools/publish.sh`, `docs/mod-portal.md`, cesty ve skillu `factorio-mod`, smazat `.test-run`).
- ❌ Dvě kapaliny v překladišti kapalin – zamítnuto kvůli složitosti, zůstává jeden vstup.
