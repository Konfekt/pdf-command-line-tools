#!/bin/sh

if [ $# -eq 0 ]; then
  echo "usage: ${0##*/} <file>..." >&2
  exit 2
fi

if [ $# -ge 2 ] && command -v parallel >/dev/null 2>&1; then
  parallel libreoffice --convert-to pdf --outdir '{//}' '{}' ::: "$@" 2>/dev/null
else
  for f in "$@"; do
    libreoffice --convert-to pdf --outdir "$(dirname -- "$f")" "$f"
  done
fi
