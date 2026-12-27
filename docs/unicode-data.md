# Unicode data

## Files

`data/` holds the files of the Unicode Character Database that this project
reads, unchanged, in one directory for the Unicode version, at the paths they
have under `https://www.unicode.org/Public/<version>/ucd/`. The test files are
there too. All are under the Unicode License V3, in `data/LICENSE.txt`.

`data/icu-79.1/` is for [the dictionaries](dictionaries.md), and holds files of
ICU with their own notices. Its directories `rules/` and `locales/` are for the [line
rules](line-rules.md#where-the-rules-come-from) of a locale. `data/icu4j-79.1/` holds answers of ICU4J that the
tests read. The dictionary of Chinese and Japanese also needs `Scripts.txt`.

| Property | File |
|---|---|
| Grapheme_Cluster_Break | `auxiliary/GraphemeBreakProperty.txt` |
| Word_Break | `auxiliary/WordBreakProperty.txt` |
| Sentence_Break | `auxiliary/SentenceBreakProperty.txt` |
| Line_Break | `LineBreak.txt` |
| Indic_Conjunct_Break | `DerivedCoreProperties.txt` |
| East_Asian_Width | `EastAsianWidth.txt` |
| Extended_Pictographic | `emoji/emoji-data.txt` |
| General_Category | `extracted/DerivedGeneralCategory.txt` |
| Canonical_Combining_Class, Decomposition_Mapping | `UnicodeData.txt` |
| Composition_Exclusion | `CompositionExclusions.txt` |

The line rules ask for the general category of quotation marks, of marks in the
scripts that need a dictionary, and of unassigned code points. The last two files are
for the [normalization](#normalization).

## Tables

An image needs none of these files. The generator writes the properties into the
method `UnicodeSegmentationData class>>packed`, as one string: the code points
where a value begins and the values, compressed with gzip, in base64. One
command makes it again, in an image that has the group `Generator`:

```smalltalk
(UnicodeSegmentationDataGenerator on: 'data/18.0.0' asFileReference) generate
```

The properties before the compression depend only on the files. A test reads the
files again and compares these bytes with those in the image. The compressed
string can change with the version of Pharo, whose gzip is not always the same.
The string in the repository was written with Pharo 14.

At its first use, a kind of segmentation unpacks the properties it reads, and
makes its own table from them. The unpacked properties are not kept.

### Normalization

The [normalization forms](normalization.md) have their own tables and their own
generator, in the group `NormalizationGenerator`:

```smalltalk
(UnicodeNormalizationDataGenerator on: 'data/18.0.0' asFileReference) generate
```

It writes `UnicodeNormalizationData class>>packed`, in the same way: numbers, gzip and
base64. The numbers are the combining classes and the decompositions of
`UnicodeData.txt`, as the file has them, one step deep. The image makes the complete
decompositions, the compositions and the answers of the quick check from them.

The syllables of Korean are not in the numbers, and neither are the compositions that
Unicode excludes: a bit says that a decomposition has no way back. A test compares the
numbers with those of the files.

## Moving to another version of Unicode

1. Download the files: `scripts/fetch-unicode-data.sh <version>`.
2. Run the generator on the new directory. It writes the version too. Then run
   the generator of the dictionary of Chinese and Japanese, as
   [the page about dictionaries](dictionaries.md#tables) shows, and
   `UnicodeLineRulesGenerator`, as [the page about line
   rules](line-rules.md#where-the-rules-come-from) shows, and
   `UnicodeNormalizationDataGenerator`, as [above](#normalization).
3. Read the section "Modifications" of UAX #29 and UAX #14, and change the
   rules in the subclasses of `UnicodeBreakContext`.
4. Change the numbers of test cases in `UnicodeOfficialFilesTest` and
   `UnicodeNormalizationFileTest`, and run the
   tests. The answers of ICU4J in `data/icu4j-79.1/` are for the version that
   ICU4J has. Take an ICU4J at the new version, or write the reason of each new
   difference in `UnicodeDictionaryComparison`.
5. Remove the directory of the old version, and change the version in the
   README and in these pages.
