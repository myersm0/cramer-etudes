#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/concordance.sh"

usage() {
	echo "usage: $(basename "$0") EDITION INDEX_CSV > NEW_CSV" >&2
	echo "EDITION is one of: $editions" >&2
	echo "retitles 'Etude no. n' rows as 'Etude no. <first-edition number> in <key>'" >&2
	exit 1
}

(($# == 2)) || usage
edition="$1"
index_csv="$2"
number="$(number_column "$edition")" || usage
key="$(key_column "$edition")"
[[ -f $index_csv ]] || usage

etudes_tsv | awk -v number="$number" -v key="$key" '
	NR == FNR {
		split($0, fields, "\t")
		if (fields[number] != "") {
			original[fields[number]] = fields[1]
			key_name = fields[key]
			key_of[fields[number]] = key_name
		}
		next
	}
	{
		title = $0
		sub(/;.*/, "", title)
		if (title !~ /^Etude no\. [0-9]+$/) {
			print
			next
		}
		n = substr(title, 11)
		if (!(n in original)) {
			print "no étude " n " in this edition: " $0 | "cat 1>&2"
			exit 1
		}
		print "Etude no. " original[n] " in " key_of[n] substr($0, length(title) + 1)
	}
' - "$index_csv"
