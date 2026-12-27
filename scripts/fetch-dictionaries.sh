#!/bin/sh
# Downloads the files of ICU 79.1 that this repository keeps in data/icu-79.1/:
# the word lists for Thai, Lao, Khmer and Burmese, the one with costs for Chinese
# and Japanese, the rules for lines and the locales that choose them, the test
# cases, and the licence. Then it checks them against data/icu-79.1/SHA256SUMS.
#
#   scripts/fetch-dictionaries.sh
set -eu

commit=ddc6b66926bfac6036144ca9902992a0d6d50af9
cd "$(dirname "$0")/../data/icu-79.1"
mkdir -p rules locales

fetch() {
	curl --fail --silent --show-error --location --output "$1" \
		"https://raw.githubusercontent.com/unicode-org/icu/$commit/$2"
}

fetch LICENSE.txt LICENSE
fetch thaidict.txt icu4c/source/data/brkitr/dictionaries/thaidict.txt
fetch laodict.txt icu4c/source/data/brkitr/dictionaries/laodict.txt
fetch khmerdict.txt icu4c/source/data/brkitr/dictionaries/khmerdict.txt
fetch burmesedict.txt icu4c/source/data/brkitr/dictionaries/burmesedict.txt
fetch cjdict.txt icu4c/source/data/brkitr/dictionaries/cjdict.txt
fetch rbbitst.txt icu4c/source/test/testdata/rbbitst.txt
for name in line line_cj line_normal line_normal_cj line_loose line_loose_cj; do
	fetch "rules/$name.txt" "icu4c/source/data/brkitr/rules/$name.txt"
done
for name in root ja ko zh zh_Hant; do
	fetch "locales/$name.txt" "icu4c/source/data/brkitr/$name.txt"
done
sha256sum --check SHA256SUMS
