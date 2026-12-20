#!/usr/bin/env bash
# Stáhne cizí mody z mod portálu (i s povinnými závislostmi) do cache pro compat testy.
# Použití: tools/fetch-mods.sh <mod> [<mod>…]      např. tools/fetch-mods.sh Krastorio2-spaced-out
# Vybere poslední release pro verzi hry FACTORIO_VERSION (výchozí 2.1). Už stažené verze přeskočí.
# Cache: .test-run/mods-cache (MODS_CACHE) – tools/run-tests.sh v ní hledá mody, které nejsou v MODS_SOURCE.
# Přihlašovací údaje bere z %APPDATA%/Factorio/player-data.json (service-username / service-token), nevypisuje je.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CACHE="${MODS_CACHE:-$ROOT/.test-run/mods-cache}"
VERSION="${FACTORIO_VERSION:-2.1}"
[ $# -eq 0 ] && { echo "Zadej aspoň jeden mod: tools/fetch-mods.sh <mod>…"; exit 1; }
mkdir -p "$CACHE"

# Vestavěné mody hry se nestahují.
declare -A SEEN=([base]=1 [core]=1 [quality]=1 [space-age]=1 [elevated-rails]=1 [recycler]=1)
CREDS="$(perl -MJSON::PP -e 'local $/; open my $f, "<", shift or die; my $d = decode_json(<$f>);
  print "username=$d->{q(service-username)}&token=$d->{q(service-token)}"' "$APPDATA/Factorio/player-data.json")"

# Stáhne mod a rekurzivně jeho povinné závislosti (bez ?, (?), !; ~ a + se berou jako povinné).
fetch() {
  local name="$1"
  [ -n "${SEEN[$name]:-}" ] && return 0
  SEEN[$name]=1
  local info
  info="$(curl -sf "https://mods.factorio.com/api/mods/$name/full" | perl -MJSON::PP -e '
    local $/; my $d = decode_json(<STDIN>); my $v = shift;
    my ($r) = grep { $_->{info_json}{factorio_version} eq $v } reverse @{$d->{releases}};
    die "žádný release pro $v\n" unless $r;
    print "$r->{file_name} $r->{download_url}\n";
    for (@{$r->{info_json}{dependencies} || []}) {
      next if /^\s*(\?|\(\?\)|!)/; s/^\s*[~+]?\s*//; s/\s*[<>=].*$//; print "$_\n";
    }' "$VERSION")" || { echo "Mod $name: nepodařilo se načíst release pro $VERSION"; exit 1; }
  local file url
  read -r file url <<< "$(head -1 <<< "$info")"
  if [ -f "$CACHE/$file" ]; then
    echo "  už staženo: $file"
  else
    echo "  stahuji: $file"
    curl -sfL -o "$CACHE/$file" "https://mods.factorio.com$url?$CREDS" || { echo "Stažení $file selhalo"; exit 1; }
  fi
  local dep
  for dep in $(tail -n +2 <<< "$info"); do fetch "$dep"; done
  return 0
}

for mod in "$@"; do fetch "$mod"; done
echo "Hotovo, cache: $CACHE"
