#!/usr/bin/env bash
# Spustí integrační testy v headless Factoriu: vytvoří mapu s modem a testovacím modem,
# odsimuluje ticky a vyhodnotí řádky RT-TEST z logu.
# Použití: tools/run-tests.sh [vanilla|space-age]   (cestu k Factoriu lze změnit proměnnou FACTORIO_EXE)
#          tools/run-tests.sh mods <mod> [<mod>…]   kompatibilita s jinými mody (např. pymodpack, boblogistics):
#            mody i jejich povinné závislosti se vezmou v nejvyšší verzi ze složky MODS_SOURCE
#            (výchozí %APPDATA%/Factorio/mods) a spustí se jen obecné kontroly z cases/compat.lua.
#          tools/run-tests.sh worldgen               pomalý test počtu měst (nejnižší četnost, okruh 1500)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FACTORIO="${FACTORIO_EXE:-C:/STEAM/steamapps/common/Factorio/bin/x64/factorio.exe}"
VARIANT="${1:-vanilla}"
shift || true
RUN="$ROOT/.test-run/$VARIANT"
RUN_W="$(cygpath -m "$RUN")"
MODS_SOURCE="${MODS_SOURCE:-$APPDATA/Factorio/mods}"
MODS_CACHE="${MODS_CACHE:-$ROOT/.test-run/mods-cache}"

rm -rf "$RUN"
mkdir -p "$RUN/mods" "$RUN/write-data"
cp -r "$ROOT/research-towns" "$RUN/mods/research-towns"
cp -r "$ROOT/tests/research-towns-tests" "$RUN/mods/research-towns-tests"

# recycler (od 2.1) uvádět výslovně – vestavěný mod, který v mod-list.json chybí, hra potichu zapne.
declare -A BUILTIN=([base]=true [elevated-rails]=false [quality]=false [recycler]=false [space-age]=false)
EXTRA=()
[ "$VARIANT" = "space-age" ] && BUILTIN=([base]=true [elevated-rails]=true [quality]=true [recycler]=true [space-age]=true)

# Vypíše info.json ze zipu modu. Systémový bsdtar místo unzip – ten v Git Bash nemusí být a závislosti by tiše chyběly.
zip_info() {
  local tar=/c/Windows/System32/tar.exe zip entry
  zip="$(cygpath -w "$1")"
  entry="$("$tar" -tf "$zip" | tr -d '\r' | grep -E '^[^/]+/info\.json$')"
  "$tar" -xOf "$zip" "$entry"
}

# Zkopíruje nejvyšší verzi modu ze složky MODS_SOURCE a rekurzivně jeho povinné závislosti.
declare -A SEEN=()
add_mod() {
  local name="$1"
  [ -n "${SEEN[$name]:-}" ] && return 0
  SEEN[$name]=1
  if [ -n "${BUILTIN[$name]:-}" ]; then
    BUILTIN[$name]=true
    [ "$name" = "space-age" ] && BUILTIN[quality]=true && BUILTIN[elevated-rails]=true
    # quality i space-age závisí na recycler.
    [ "$name" = "space-age" ] || [ "$name" = "quality" ] && BUILTIN[recycler]=true
    return 0
  fi
  [ "$name" = "core" ] && return 0
  local zip
  zip="$(ls "$MODS_SOURCE"/"${name}"_*.zip 2>/dev/null | grep -E "/${name}_[0-9.]+\.zip$" | sort -V | tail -1 || true)"
  # Co hráč nemá stažené, vezme se z cache tools/fetch-mods.sh.
  [ -z "$zip" ] && zip="$(ls "$MODS_CACHE"/"${name}"_*.zip 2>/dev/null | grep -E "/${name}_[0-9.]+\.zip$" | sort -V | tail -1 || true)"
  if [ -z "$zip" ]; then echo "Mod $name není v $MODS_SOURCE ani v $MODS_CACHE (stáhni: tools/fetch-mods.sh $name)"; exit 1; fi
  cp "$zip" "$RUN/mods/"
  EXTRA+=("$name")
  # Povinné závislosti: bez prefixu ?, (?), ! a ~ (ten je povinný, jen nemění pořadí načítání);
  # + (od 2.1) je volitelná, ale ve výchozím stavu zapnutá – bere se jako povinná.
  local dep
  # info.json může být i na jednom řádku – proto spojit řádky a vzít jen obsah pole "dependencies".
  for dep in $(zip_info "$zip" | tr -d '\r\n' | grep -o '"dependencies"[^]]*' \
      | grep -o '"[^"]*"' | tr -d '"' | grep -v '^dependencies$' \
      | grep -vE '^(\?|\(\?\)|!)' | sed -E 's/^[~+] ?//; s/^ *//; s/[ <>=].*$//'); do
    add_mod "$dep"
  done
}

