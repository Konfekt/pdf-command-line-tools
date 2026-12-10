#!/usr/bin/env bash

if [ $# -eq 0 ]; then
  echo "usage: ${0##*/} <file.html>..." >&2
  exit 2
fi

if command -v wkhtmltopdf >/dev/null 2>&1; then
  if command -v parallel >/dev/null 2>&1; then
    parallel wkhtmltopdf '{}' '{.}.pdf' ::: "$@"
  else
    for f in "$@"; do
      wkhtmltopdf "$f" "${f%.[^.]*}".pdf
    done
  fi
elif command -v htmldoc >/dev/null 2>&1; then
  htmldoc_options="--cont --headfootsize 8.0 --linkcolor blue --linkstyle plain --format pdf14"
  if command -v parallel >/dev/null 2>&1; then
    # shellcheck disable=SC2086
    parallel htmldoc $htmldoc_options --outfile '{.}.pdf' '{}' ::: "$@"
  else
    for f in "$@"; do
      # shellcheck disable=SC2086
      htmldoc $htmldoc_options --outfile "${f%.[^.]*}".pdf "$f"
    done
  fi
else
  echo "${0##*/}: neither wkhtmltopdf nor htmldoc found" >&2
  exit 1
fi
