# UnicodeSegmentation

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/Pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-unicode-segmentation/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-unicode-segmentation/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

UnicodeSegmentation cuts a Pharo string where a reader expects it: between
graphemes, words and sentences, and where a line can break. An emoji, a letter
with its accent or a Devanagari conjunct stays in one piece.

It follows the rules of [UAX #29](https://www.unicode.org/reports/tr29/) and
[UAX #14](https://www.unicode.org/reports/tr14/) at Unicode 18.0.0, and passes
every case of the four official test files. It is written in Pharo only, and
needs no other project, no network and no data file.

## Example

```smalltalk
| family |
family := String withAll: (#( 16r1F469 16r200D 16r1F467 33 ) collect: [ :each | each asCharacter ]).
family size. "4"
family unicodeGraphemes size. "2"
family unicodeGraphemes first size. "3"
```

The string is a woman, a joiner, a girl and an exclamation mark. The first
three make one emoji on the screen, so they are one grapheme.

```smalltalk
'Hello, world' unicodeWords words. "#('Hello' 'world')"
'Is it 3.5? Yes.' unicodeSentences asArray. "#('Is it 3.5? ' 'Yes.')"
('A well-known fact' unicodeLines wrapTo: 7 measuredBy: [ :line | line size ]) asArray. "#('A well-' 'known' 'fact')"
```

With an optional dictionary, it also finds the words of Thai, Lao, Khmer,
Burmese, Chinese and Japanese text, which has no space between them:

```smalltalk
(UnicodeDictionaryWords on: 'ภาษาไทยง่าย') words. "#('ภาษา' 'ไทย' 'ง่าย')"
(UnicodeDictionaryWords on: '京都に行く') words. "#('京都' 'に' '行く')"
```

Another optional group puts a text in one of the four normalization forms, so that two
ways to write the same letters are equal:

```smalltalk
| decomposed |
decomposed := String with: $e with: 16r301 asCharacter.
decomposed = 'é'. "false"
(UnicodeNormalizationForm nfc normalize: decomposed) = 'é'. "true"
```

For the lines of Chinese and Japanese, you can ask for the strict, normal or loose
rules, as in CSS:

```smalltalk
('やっぱり' unicodeLinesForLocale: 'ja' style: #strict) asArray. "#('やっ' 'ぱ' 'り')"
('やっぱり' unicodeLinesForLocale: 'ja' style: #loose) asArray. "#('や' 'っ' 'ぱ' 'り')"
```

## Load

```smalltalk
Metacello new
	baseline: 'UnicodeSegmentation';
	repository: 'github://Gabriel-Darbord/pharo-unicode-segmentation:main/src';
	load
```

This adds five methods to `String`, all with names that begin with `unicode`.
To leave them out, load the group `Core` and write
`UnicodeGraphemes on: aString` in place of `aString unicodeGraphemes`.

The dictionaries are not in the default group. Name the languages that you need:
`Thai`, `Lao`, `Khmer`, `Burmese` and `ChineseJapanese`, as in
`#( 'default' 'Burmese' 'ChineseJapanese' )`. The group `Dictionaries` has Thai,
Lao and Khmer. The dictionary of Chinese and Japanese is the largest one: it
adds 3 MB to an image, and 3 MB more when it is used.

The group `Normalization` is not in the default group either. It needs no other
package of this project, so another project can load it alone.

## What it does not cover

- Without the optional dictionaries, Thai, Lao, Khmer and Burmese text is not
  cut into words, and its lines break only at spaces and at characters such as
  ZERO WIDTH SPACE. In Chinese and Japanese text, each character is then a word,
  except Katakana. There is no dictionary for other languages, such as Tai Lü.
- A dictionary is a list of words. It is not an analysis of the grammar: it does
  not say that a word is a verb, and it does not give its basic form.
- Only lines have rules for a language, and only for Chinese, Japanese and Korean. For
  example, `Mr. Smith` has a sentence end after `Mr.`
- The size of a string and the meaning of its indices do not change: a grapheme
  is a part of a string, not a new kind of character.
- It does not change case or sort text, and does not measure it. It normalizes a text
  only when you ask for it: the segments are always parts of your string.
- It does not draw. It says where lines end, for a width that your block measures. A
  user interface, such as [Bloc](https://github.com/pharo-graphics/Bloc), draws them.

## Documentation

- [Using the segments](docs/usage.md): boundaries, moving a cursor, cutting a
  label, wrapping a paragraph
- [Words from a dictionary](docs/dictionaries.md): Thai, Lao, Khmer, Burmese,
  Chinese and Japanese, and the comparison with ICU
- [Line rules for Chinese and Japanese](docs/line-rules.md): strict, normal and loose,
  the rules of each locale, and a recipe for a user interface
- [Normalization](docs/normalization.md): the forms NFC, NFD, NFKC and NFKD, and the
  place in the original text of each character
- [Rules and limits](docs/rules.md): what each kind follows, and what it leaves
  out
- [Unicode data](docs/unicode-data.md): the files, the tables, and how to move
  to another Unicode version
- [Speed and size](docs/performance.md): measures, and how to repeat them
- [Tests](docs/testing.md): the official files, and the comparison with other
  implementations
- [Changelog](CHANGELOG.md)

## Licence

The code is under the [MIT licence](LICENSE). The files in `data/` and the
tables made from them are data of Unicode, Inc., under the
[Unicode License V3](data/LICENSE.txt). The dictionaries come from ICU 79.1 and
have [their own notices](data/icu-79.1/LICENSE.txt); the one for Lao, and the
one for Chinese and Japanese, have licences of their own.
