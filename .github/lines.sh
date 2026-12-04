#!/bin/sh
# Every line of docs/lines.tsv through both scripts of the server - adhoc-relay-server.pl and .ps1, `--parse` / `-Parse` -, and of
# docs/client-lines.tsv through both scripts of the client - adhoc-relay-client.pl and .ps1: what each makes of it is what the file
# says. Any other program that takes lines tests by a copy of the same file: one form of the lines for all.
#
#   sh .github/lines.sh        ( from the folder of AdHocRelay; perl and pwsh )
cd "$(dirname "$0")/.." || exit 1
tab=$(printf '\t')
cr=$(printf '\r')
failed=0
cases=0
# every line of a file through both scripts of one side: check <the file> <the script without .pl or .ps1>
check() {
	while IFS="$tab" read -r line want; do
		want=${want%"$cr"} # a checkout of Windows ends its lines in CRLF
		case "$line" in '#'* | '') continue ;; esac
		cases=$((cases + 1))
		got=$(perl "$2.pl" --parse "$line")
		[ "$got" = "$want" ] || { echo "FAIL  $2.pl  '$line': '$got', not '$want'"; failed=$((failed + 1)); }
		got=$(pwsh -NoProfile -File "$2.ps1" -Parse "$line" | tr -d '\r')
		[ "$got" = "$want" ] || { echo "FAIL  $2.ps1 '$line': '$got', not '$want'"; failed=$((failed + 1)); }
	done < "$1"
	# Windows PowerShell 5.1 reads the script as UTF-8 only by its mark, the first three bytes: without it the signs of the lines
	# in the script are other characters, and it takes no line. pwsh here needs no mark, and would not miss it
	[ "$(head -c 3 "$2.ps1" | od -An -tx1 | tr -d ' \n')" = efbbbf ] || { echo "FAIL  $2.ps1: no mark of UTF-8 at its start"; failed=$((failed + 1)); }
}
check docs/lines.tsv Server/adhoc-relay-server
check docs/client-lines.tsv Client/adhoc-relay-client
echo "$cases lines, $failed failed"
[ "$failed" -eq 0 ]
