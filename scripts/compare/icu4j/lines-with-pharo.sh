#!/bin/sh
# Compares the line rules for each locale and style of an image with ICU4J 79.1.
# The image has the group `Tests`. It is not changed.
#
#   scripts/compare/icu4j/lines-with-pharo.sh path/to/pharo path/to/Pharo.image
#
# It first checks that ICU4J has the rules in data/icu-79.1/rules, that each
# locale has the ones in data/icu4j-79.1/line-locales.txt, and that the answers
# in that directory are those of ICU4J. Then it compares each place where a line
# can end, and whether it must end there:
#
#   pairs     every pair of the kinds of characters that the rules know, alone,
#             with a space, a mark or a joiner between them, and in a long text
#   triples   three characters of the kinds that a locale or a style changes
#   random    20000 mixed texts
#   words     2000 mixed texts with words of Thai, Lao, Khmer and Burmese, which
#             need the dictionaries
#   wraps     the lines of 2000 paragraphs at 8 widths
#
# It fails when there is any difference. docs/line-rules.md says more. On
# Windows, run it from Git Bash with PharoConsole.exe. run.sh says which Java it
# needs.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
root=$here/../../..
stored=$root/data/icu4j-79.1
vm=$1
image=$2
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Pharo and Java read Windows paths there.
native() { if command -v cygpath > /dev/null; then cygpath -m "$1"; else printf '%s\n' "$1"; fi; }
pharo() { "$vm" --headless "$image" --no-default-preferences eval "$1"; }
files=$(native "$work")

same() {
	if ! cmp "$work/$1" "$stored/$2"; then
		echo "data/icu4j-79.1/$2 is not what ICU4J answers." >&2
		exit 1
	fi
	echo "data/icu4j-79.1/$2: what ICU4J answers"
}

"$here/run.sh" --line-locales "$(native "$root/data/icu-79.1")" > "$work/locales.txt"
same locales.txt line-locales.txt

pharo "| directory write |
directory := '$files' asFileReference.
write := [ :name :comparison :texts |
	comparison write: texts to: directory / (name , '.txt').
	(directory / (name , '-settings.txt')) writeStreamDo: [ :stream |
		stream nextPutAll: (' ' join: (comparison settings collect: [ :each | each key ])); lf ] ].
UnicodeLineRulesComparison forEachRules in: [ :each | write value: 'fixed' value: each value: each fixedTexts ].
UnicodeLineRulesComparison forEachRules in: [ :each | write value: 'triples' value: each value: each affectedTriples ].
UnicodeLineRulesComparison new in: [ :each | write value: 'pairs' value: each value: each allPairs ].
UnicodeLineRulesComparison new in: [ :each | write value: 'random' value: each value: (each randomTexts: 20000) ].
UnicodeDictionaryLineRulesComparison new in: [ :each | write value: 'words' value: each value: (each randomTexts: 2000) ].
UnicodeLineWrapComparison new in: [ :each |
	write value: 'fixed-wraps' value: each value: (each questions: 60) ].
UnicodeLineWrapComparison new in: [ :each |
	write value: 'wraps' value: each value: (each questions: 2000) ].
'Texts written'"

# The name of the texts, and how to make the comparison.
answer() {
	case $1 in
		*wraps) "$here/run.sh" --wrap ;;
		# Each word of this file is an argument.
		*) "$here/run.sh" --lines $(cat "$work/$1-settings.txt") ;;
	esac < "$work/$1.txt" > "$work/$1-answers.txt"
}
compare() {
	answer "$1"
	pharo "| directory comparison |
directory := '$files' asFileReference.
comparison := $2.
comparison compare: directory / '$1.txt' with: directory / '$1-answers.txt'.
Stdio stdout nextPutAll: '$1: ' , comparison report; lf; flush.
comparison check.
'$1: no difference'"
}

answer fixed
same fixed-answers.txt line-rules.txt
answer fixed-wraps
same fixed-wraps-answers.txt line-wraps.txt

# One after another: some of the images that open the same file at the same time
# do not start.
compare pairs 'UnicodeLineRulesComparison new'
compare triples 'UnicodeLineRulesComparison forEachRules'
compare random 'UnicodeLineRulesComparison new'
compare words 'UnicodeDictionaryLineRulesComparison new'
compare wraps 'UnicodeLineWrapComparison new'
