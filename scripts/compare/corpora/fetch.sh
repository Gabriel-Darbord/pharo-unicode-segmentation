#!/bin/sh
# Downloads the texts of the comparison on real text into
# scripts/compare/corpora/files/, and checks them against SHA256SUMS:
#
# - wikipedia-my.txt, wikipedia-zh.txt and wikipedia-ja.txt: the articles that
#   wikipedia.txt lists, each at one revision, with their wiki markup. They are
#   by the authors of Wikipedia, under CC BY-SA 4.0. The history of each article
#   names them: https://<language>.wikipedia.org/w/index.php?oldid=<number>.
# - the test sets of UD Chinese GSD, UD Chinese GSDSimp and UD Japanese GSD, of
#   the release 2.19 of Universal Dependencies, where people have checked the
#   words. They are under CC BY-SA 4.0:
#   https://github.com/UniversalDependencies.
#
# The repository does not contain these texts. Git ignores the directory.
#
#   scripts/compare/corpora/fetch.sh
set -eu

cd "$(dirname "$0")"
mkdir -p files/revisions

# One at a time with a pause, as the site refuses many requests at once.
while read -r language revision _; do
	file=files/revisions/$language-$revision.txt
	if [ ! -s "$file" ]; then
		curl --fail --silent --show-error --location --retry 5 --output "$file.part" \
			"https://$language.wikipedia.org/w/index.php?oldid=$revision&action=raw"
		mv "$file.part" "$file"
		sleep 1
	fi
done < wikipedia.txt

for language in my zh ja; do
	grep "^$language " wikipedia.txt | while read -r _ revision _; do
		cat "files/revisions/$language-$revision.txt"
		echo
	done > "files/wikipedia-$language.txt"
done

fetch_treebank() {
	curl --fail --silent --show-error --location --retry 5 --output "files/$3" \
		"https://raw.githubusercontent.com/UniversalDependencies/$1/$2/$3"
}
fetch_treebank UD_Chinese-GSD 666317e1b3030c18ecc19871367f6a98eb77b137 zh_gsd-ud-test.conllu
fetch_treebank UD_Chinese-GSDSimp 9cec74a70258bd354327d40a8e9837d942d88f85 zh_gsdsimp-ud-test.conllu
fetch_treebank UD_Japanese-GSD 33e7310b58308e85fd2b33a2fc3ef3e434f821c7 ja_gsd-ud-test.conllu

sha256sum --check SHA256SUMS
