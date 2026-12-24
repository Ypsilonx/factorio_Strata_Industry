# Stav projektu

Aktualizováno: 2026-12-24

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
- Vydáno 0.2.2 (2026-12-19, tag `v0.2.2`, podle hlášení hráčů s Lignumisem a Rubií): oprava Krastoria 2 (vrak lodi
  „rušil“ železo a obvody), pořadí věd podle odemčení receptu (změnilo Bob's – toolbelty), start mimo Nauvis
  (Lignumis: laboratoře zůstávají, na Nauvisu zakázané; první město po příchodu; savy 0.2.1 opravené),
  specializace jen z receptů vyrobitelných na Nauvisu (Rubia). Revize kódu – 3 nálezy opravené. Testy 2.1.25:
  unit 92/92, vanilla 74/74, Space Age 74/74, compat 11/11 (Bob's, Angel's, Krastorio2, Py 3.1.9, Lignumis,
  Rubia), worldgen 1/1; ruční kontrola ve hře nebyla.

- Vydáno 0.2.3 (2026-12-20, tag `v0.2.3`): Krastorio 2 Spaced Out – softlock na startu (jeho final-fixes běžel po
  nás), oprava `? Krastorio2-spaced-out`, 2 nové obecné compat kontroly, `tools/fetch-mods.sh` (cache cizích modů).

- Vydáno 0.2.4 (2026-12-24, tag `v0.2.4`): mezi budovami se kreslí jen nejkratší spojení (minimální kostra,
  `graph.spanning_forest`), místo šňůry s praporky černá čára.
- Vydáno 0.2.5 (2026-12-24, tag `v0.2.5`): čára nahrazená drátem ze hry (`prototypes/wire.lua`) – izolátory na rozích
  střech, sloupek u radnice. Vzhled schválený podle snímků ze hry, na portálu 4 nové obrázky. Testy na 2.1.28
  kompletní (viz `docs/development.md`).

## Rozpracováno

- Nic.

## Další krok

1. Hráči s K2SO odpovědět, pokud se to ještě nestalo (příčina, oprava v 0.2.3, smazat jeho patch, hranice kompatibility).
2. Ruční kontrola ve hře: Lignumis (bod 27 checklistu v `docs/development.md`), 0.2.1 (ikona ve jméně, dřevo).
3. Hráčům s Lignumisem / Rubií odpovědět na portálu (co je opravené v 0.2.2; u Rubie poprosit o seznam modů
   a snímek – „znečištěné recepty“ nereprodukováno).

## Otevřené otázky / slepé uličky

- ❌ Spojení budov jako jednoduchá čára (`draw_line`) mezi středy budov (0.2.4) – ošklivé. Změny vzhledu před vydáním
  vždy ukázat na snímcích ze hry a nechat schválit.
- **Lignumis 2.13.4 (2026-12-19): softlock na startu – opraveno v 0.2.2 (kroky 3–4).** Hráč začíná na Lignumisu, Nauvis je smazaný a zamčený,
  my rušíme i `wood-lab` → po spouštěcím výzkumu `wood-science-pack` nejde nic zkoumat (0 laboratoří, 0 měst;
  ověřeno sondou za běhu). Obecné kontroly `compat.lua` prošly 7/7 – tohle nehlídají. Pořadí věd z hlášení
  hráče (červená, dřevo, zemědělská, modrá, zelená) se s výchozím nastavením nepotvrdilo (vyšlo dřevo, pára,
  červená, zelená, vojenská, modrá…) – asi jiná nastavení nebo mody.
- Rubia 0.69.163: specializace bez receptů jen pro Rubii – opraveno v 0.2.2. Hlášení „znečištěné recepty“ jinak
  nereprodukováno – hráče požádat o seznam modů a snímek.

- Spotřebič města `rt-power-load` už není `hidden` (kvůli oknu elektrické sítě) – pokud by se nevhodně ukazoval
  v nabídkách entit (filtry plánovačů), řešit jinak.
- Název složky repa / GitHubu `factorio_Strata_Industry` neodpovídá modu `research-towns` – přejmenování na `factorio_research-towns` odloženo (postup: paměť `~/.claude/projects/…`, junction `link-mod.sh`, GitHub + `remote set-url`, `SOURCE_URL` v `tools/publish.sh`, `docs/mod-portal.md`, cesty ve skillu `factorio-mod`, smazat `.test-run`).
- ❌ Dvě kapaliny v překladišti kapalin – zamítnuto kvůli složitosti, zůstává jeden vstup.
