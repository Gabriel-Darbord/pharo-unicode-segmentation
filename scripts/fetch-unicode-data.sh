#!/bin/sh
# Downloads the files of the Unicode Character Database that this repository
# keeps, for one Unicode version, into data/<version>/. Only a change of
# Unicode version needs it.
#
#   scripts/fetch-unicode-data.sh 18.0.0
set -eu

version=${1:?"usage: $0 <Unicode version, such as 18.0.0>"}
cd "$(dirname "$0")/.."

for file in \
	ReadMe.txt \
	CompositionExclusions.txt \
	DerivedCoreProperties.txt \
	EastAsianWidth.txt \
	LineBreak.txt \
	NormalizationTest.txt \
	Scripts.txt \
	UnicodeData.txt \
	auxiliary/GraphemeBreakProperty.txt \
	auxiliary/GraphemeBreakTest.txt \
	auxiliary/LineBreakTest.txt \
	auxiliary/SentenceBreakProperty.txt \
	auxiliary/SentenceBreakTest.txt \
	auxiliary/WordBreakProperty.txt \
	auxiliary/WordBreakTest.txt \
	emoji/emoji-data.txt \
	extracted/DerivedGeneralCategory.txt
do
	mkdir -p "data/$version/$(dirname "$file")"
	curl --fail --silent --show-error --location \
		--output "data/$version/$file" \
		"https://www.unicode.org/Public/$version/ucd/$file"
done
curl --fail --silent --show-error --location \
	--output data/LICENSE.txt https://www.unicode.org/license.txt
