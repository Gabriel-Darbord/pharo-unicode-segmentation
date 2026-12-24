#!/bin/sh
# Compares the dictionaries of an image with ICU4J 79.1. The image has the group
# `Tests`. It is not changed.
#
#   scripts/compare/icu4j/with-pharo.sh path/to/pharo path/to/Pharo.image [paragraphs]
#
# It checks ICU4J and the way this comparison uses it, then compares the cases of
# rbbitst.txt, the fixed texts that the tests of Pharo also compare, and random
# paragraphs: 10000 for each language, or the number given. It does so twice:
# with the dictionaries of Thai, Lao and Khmer alone, where it fails when a
# difference has no explanation, and with those of all the languages of ICU,
# where it fails when there is any difference. On Windows, run it from Git Bash
# with PharoConsole.exe. run.sh says which Java it needs.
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

pharo "| comparison all directory |
comparison := UnicodeDictionaryComparison new.
all := UnicodeExactComparison new.
directory := '$files' asFileReference.
comparison writeCasesTo: directory / 'cases.txt'.
comparison writeFixedTextsTo: directory / 'fixed.txt'.
all writeFixedTextsTo: directory / 'all-fixed.txt'.
comparison writeParagraphs: $paragraphs to: directory / 'random.txt'.
all writeParagraphs: $paragraphs to: directory / 'all-random.txt'.
'Texts written'"

for name in cases fixed random all-fixed all-random; do
	echo "ICU4J, $name:"
	"$here/run.sh" < "$work/$name.txt" 2>&1 > "$work/$name-answers.txt"
done

check_stored() {
	if ! cmp "$work/$1-answers.txt" "$root/data/icu4j-79.1/$2"; then
		echo "data/icu4j-79.1/$2 is not what ICU4J answers." >&2
		exit 1
	fi
	echo "data/icu4j-79.1/$2: what ICU4J answers"
}
check_stored fixed answers.txt
check_stored all-fixed all-dictionaries.txt

pharo "| directory count |
directory := '$files' asFileReference.
count := UnicodeDictionaryComparison new checkCasesWith: directory / 'cases-answers.txt'.
'rbbitst.txt: ICU4J gives what the {1} cases ask for' format: { count }"

compare() {
	pharo "| directory comparison |
directory := '$files' asFileReference.
comparison := $1 new.
comparison compare: directory / '$2.txt' with: directory / '$2-answers.txt'.
Stdio stdout nextPutAll: '$2: ' , comparison report; flush.
comparison check.
'$2: $3'"
}
for name in fixed random; do
	compare UnicodeDictionaryComparison "$name" 'every difference is explained'
done
for name in all-fixed all-random; do
	compare UnicodeExactComparison "$name" 'no difference'
done
