# Words of Thai, Lao and Khmer

Thai, Lao and Khmer put no space between words. The rules of Unicode cannot find
these words, and leave them to a dictionary. Two optional classes have one:

| Class | It is as | And it also |
|---|---|---|
| `UnicodeDictionaryWords` | `UnicodeWords` | cuts Thai, Lao and Khmer text into words |
| `UnicodeDictionaryLines` | `UnicodeLines` | lets a line break between these words |

They answer the same messages as the classes they come from, so everything in
[Using the segments](usage.md) applies to them. The other classes, and the
messages of `String`, do not change when the dictionaries are loaded.

## Load

Each language is a group, and `Dictionaries` is the three of them:

```smalltalk
Metacello new
	baseline: 'UnicodeSegmentation';
	repository: 'github://Gabriel-Darbord/pharo-unicode-segmentation:main/src';
	load: #( 'default' 'Thai' )
```

| Group | What it adds to `Core` |
|---|---|
| `Thai` | The two classes, and the dictionary for Thai |
| `Lao` | The two classes, and the dictionary for Lao |
| `Khmer` | The two classes, and the dictionary for Khmer |
| `Dictionaries` | The two classes, and the three dictionaries |
| `DictionaryGenerator` | `Dictionaries`, and what makes their tables |

The dictionaries are in the code. An image reads no file and needs no network to
use them.

## Words

```smalltalk
| words |
words := UnicodeDictionaryWords on: 'ภาษาไทย 12, ok'.
words asArray. "#('ภาษา' 'ไทย' ' ' '12' ',' ' ' 'ok')"
words words. "#('ภาษา' 'ไทย' '12' 'ok')"
words boundaries. "#(1 5 8 9 11 12 13 15)"
```

The segments are parts of your string, and the indices are those of your string.
Joined together, the segments are the string: nothing is added, removed or
normalized.

`on:` uses every dictionary that is loaded in the image. To use only some of
them, name them:

```smalltalk
| thai text |
thai := UnicodeThaiDictionary default.
text := 'ภาษาไทย ພາສາລາວ'.
(UnicodeDictionaryWords on: text) words. "#('ภาษา' 'ไทย' 'ພາສາ' 'ລາວ')"
(UnicodeDictionaryWords on: text dictionaries: { thai }) words. "#('ภาษา' 'ไทย' 'ພາສາລາວ')"
```

Without its dictionary, a run of characters of one of these scripts is one
segment.

## Selecting the word under the cursor

`intervalAt:` answers what a double click must select. Keep the object while the
text does not change: it remembers what it has found.

```smalltalk
(UnicodeDictionaryWords on: 'ภาษาไทยง่าย') intervalAt: 6. "(5 to: 7)"
(UnicodeDictionaryWords on: 'ภาษาไทยง่าย') segmentAt: 6. "'ไทย'"
(UnicodeDictionaryWords on: 'ພາສາລາວງ່າຍ') segmentAt: 6. "'ລາວ'"
(UnicodeDictionaryWords on: 'ភាសាខ្មែរងាយ') segmentAt: 6. "'ភាសាខ្មែរ'"
```

`nextBoundaryAfter:` and `previousBoundaryBefore:` move the cursor by words:

```smalltalk
| words |
words := UnicodeDictionaryWords on: 'ภาษาไทยง่าย'.
words nextBoundaryAfter: 1. "5"
words nextBoundaryAfter: 5. "8"
words previousBoundaryBefore: 8. "5"
```

When the text has an unknown word, a boundary of the words can be inside a
grapheme, as in ICU: SARA AM, U+0E33, is one grapheme with the consonant before
it, but it is not a mark. An editor that must never stand there can ask
`UnicodeGraphemes` too, with `isBoundary:`.

## Wrapping a paragraph

