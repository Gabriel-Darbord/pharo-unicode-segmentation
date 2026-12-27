# Words from a dictionary

Thai, Lao, Khmer, Burmese, Chinese and Japanese put no space between words. The
rules of Unicode cannot find these words, and leave them to a dictionary. Two
optional classes have one:

| Class | It is as | And it also |
|---|---|---|
| `UnicodeDictionaryWords` | `UnicodeWords` | cuts text in these languages into words |
| `UnicodeDictionaryLines` | `UnicodeLines` | lets a line break between the words of Thai, Lao, Khmer and Burmese |

They answer the same messages as the classes they come from, so everything in
[Using the segments](usage.md) applies to them. The other classes, and the
messages of `String`, do not change when the dictionaries are loaded.

## Load

Each language is a group. Chinese and Japanese are one group, because ICU has one
dictionary for both:

```smalltalk
Metacello new
	baseline: 'UnicodeSegmentation';
	repository: 'github://Gabriel-Darbord/pharo-unicode-segmentation:main/src';
	load: #( 'default' 'Thai' 'ChineseJapanese' )
```

| Group | What it adds to `Core` |
|---|---|
| `Thai` | The two classes, and the dictionary for Thai |
| `Lao` | The two classes, and the dictionary for Lao |
| `Khmer` | The two classes, and the dictionary for Khmer |
| `Burmese` | The two classes, and the dictionary for Burmese |
| `ChineseJapanese` | The two classes, and the dictionary for Chinese and Japanese |
| `Dictionaries` | The two classes, and the dictionaries for Thai, Lao and Khmer |
| `DictionaryGenerator` | `Dictionaries`, and what makes the tables of a list of words |
| `ChineseJapaneseGenerator` | `ChineseJapanese`, and what makes its tables |

