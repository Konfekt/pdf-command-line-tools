#!/usr/bin/env bash

# trace exit on error of program or pipe (or use of undeclared variable)
set -o errtrace -o errexit -o pipefail # -o nounset
# optionally debug output by supplying TRACE=1
[[ "${TRACE:-0}" == "1" ]] && set -o xtrace

shopt -s inherit_errexit
IFS=$'\n\t'
PS4='+\t '

[[ ! -t 0 ]] && [[ -n "$DISPLAY" ]] && command -v notify-send > /dev/null 2>&1 && notify=1

error_handler() {
  summary="Error: In ${BASH_SOURCE[0]}, Lines $1 and $2, Command $3 exited with Status $4"
  body=$(pr -tn "${BASH_SOURCE[0]}" | tail -n+$(($1 - 3)) | head -n7 | sed '4s/^\s*/>> /')
  echo >&2 -en "$summary\n$body" &&
    [ -n "${notify:+x}" ] && notify-send --critical "$summary" "$body"
  exit "$4"
}

trap 'error_handler $LINENO "$BASH_LINENO" "$BASH_COMMAND" $?' ERR

if [[ "${1-}" =~ ^-*h(elp)?$ ]]; then
  echo "OCR a bunch of PDFs. Usage: $0"
  exit
fi

ocrmypdfCmdArgs=(--skip-text)
# these options more than double file size
# ocrmypdfCmdArgs+=(--deskew --clean-final --remove-vectors)

# if the new OCRed file size is bigger than this percentage times the
# old file size then keep the old file
threshold=200

if ! command -v ocrmypdf >/dev/null 2>&1; then
  echo "ocrmypdf not found." >&2
  exit 127
fi

# to avoid Profile file not available (tesseract_opencl_profile_devices.dat),
# let tesseract create it once, and remove it afterwards if it was created here
profile=tesseract_opencl_profile_devices.dat
created_profile=
if [ ! -f "$profile" ]; then
  tesseract --list-langs >/dev/null 2>&1 || true
  if [ -f "$profile" ]; then created_profile=1; fi
fi

file_ocr=
cleanup() {
  [[ -z "$file_ocr" ]] || rm -f -- "$file_ocr"
  [[ -z "$created_profile" ]] || rm -f -- "$profile"
}
trap cleanup EXIT

# the arguments before the first existing file are options for ocrmypdf
params=()
while [ $# -gt 0 ] && [ ! -f "$1" ]; do
  params+=("$1")
  shift
done

status=0
for file in "$@"; do
  if [[ ! -f "$file" ]]; then
    echo "$file is not a file. Skipping." >&2
    status=1
    continue
  fi
  case "$file" in
    (*.[Pp][Dd][Ff]) ;;
    (*) echo "$file does not seem to be a PDF file. Skipping." >&2; status=1; continue ;;
  esac
  file_ocr="$file.ocr"
  echo "Processing $file ..."
  if ocrmypdf ${params[@]+"${params[@]}"} "${ocrmypdfCmdArgs[@]}" "$file" "$file_ocr"; then
    old_size=$(wc -c <"$file")
    new_size=$(wc -c <"$file_ocr")
    if (( old_size == 0 )); then
      echo "Original file is empty. Keeping original." >&2
      status=1
    else
      percent=$((new_size * 100 / old_size))
      echo -n "New size: $percent%. "
      if (( percent > threshold )); then
        echo "Keeping original."
      else
        echo "Replacing file."
        mv -- "$file_ocr" "$file"
      fi
    fi
  else
    echo "Error occurred. Keeping original." >&2
    status=1
  fi
  rm -f -- "$file_ocr"
done

exit "$status"