```smalltalk
| wrap |
wrap := [ :text :width | ((UnicodeDictionaryLines on: text) wrapTo: width measuredBy: [ :part | part size ]) asArray ].
wrap value: 'ภาษาไทยง่าย' value: 8. "#('ภาษาไทย' 'ง่าย')"
wrap value: 'ພາສາລາວງ່າຍ' value: 8. "#('ພາສາລາວ' 'ງ່າຍ')"
wrap value: 'ភាសាខ្មែរងាយ' value: 10. "#('ភាសាខ្មែរ' 'ងាយ')"
wrap value: 'ไทยภาษาไทย' value: 3. "#('ไทย' 'ภาษ' 'า' 'ไทย')"
```

In the last line, the word in the middle is wider than the line. Only that word
is cut, between two graphemes.

The end of a word is not always a place for a line break. A dictionary only adds
breaks between two characters of its script. At the two ends of such a run, and
everywhere else, the rules of UAX #14 decide:

```smalltalk
(UnicodeDictionaryWords on: 'ไทย(ไทย)') asArray. "#('ไทย' '(' 'ไทย' ')')"
(UnicodeDictionaryLines on: 'ไทย(ไทย)') asArray. "#('ไทย(ไทย)')"
```

So a no-break space, a word joiner or a joiner between two words forbids the
break, ZERO WIDTH SPACE allows it, and a line end always breaks. The breaks of a
dictionary are in `allowedBreaks`, and never in `mandatoryBreaks`.

## How a run is cut

A run is made of the characters of one script that have the class SA in the
property Line_Break. `UnicodeDictionaryRun` cuts it as the break engines of ICU
79.1 do:

- When several words can start at a place, it takes the longest one after which
  two more words follow. If there is none, it takes the shortest one after which
  one word follows, or else the longest.
- After no word, or after a very short one, it adds the unknown characters up to
  the next place where a word starts.
- It never cuts before a combining mark. PAIYANNOI and MAIYAMOK stay with the
  Thai word before them.
- A run that is too short to have two words is not cut.

A dictionary does not understand the text. It can choose the wrong words when a
run can be read in two ways, and it does not know most names. A writer can put a
ZERO WIDTH SPACE between two words to correct a cut.

## What it costs