if [ "$VARIANT" = "mods" ]; then
  [ $# -eq 0 ] && { echo "Zadej aspoň jeden mod: tools/run-tests.sh mods <mod>…"; exit 1; }
  for mod in "$@"; do add_mod "$mod"; done
  echo "Mody: ${EXTRA[*]:-} | vestavěné: $(for k in "${!BUILTIN[@]}"; do [ "${BUILTIN[$k]}" = true ] && printf '%s ' "$k"; done)"
  # Herní testy počítají s vanilla prototypy (bedny, rozvodny), overhaul mody je mění – jen obecné kontroly.
  sed -i '/runner.register/{/cases.compat/!d}' "$RUN/mods/research-towns-tests/control.lua"
fi
# Pomalý test počtu měst jen ve variantě worldgen; ostatní varianty ho vynechají.
if [ "$VARIANT" = "worldgen" ]; then
  sed -i '/runner.register/{/cases.worldgen_count/!d}' "$RUN/mods/research-towns-tests/control.lua"
else
  sed -i '/cases.worldgen_count/d' "$RUN/mods/research-towns-tests/control.lua"
fi

{
  echo '{"mods":['
  for name in base elevated-rails quality recycler space-age; do echo "  {\"name\":\"$name\",\"enabled\":${BUILTIN[$name]}},"; done
  for name in "${EXTRA[@]}"; do echo "  {\"name\":\"$name\",\"enabled\":true},"; done
  echo '  {"name":"research-towns","enabled":true},'
  echo '  {"name":"research-towns-tests","enabled":true}'
  echo ']}'
} > "$RUN/mods/mod-list.json"
# Oddělená write-data složka, aby testy nepřepisovaly log a konfiguraci hráče.
cat > "$RUN/config.ini" <<INI
[path]
read-data=__PATH__executable__/../../data
write-data=$RUN_W/write-data
INI

ARGS=(--config "$RUN_W/config.ini" --mod-directory "$RUN_W/mods")
"$FACTORIO" "${ARGS[@]}" --create "$RUN_W/test.zip" > "$RUN/create.log" 2>&1 || true
if [ ! -f "$RUN/test.zip" ]; then
  echo "Vytvoření mapy selhalo:"
  grep -A12 -E "Error|error" "$RUN/create.log" | head -40
  exit 1
fi
"$FACTORIO" "${ARGS[@]}" --benchmark "$RUN_W/test.zip" --benchmark-ticks 1500 --disable-audio > "$RUN/bench.log" 2>&1 || true
# Selhání v setup() vznikají už při --create (on_init), proto i create.log.
grep -aE "RT-TEST FAIL" "$RUN/create.log" | sed "s/.*RT-TEST/RT-TEST/" || true
grep -E "RT-TEST|Error" "$RUN/bench.log" | sed 's/.*RT-TEST/RT-TEST/'
grep -q "RT-TEST DONE pass=[0-9]* fail=0 " "$RUN/bench.log"
