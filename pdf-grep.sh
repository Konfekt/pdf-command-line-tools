#!/bin/sh

if [ $# -ge 2 ] && command -v parallel >/dev/null 2>&1; then
  pattern=$1
  shift
  parallel --quote pdfgrep --with-filename --page-number --perl-regexp --color never "$pattern" {} ::: "$@" 2>/dev/null
else
  pdfgrep --with-filename --page-number --perl-regexp "$@"
fi
