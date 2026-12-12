# sourced by the other scripts; prints one tab-separated line per étude:
# original, bulow_50, bulow_60, beethoven_21, key, bulow_key, tempo

concordance_path="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/concordance.md"

editions="original bulow_50 bulow_60 beethoven_21"

number_column() {
	case "$1" in
	original) echo 1 ;;
	bulow_50) echo 2 ;;
	bulow_60) echo 3 ;;
	beethoven_21) echo 4 ;;
	*) return 1 ;;
	esac
}

key_column() {
	case "$1" in
	original | beethoven_21) echo 5 ;;
	bulow_50 | bulow_60) echo 6 ;;
	*) return 1 ;;
	esac
}

etudes_tsv() {
	awk '
		function split_cells(line, cells) {
			sub(/^\| */, "", line)
			sub(/ *\|$/, "", line)
			return split(line, cells, / *\| */)
		}
		function number(cell) {
			return cell ~ /^[0-9]+$/ ? cell : ""
		}
		/^\| Original \|/ { table = "main"; getline; next }
		/^\| Bülow 60 \| Key \|/ { table = "bulow"; getline; next }
		!/^\|/ { table = ""; next }
		table == "bulow" {
			split_cells($0, cells)
			bulow_key[cells[1]] = cells[2]
		}
		table == "main" {
			split_cells($0, cells)
			count++
			row[count] = cells[1] "\t" number(cells[5]) "\t" number(cells[6]) "\t" \
				number(cells[7]) "\t" cells[3]
			bulow_60[count] = number(cells[6])
			tempo[count] = cells[4]
		}
		END {
			for (i = 1; i <= count; i++) {
				print row[i] "\t" bulow_key[bulow_60[i]] "\t" tempo[i]
			}
		}
	' "$concordance_path"
}
