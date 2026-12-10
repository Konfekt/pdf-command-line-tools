#!/bin/sh

if [ $# -eq 0 ]; then
  echo "usage: ${0##*/} <file.pdf>..." >&2
  exit 2
fi

if ! command -v pdf-crop-margins >/dev/null 2>&1; then
  echo "${0##*/}: pdf-crop-margins not found (install pdfCropMargins)" >&2
  exit 1
fi

if command -v parallel >/dev/null 2>&1; then
  parallel pdf-crop-margins --gsFix --percentRetain 1 '{}' ::: "$@"
else
  for f in "$@"; do
    pdf-crop-margins --gsFix --percentRetain 1 "$f"
  done
fi