[Speed and size](performance.md#dictionaries-1) has the size of each group in an
image. `ChineseJapanese` is the largest one: 3 MB, and 3 MB more when its tables
are made.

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

```smalltalk
(UnicodeDictionaryWords on: '京都に行く。') words. "#('京都' 'に' '行く')"
(UnicodeDictionaryWords on: '我喜欢学习中文') words. "#('我' '喜欢' '学习' '中文')"
(UnicodeDictionaryWords on: 'မြန်မာစာ') words. "#('မြန်မာ' 'စာ')"
```

A text can mix the languages. The dictionaries work side by side:

```smalltalk
(UnicodeDictionaryWords on: '私はUnicodeを使う') words. "#('私' 'は' 'Unicode' 'を' '使う')"
(UnicodeDictionaryWords on: '我喜欢กรุงเทพ') words. "#('我' '喜欢' 'กรุงเทพ')"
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

Without its dictionary, a run of characters of Thai, Lao, Khmer or Burmese is one
segment. In Chinese and Japanese, each ideograph and each Hiragana is then a
segment.

## Selecting the word under the cursor

`intervalAt:` answers what a double click must select. Keep the object while the
text does not change: it remembers what it has found.

```smalltalk
(UnicodeDictionaryWords on: 'ภาษาไทยง่าย') intervalAt: 6. "(5 to: 7)"
(UnicodeDictionaryWords on: 'ภาษาไทยง่าย') segmentAt: 6. "'ไทย'"
(UnicodeDictionaryWords on: 'ພາສາລາວງ່າຍ') segmentAt: 6. "'ລາວ'"
(UnicodeDictionaryWords on: 'ភាសាខ្មែរងាយ') segmentAt: 6. "'ភាសាខ្មែរ'"
(UnicodeDictionaryWords on: '北京大学生') intervalAt: 4. "(3 to: 5)"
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
wrap value: 'မြန်မာစာ' value: 6. "#('မြန်မာ' 'စာ')"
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

### Chinese and Japanese lines

The dictionary of Chinese and Japanese changes nothing for lines. The rules of
UAX #14 already let a line break between most characters, also inside of a word,
and forbid a break before a full stop or after an opening bracket. This is how
these languages are written, and ICU does the same:

```smalltalk
| text |
text := '京都に行く。'.
(UnicodeDictionaryLines on: text) allowedBreaks. "#(2 3 4 5)"
(UnicodeLines on: text) allowedBreaks. "#(2 3 4 5)"
```

For the locales `zh` and `ja`, ICU has line rules of its own, which change some of
these places, for example before a small Kana. You can ask for them, with the
dictionaries for the other languages of the text:

```smalltalk
(UnicodeDictionaryLines on: 'やっぱり' locale: 'ja' style: #normal) allowedBreaks. "#(2 3 4)"
(UnicodeDictionaryLines on: 'ภาษาไทยง่าย' locale: 'ja' style: #normal) allowedBreaks. "#(5 8)"
```

[Line rules for Chinese and Japanese](line-rules.md) says what each style changes.

## Searching

In Chinese and Japanese, a search for each character finds too much: 京 is in 京都,
in 東京 and in 北京. A search for real words does not:

```smalltalk
((UnicodeDictionaryWords on: '京都に行く') words includes: '京都'). "true"
((UnicodeDictionaryWords on: '東京都に行く') words includes: '京都'). "false"
```

[Full-text search](https://github.com/Gabriel-Darbord/pharo-full-text-search) has
a place for this. Its analyzer asks an object, the breaker, where the words are.
The default breaker takes `UnicodeWords`, without a dictionary. This is one that
takes the dictionaries:

```
Object << #DictionaryWordBreaker
	package: 'MyProject'

DictionaryWordBreaker >> wordsIn: aString do: aBlock
	| words |
	words := UnicodeDictionaryWords on: aString.
	words startsAndEndsDo: [ :start :stop |
		(words isWordAt: start) ifTrue: [ aBlock value: start value: stop ] ]

DictionaryWordBreaker >> signature
	^ 'UnicodeDictionaryWords, ICU 79.1'
```

Give it to the index:

```
index := TextIndex new
	field: #text of: [ :page | page text ]
	analyzer: (TextAnalyzer plain breaker: DictionaryWordBreaker new; yourself);
	yourself
```

Then 京都 finds 京都に行く, and not 東京都に行く. The question is cut by the same
dictionary, so both sides have the same words. The price is that a part of a word
finds nothing: 大学 does not find 大学生, which is a word of the dictionary. A
program that must find it can keep a second field without the dictionary.

## How a run is cut

### Thai, Lao, Khmer and Burmese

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

The script of Burmese is also used for Shan, Mon and Karen. ICU cuts them with the
words of Burmese, and so does this project.

### Chinese and Japanese

A run is made of ideographs, Hiragana and Katakana. In `cjdict.txt`, each word has
a cost from 1 to 255, and a word that is met often has a low one.
`UnicodeCheapestRun` finds the way through the run where the sum of the costs is
the lowest, as `CjkBreakEngine` of ICU 79.1 does:

- **Normalization.** The text is looked up in the form [NFKC](normalization.md). So a halfwidth
  Katakana, or a compatibility ideograph, is found as the usual character. The
  indices and the segments are those of your string, and no cut is inside of one of
  its characters.
- **Unknown characters.** When no word of one character starts at a place, this
  character alone is a word, with the highest cost.
- **Katakana.** All the Katakana side by side are one more word to choose, with a
  cost that depends on their number. So a foreign name that is not in the
  dictionary stays in one piece, up to eight characters.
- **Marks.** The prolonged sound mark and the voiced sound marks belong to the run.
- **Digits and Latin letters** are not in a run. The rules of UAX #29 cut them, and
  there is a boundary between them and the run.

```smalltalk
| segments |
segments := [ :text | (UnicodeDictionaryWords on: text) asArray ].
segments value: 'ｶﾞｷﾞｸﾞの'. "#('ｶﾞｷﾞｸﾞ' 'の')"
segments value: '東京スカイツリーへ'. "#('東京' 'スカイ' 'ツリー' 'へ')"
segments value: '2026年12月24日'. "#('2026' '年' '12' '月' '24' '日')"
```

Korean has spaces, and no dictionary cuts it. But ICU changes one rule for it, so
this project does it too when the dictionary of Chinese and Japanese is loaded:
there is a boundary between Korean syllables and the Latin letters or digits beside
them. The class `UnicodeWords` never changes.

```smalltalk
(UnicodeDictionaryWords on: '한국어abc') asArray. "#('한국어' 'abc')"
(UnicodeWords on: '한국어abc') asArray. "#('한국어abc')"
```

## Limits

A dictionary does not understand the text. It can choose the wrong words when a
run can be read in two ways, and it does not know most names. A writer can put a
ZERO WIDTH SPACE between two words to correct a cut.

A dictionary of words is also not an analysis of the grammar. It does not say that
a word is a verb or a noun, and it does not know the basic form of a verb. In
Japanese, this shows: many forms of a verb are not in the list, and are cut into
pieces.

```smalltalk
(UnicodeDictionaryWords on: '食べました') words. "#('食' 'べ' 'ま' 'した')"
(UnicodeDictionaryWords on: '外国人参政権') words. "#('外国' '人参' '政権')"
```

The second text is 外国人 | 参政権, the right of foreigners to vote. The dictionary
finds a carrot, 人参, in it. ICU gives the same answers.
[How good it is](#how-good-it-is-for-a-reader) has the numbers. A program that
needs more must use a morphological analyzer, such as MeCab for Japanese.

## What it costs

[Speed and size](performance.md#dictionaries) has the measures. A table is
unpacked when a text first needs it, and stays in the image. This frees it:

```smalltalk
UnicodeDictionary reset
```

The time grows with the length of the text, also in a long run that has no space
and in one where no word is known. In Chinese and Japanese, a question about one place
reads only what is near it, when a cut near it is certain. In the other languages,
the first question about a run reads the run from its start, and the object keeps
what it finds.

The reading marks of Vietnamese ideographs, U+16FF0 and U+16FF1, are a rare
exception in Chinese and Japanese. ICU cuts before such a mark only when the
normalization changes nothing in the whole run. So the first question near one reads
the whole run, and the object keeps the answer.

## Where the dictionaries come from

They are the files that ICU 79.1 uses, at the commit
[`ddc6b66`](https://github.com/unicode-org/icu/tree/ddc6b66926bfac6036144ca9902992a0d6d50af9/icu4c/source/data/brkitr/dictionaries).
`data/icu-79.1/` has them unchanged, with their SHA-256 in `SHA256SUMS`.

| File | Words |
|---|--:|
| `thaidict.txt` | 26383 |
| `laodict.txt` | 30550 |
| `khmerdict.txt` | 81028 |
| `burmesedict.txt` | 41120 |
| `cjdict.txt` | 315964, each with its cost |

Nine words of `cjdict.txt` are not in the form NFKC, so ICU can never find them in a
text. They are in the table all the same, with their costs.

The words have no version of Unicode. The rules around them, and the characters
that a run can have, are those of the version that
`UnicodeSegmentationData unicodeVersion` answers. ICU 79.1 is at the same version.

To download the files again and check them:

```sh
scripts/fetch-dictionaries.sh
```

### Tables

To make the tables again, in an image that has the groups `DictionaryGenerator`,
`Burmese` and `ChineseJapaneseGenerator`:

```smalltalk
(UnicodeDictionaryGenerator on: 'data/icu-79.1' asFileReference) generate.
(UnicodeChineseJapaneseGenerator
	on: 'data/icu-79.1' asFileReference
	unicode: 'data/18.0.0' asFileReference) generate
```

The first one writes the methods `packed`, `wordCount` and `sourceChecksum` of each
language that is a list of words. The second one does it for Chinese and Japanese,
with the method `notices`. It also writes what the dictionary must know about
characters, from the Unicode Character Database.

A test counts the words of the files, looks up each of them with its cost, and makes
the table again. It also looks for 100,000 strings that are not words. So a table
that lacks a word, or has a wrong cost, fails.

### Licences

The dictionaries are not under the MIT licence of the code. Unicode, Inc. gives
them under the Unicode License V3. The list for Lao also has a licence of its
own, by Brian Eugene Wilson and Robert Martin Campbell. It asks that a copy in
binary form comes with its notice.

The list for Chinese and Japanese was made by Google for Chromium, from words of
libtabe and of IPADIC. It is under the BSD licence, with the notices of these two.
They are in the first lines of [`cjdict.txt`](../data/icu-79.1/cjdict.txt), and in
the image too: `UnicodeChineseJapaneseDictionary notices` answers them.

All the notices are in [`data/icu-79.1/LICENSE.txt`](../data/icu-79.1/LICENSE.txt).
When you give someone an image that has these packages, give this file too.

## The comparison with ICU4J

We compare the boundaries with those of ICU4J 79.1, the Java version of ICU. The
program `Compare.java` first checks what it runs:

- ICU4J 79.1 has the rules of Unicode 18.0.0, and passes the official files for
  words and lines.
- The locales of these languages have the word rules of the root locale. For lines,
  only `zh` and `ja` have rules of their own. All the questions here use the root
  locale. [Another comparison](line-rules.md#the-comparison-with-icu4j) has the rules of
  `zh` and `ja`.
- The engines are `ThaiBreakEngine`, `LaoBreakEngine`, `KhmerBreakEngine`,
  `BurmeseBreakEngine` and `CjkBreakEngine`. All of them read a dictionary.
- ICU can also be built with models (LSTM) for Thai and Burmese, but this version of
  ICU4J has none in its jar. It has a model for phrases in Japanese, which is off by
  default. So no result here comes from a model, and no text was left out. The
  program stops when an engine with a model is used.
- The dictionaries in the jar have the same words as the five files, and `cjdict.txt`
  the same costs.
- Java counts in UTF-16 units. The program changes its indices to those of
  Pharo, and checks this alone first, with characters above U+FFFF.
- ICU4J makes an engine when a text first needs it. The order of the engines then
  depends on the texts before, and with it the answer for some rare characters. The
  program makes all of them first, in the order that ICU has in C++. In the sentences
  of the treebanks below, both orders gave the same answers.

At the end, it says how many runs each engine has cut.

There are two comparisons. The first one takes all the dictionaries together, and
must find no difference. The second one takes Thai, Lao and Khmer alone, as an image
with the group `Dictionaries` does, and must explain each difference.

### All the dictionaries

There is no difference in any of these texts:

- 972 fixed texts: the cases of `rbbitst.txt`, the test file of ICU at the same
  commit, and random paragraphs. The answers of ICU4J are in
  `data/icu4j-79.1/all-dictionaries.txt`, so the tests of Pharo compare them without
  Java, on every version of Pharo.
- 10000 random paragraphs in Burmese, 10000 in Chinese, 10000 in Japanese, and 10000
  that mix all the languages. They are always the same. They have words one after the
  other, unknown characters, Katakana, halfwidth and compatibility characters,
  characters above U+FFFF, digits, marks, Korean, Latin and emoji.
- Real text: articles of Wikipedia, with their wiki markup, more than 2 MB in each
  language. `scripts/compare/corpora/wikipedia.txt` has the articles, each at one
  revision.

| Text | Boundaries of words, all the same | Boundaries of lines, all the same |
|---|--:|--:|
| Random paragraphs | 350917 | 496681 |
| Wikipedia in Burmese | 341323 | 177059 |
| Wikipedia in Chinese | 884642 | 652857 |
| Wikipedia in Japanese | 915703 | 839127 |

The runs that each engine of ICU4J has cut in these texts:

| Engine | Random | Burmese | Chinese | Japanese |
|---|--:|--:|--:|--:|
| `BurmeseBreakEngine` | 50071 | 96336 | 0 | 0 |
| `CjkBreakEngine` | 46813 | 31 | 85107 | 98135 |
| `CjkBreakEngine`, for Korean | 825 | 1 | 9 | 9 |
| `ThaiBreakEngine` | 20156 | 44 | 0 | 6 |
| `LaoBreakEngine` | 19229 | 0 | 0 | 0 |
| `KhmerBreakEngine` | 19826 | 0 | 0 | 0 |
| No dictionary for the character | 5430 | 0 | 0 | 4 |
| A model | 0 | 0 | 0 | 0 |

### How good it is for a reader

The same words as ICU are not always the right words. So we also compared with
sentences that people have cut: the test sets of three treebanks of
[Universal Dependencies](https://universaldependencies.org), release 2.19. They are
under CC BY-SA 4.0, and are not in this repository.

- The precision is the part of the words found that are right.
- The recall is the part of the words of the treebank that are found.
- A word is right when both its start and its end are.

| Treebank | Sentences | Words found | Right | Precision | Recall |
|---|--:|--:|--:|--:|--:|
| Chinese GSD, traditional characters | 500 | 12039 | 9415 | 78.20 % | 78.39 % |
| Chinese GSDSimp, simplified characters | 500 | 12466 | 9662 | 77.51 % | 80.45 % |
| Japanese GSD | 543 | 12739 | 10376 | 81.45 % | 79.61 % |

The numbers of ICU4J are the same, for each treebank: every word is the same. A
treebank has rules of its own about what is a word, so a difference is not always an
error.

### Thai, Lao and Khmer alone

Three sets of texts are compared:

- The cases for words and lines of `rbbitst.txt`, the test file of ICU, at the
  same commit. Each has the boundaries that ICU expects.
- 1272 fixed texts: the strings of these cases, and 300 random paragraphs for
  each language. The answers of ICU4J are in `data/icu4j-79.1/answers.txt`, so
  the tests of Pharo compare them without Java, on every version of Pharo.
- 10000 random paragraphs for each language, always the same. They have words
  one after the other, damaged words, unknown runs, and text mixed with spaces,
  digits, punctuation, joiners, marks, emoji and other scripts.

Boundaries in the 30000 random paragraphs:

| Kind | Place | The same | Only in ICU4J | Only here |
|---|---|--:|--:|--:|
| Words | Inside a run | 149950 | 12 | 0 |
| Words | At an end of a run | 24555 | 383 | 0 |
| Words | Elsewhere | 15829 | 1491 | 2895 |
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
do: breaks between phrases, as `ja@lw=phrase` does; the word rules of `en_US_POSIX`;
and a boundary in an empty text. `UnicodeIcuCasesTest` counts the cases for each reason. Every case for words
that has a character of a dictionary gives what ICU asks for, and so does every case
for lines in Thai, Lao, Khmer and Burmese.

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

For the real text and the treebanks, there is a second script. It downloads them
first, and checks their SHA-256:

```sh
scripts/compare/corpora/with-pharo.sh path/to/pharo path/to/Pharo.image
```

In CI, the job for Pharo 14 runs the first script after the tests. The jobs for
the other versions of Pharo run the fixed texts only, with the tests. The second
script runs in a job of its own, which no change waits for, because it needs
other sites.

## Other projects

In December 2026 we found no other project that finds these words in Pharo:

- [pharo-ai/nlp](https://github.com/pharo-ai/nlp) (MIT) cuts text at spaces and
  punctuation, and has stemmers and taggers. It has no dictionary of words.
- [mumez/squeak-ja](https://github.com/mumez/squeak-ja) (MIT) brings Japanese to
  the user interface of Squeak: translations and fonts. It does not look
  for words.
