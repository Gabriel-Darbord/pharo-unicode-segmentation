#!/bin/sh
# Compares the dictionaries of an image with ICU4J 79.1. The image has the group
# `Tests`. It is not changed.
#
#   scripts/compare/icu4j/with-pharo.sh path/to/pharo path/to/Pharo.image [paragraphs]
#
# It checks ICU4J and the way this comparison uses it, then compares the cases of
# rbbitst.txt, the fixed texts that the tests of Pharo also compare, and random
# paragraphs: 10000 for each language, or the number given. It fails when a
# difference has no explanation. On Windows, run it from Git Bash with
# PharoConsole.exe. run.sh says which Java it needs.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
root=$here/../../..
vm=$1
image=$2
paragraphs=${3:-10000}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Pharo and Java read Windows paths there.
native() { if command -v cygpath > /dev/null; then cygpath -m "$1"; else printf '%s\n' "$1"; fi; }
pharo() { "$vm" --headless "$image" --no-default-preferences eval "$1"; }
files=$(native "$work")

"$here/run.sh" --check
"$here/run.sh" --dictionaries "$(native "$root/data/icu-79.1")"

pharo "| comparison directory |
comparison := UnicodeDictionaryComparison new.
directory := '$files' asFileReference.
comparison writeCasesTo: directory / 'cases.txt'.
comparison writeFixedTextsTo: directory / 'fixed.txt'.
comparison writeParagraphs: $paragraphs to: directory / 'random.txt'.
'Texts written'"

for name in cases fixed random; do
	"$here/run.sh" < "$work/$name.txt" > "$work/$name-answers.txt"
done

if ! cmp "$work/fixed-answers.txt" "$root/data/icu4j-79.1/answers.txt"; then
	echo 'data/icu4j-79.1/answers.txt is not what ICU4J answers.' >&2
	exit 1
fi
echo 'data/icu4j-79.1/answers.txt: what ICU4J answers'

pharo "| directory count |
directory := '$files' asFileReference.
count := UnicodeDictionaryComparison new checkCasesWith: directory / 'cases-answers.txt'.
'rbbitst.txt: ICU4J gives what the {1} cases ask for' format: { count }"

for name in fixed random; do
	pharo "| directory comparison |
directory := '$files' asFileReference.
comparison := UnicodeDictionaryComparison new.
comparison compare: directory / '$name.txt' with: directory / '$name-answers.txt'.
Stdio stdout nextPutAll: '$name: ' , comparison report; flush.
comparison check.
'$name: every difference is explained'"
done
