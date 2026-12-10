#!/usr/bin/env bash

if [ $# -eq 0 ]; then
  echo "usage: ${0##*/} [pandoc options] <file> [another file]..." >&2
  exit 2
fi

if ! command -v pandoc >/dev/null 2>&1; then
  echo "${0##*/}: pandoc not found" >&2
  exit 1
fi

# The arguments before the first existing file are options for pandoc.
options=(--standalone)
while [ $# -gt 0 ] && [ ! -f "$1" ]; do
  options+=("$1")
  shift
done

if [ $# -eq 0 ]; then
  echo "${0##*/}: no input file found" >&2
  exit 2
fi

status=0

# convert FORMAT FILE...: write FILE.pdf next to each FILE, given in pandoc input format FORMAT.
convert() {
  local from=$1
  shift
  [ $# -gt 0 ] || return 0
  if command -v parallel >/dev/null 2>&1; then
    parallel --quote pandoc "${options[@]}" --from "$from" --to latex --output '{.}.pdf' '{}' ::: "$@" || status=1
  else
    local f
    for f in "$@"; do
      pandoc "${options[@]}" --from "$from" --to latex --output "${f%.*}".pdf "$f" || status=1
    done
  fi
}

markdown=() epub=() odt=() docx=()
for f in "$@"; do
  case "$f" in
    (*.md|*.txt) markdown+=("$f") ;;
    (*.epub) epub+=("$f") ;;
    (*.odt) odt+=("$f") ;;
    (*.docx) docx+=("$f") ;;
    (*) echo "${0##*/}: $f: only accepts input file extensions txt,md,epub,odt,docx" >&2; status=1 ;;
  esac
done

[ ${#markdown[@]} -eq 0 ] || convert markdown "${markdown[@]}"
[ ${#epub[@]} -eq 0 ] || convert epub "${epub[@]}"
[ ${#odt[@]} -eq 0 ] || convert odt "${odt[@]}"
[ ${#docx[@]} -eq 0 ] || convert docx "${docx[@]}"

exit "$status"