[Speed and size](performance.md#dictionaries) has the measures. A table is
unpacked when a text first needs it, and stays in the image. This frees it:

```smalltalk
UnicodeDictionary reset
```

The time grows with the length of the text, also in a long run that has no space
and in one where no word is known. What is asked about one place does not read
the whole run when the object already knows a boundary near it.

## Where the dictionaries come from

They are the files that ICU 79.1 uses, at the commit
[`ddc6b66`](https://github.com/unicode-org/icu/tree/ddc6b66926bfac6036144ca9902992a0d6d50af9/icu4c/source/data/brkitr/dictionaries).
`data/icu-79.1/` has them unchanged, with their SHA-256 in `SHA256SUMS`.

| File | Words |
|---|--:|
| `thaidict.txt` | 26383 |
| `laodict.txt` | 30550 |
| `khmerdict.txt` | 81028 |

The words have no version of Unicode. The rules around them, and the characters
that a run can have, are those of the version that
`UnicodeSegmentationData unicodeVersion` answers. ICU 79.1 is at the same version.

To download the files again and check them:

```sh
scripts/fetch-dictionaries.sh
```

To make the tables again, in an image that has the group `DictionaryGenerator`:

```smalltalk
(UnicodeDictionaryGenerator on: 'data/icu-79.1' asFileReference) generate
```

It writes the methods `packed`, `wordCount` and `sourceChecksum` of each
language. A test counts the words of the files, looks up each of them and each
of its beginnings in the table, and makes the table again. So a table that lacks
a word fails.

### Licences

The dictionaries are not under the MIT licence of the code. Unicode, Inc. gives
them under the Unicode License V3. The list for Lao also has a licence of its
own, by Brian Eugene Wilson and Robert Martin Campbell. It asks that a copy in
binary form comes with its notice. All the notices are in
[`data/icu-79.1/LICENSE.txt`](../data/icu-79.1/LICENSE.txt). When you give
someone an image that has these packages, give this file too.

## The comparison with ICU4J

We compare the boundaries with those of ICU4J 79.1, the Java version of ICU. The
program `Compare.java` first checks what it runs:

- ICU4J 79.1 has the rules of Unicode 18.0.0, and passes the official files for
  words and lines.
- The locales `th`, `lo` and `km` have no rules of their own. They use those of
  the root locale.
- The engines are `ThaiBreakEngine`, `LaoBreakEngine` and `KhmerBreakEngine`.
  All three read a dictionary. ICU can also be built with models (LSTM) for Thai
  and Burmese, but this version of ICU4J has none in its jar. So no result here
  comes from a model.
- The dictionaries in the jar have the same words as the three files.
- Java counts in UTF-16 units. The program changes its indices to those of
  Pharo, and checks this alone first, with characters above U+FFFF.

Then three sets of texts are compared:

- The cases for words and lines of `rbbitst.txt`, the test file of ICU, at the
  same commit. Each has the boundaries that ICU expects.
- 1272 fixed texts: the strings of these cases, and 300 random paragraphs for
  each language. The answers of ICU4J are in `data/icu4j-79.1/answers.txt`, so
  the tests of Pharo compare them without Java, on every version of Pharo.
- 10000 random paragraphs for each language, always the same. They have words
  one after the other, damaged words, unknown runs, and text mixed with spaces,
  digits, punctuation, joiners, marks, emoji and other scripts.

### What is found

Boundaries in the 30000 random paragraphs:

| Kind | Place | The same | Only in ICU4J | Only here |
|---|---|--:|--:|--:|
| Words | Inside a run | 149950 | 12 | 0 |
| Words | At an end of a run | 24555 | 383 | 0 |
| Words | Elsewhere | 15781 | 1491 | 2943 |
| Lines | Inside a run | 148865 | 0 | 0 |
| Lines | At an end of a run | 10729 | 0 | 0 |
| Lines | Elsewhere | 10953 | 1284 | 0 |

Every difference has one of these causes, and the check fails for any other. The
version of Unicode is the same, so no rule differs because of its version.

| Cause | Smallest example | ICU4J | Here |
|---|---|---|---|
| ICU has a dictionary for Chinese and Japanese | `日本` | one word | two words, by WB999 |
| ICU has no rule WB5 between Korean and other letters | `한a` | two words | one word, by WB5 |
| ICU has a dictionary for Burmese, for words and lines | `မြန်မာစာ` | cut into words | not cut into words, and no line break, by LB1 |

The 12 differences inside a run come from the second cause: they have a Korean
syllable, a Thai mark and a Thai letter.

A difference counts as explained only when two things are true. ICU4J agrees
with this project when it runs without these dictionaries and with WB5. And one
of the two characters next to the boundary is of such a script.

In `rbbitst.txt`, some cases also ask for something that this project does not
do: the line rules of a locale, such as `ja@lb=strict`, the word rules of
`en_US_POSIX`, and a boundary in an empty text. `UnicodeIcuCasesTest` counts the
cases for each reason. Every case that has a Thai, Lao or Khmer character gives
what ICU asks for.

### To repeat it

You need Java 17 or later, and an image that has the group `Tests`. The image is
not changed. Close it first if it is open, or use a copy.

```sh
scripts/compare/icu4j/with-pharo.sh path/to/pharo path/to/Pharo.image
```

The first run downloads ICU4J from Maven Central, and each run checks its
SHA-256. A third argument is the number of paragraphs for each language.

On Windows, run it from Git Bash, with the `PharoConsole.exe` of the virtual
machine. Java does not have to be installed: unpack the zip file of a JDK in any
directory, and name it:

```sh
export JAVA_HOME=/c/path/to/jdk-21
scripts/compare/icu4j/with-pharo.sh /c/path/to/PharoConsole.exe /c/path/to/Pharo.image
```

In CI, the job for Pharo 14 runs the same script after the tests. The jobs for
the other versions of Pharo run the fixed texts only, with the tests.
