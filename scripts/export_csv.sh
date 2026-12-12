#!/usr/bin/env bash
set -euo pipefail

usage() {
	echo "usage: $(basename "$0")" >&2
	echo "writes one lookup CSV per edition to csv/, from concordance.md" >&2
	exit 1
}

(($# == 0)) || usage

source "$(dirname "${BASH_SOURCE[0]}")/concordance.sh"
output_directory="$(dirname "$concordance_path")/csv"
mkdir -p "$output_directory"

for edition in $editions; do
	number="$(number_column "$edition")"
	key="$(key_column "$edition")"
	others=""
	for other in $editions; do
		[[ $other == "$edition" ]] || others+="$other "
	done
	{
		echo "$edition,key,${others// /,}first_edition_tempo"
		etudes_tsv |
			awk -F '\t' -v number="$number" '$number != ""' |
			sort -t $'\t' -k "$number,$number" -n |
			awk -F '\t' -v number="$number" -v key="$key" -v others="$others" '
				BEGIN {
					split("original bulow_50 bulow_60 beethoven_21", names, " ")
					for (i in names) column[names[i]] = i
					other_count = split(others, other_names, " ")
				}
				function csv(value) {
					if (value !~ /[",]/) return value
					gsub(/"/, "\"\"", value)
					return "\"" value "\""
				}
				{
					line = $number "," csv($key)
					for (i = 1; i <= other_count; i++) line = line "," $(column[other_names[i]])
					print line "," csv($7)
				}
			'
	} >"$output_directory/$edition.csv"
	echo "$output_directory/$edition.csv"
done
