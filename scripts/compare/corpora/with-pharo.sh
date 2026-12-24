#!/bin/sh
# Compares the dictionaries of an image with ICU4J 79.1 on real text: at least
# 1 MB of Burmese, Chinese and Japanese, and sentences that people have cut into
# words. The image has the group `Tests`. It is not changed.
#
#   scripts/compare/corpora/with-pharo.sh path/to/pharo path/to/Pharo.image
#
# It downloads the texts first: fetch.sh says which ones, and under which
# licence. It fails when there is any difference. For the sentences it also
# gives the precision and the recall, here and in ICU4J. On Windows, run it from
# Git Bash with PharoConsole.exe. ../icu4j/run.sh says which Java it needs.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
vm=$1
image=$2
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Pharo reads Windows paths there.
native() { if command -v cygpath > /dev/null; then cygpath -m "$1"; else printf '%s\n' "$1"; fi; }
pharo() { "$vm" --headless "$image" --no-default-preferences eval "$1"; }
files=$(native "$work")
texts=$(native "$here/files")

"$here/fetch.sh"

# The class, the file, what the image does to read it, and what it does to write
# the questions for ICU4J.
compare() {
	pharo "| comparison questions |
comparison := $1 new.
questions := '$files/questions.txt' asFileReference.
$3.
$4.
'$2: texts written'"
	"$here/../icu4j/run.sh" < "$work/questions.txt" 2>&1 > "$work/answers.txt"
	pharo "| comparison |
comparison := $1 new.
$3.
comparison compare: '$files/questions.txt' asFileReference with: '$files/answers.txt' asFileReference.
Stdio stdout nextPutAll: '$2: ' , comparison report; flush.
comparison check.
'$2: no difference'"
}

for name in wikipedia-my wikipedia-zh wikipedia-ja; do
	compare UnicodeExactComparison "$name" 'comparison yourself' \
		"comparison writeLinesOf: '$texts/$name.txt' asFileReference to: questions"
done
for name in zh_gsd-ud-test zh_gsdsimp-ud-test ja_gsd-ud-test; do
	compare UnicodeTreebankComparison "$name" \
		"comparison readFrom: '$texts/$name.conllu' asFileReference contents" \
		'comparison writeSentencesTo: questions'
done
