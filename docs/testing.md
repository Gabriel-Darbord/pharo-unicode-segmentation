# Tests

Load the group `Tests` and run the packages `UnicodeSegmentation-Tests` and
`UnicodeSegmentation-DictionaryTests`:

```smalltalk
Metacello new
	baseline: 'UnicodeSegmentation';
	repository: 'tonel://path/to/pharo-unicode-segmentation/src';
	load: 'Tests'
```

The tests read `data/` and the pages of `docs/` from the repository that the
package was loaded from. When it is somewhere else, say where:

```smalltalk
UnicodeDataFiles directory: 'path/to/pharo-unicode-segmentation/data/18.0.0' asFileReference
```

## Official files

`UnicodeOfficialFilesTest` runs the four test files of Unicode. For every case
it checks each index of the string, those with a boundary and those without
one, in three ways: forward, backward, and by a question about that index alone.
No case is left out, and the test asserts the number of cases, so a file that
is cut short fails.

| File | Cases |
|---|--:|
| `GraphemeBreakTest.txt` | 853 |
| `WordBreakTest.txt` | 1944 |
| `SentenceBreakTest.txt` | 512 |
| `LineBreakTest.txt` | 19346 |

## Normalization

`UnicodeNormalizationFileTest` reads `NormalizationTest.txt`, the official file for the
[normalization forms](normalization.md). It has 20171 cases, and the test asserts this
number. Each case has a string and its four forms. The test normalizes all five in the
four forms, and also checks the quick answers.

The head of the file has a rule for the characters that the file does not name: no form
changes them. The test checks it for every other code point, up to U+10FFFF.

`UnicodeNormalizationTest` has short strings, the origins of the characters, and a text
of only marks, which must not be slow.

## Random strings

`UnicodeRandomStringsTest` makes strings from characters of every class, and
checks what must be true of any string: the segments joined together are the
string, and all ways to find a boundary agree. The tests of the reading count
the characters that are read, so that a text cannot take a time that grows with
the square of its length. The tests of the examples run the code of the class
comments, of the README and of these pages.

## Dictionaries

The tests of `UnicodeSegmentation-DictionaryTests` count the words of each
dictionary, look up all of them with their costs, and look for 100,000 strings
that are not words. They run the cases of the test file of ICU, and compare
fixed texts with the answers of ICU4J. They also count the characters that are
read in long runs.

Some tests look for errors that we planted, to know that a check can fail: a
table that is cut short, a word that is missing, a wrong cost, and an index that
is wrong after a character outside of the Basic Multilingual Plane.

[Words from a dictionary](dictionaries.md#the-comparison-with-icu4j) has the
comparison with ICU4J itself, on random text and on real text, and how to repeat
it.

## Line rules

`UnicodeLineRulesTest` checks the rules of each locale and style, and each line of the
table in [Line rules for Chinese and Japanese](line-rules.md#what-the-styles-change).
`UnicodeLineRulesGeneratorTest` reads the files of ICU again and compares them with the
tables in the image. `UnicodeLineRulesComparisonTest` compares the breaks and the wrapped
lines of fixed texts with the answers of ICU4J.

Here too, some tests plant errors: a wrong class for a small Kana, a mandatory break
that is missing, and an index that is wrong after an emoji.

The [whole comparison](line-rules.md#the-comparison-with-icu4j) needs Java.

## Other implementations

The official files do not have every combination. So we also compared the
boundaries of random strings with those of two other implementations of the same
version of Unicode, 18.0.0:

- [unicode-segmentation](https://crates.io/crates/unicode-segmentation) 1.14.0,
  in Rust: graphemes, words and sentences;
- [uniseg](https://github.com/rivo/uniseg) at commit `3a370411ca06`, in Go: all
  four. No tagged version of it is at Unicode 18.0.0.

The strings have 1 to 12 characters, 100,000 strings for each kind. A class is
a set of characters that have the same values of all the properties the rules
read. Each class is drawn as often as another, so rare values are not rare.

| Kind | Rust: strings that differ | Go: strings that differ |
|---|--:|--:|
| Graphemes | 0 | 7917 |
| Words | 0 | 370 |
| Sentences | 0 | 579 |
| Lines | not in the crate | 480 |

We looked for the cause of each difference. For graphemes, words and sentences,
the Rust crate agrees with this package on every string. For lines, each cause
is a rule of UAX #14 that uniseg does not apply in some situation.

| Kind | What uniseg does | Rule |
|---|---|---|
| Graphemes | Two parts of the state it hands from one cluster to the next use the same bit. So it joins a consonant to what is before it, with no linker there | GB9c, GB999 |
| Graphemes | It forgets a linker that comes just after a control character or a character of the class Prepend | GB9c |
| Words | After a joiner, it forgets that a pictograph such as U+2139 is also a letter | WB5 to WB13b |
| Words | It joins two spaces with a joiner between them | WB3d |
| Words | It joins a joiner and a pictograph with an Extend character between them | WB3c |
| Sentences | It breaks between the spaces after `?` or `!` and the line end that follows them | SB10 |
| Lines | It forgets that nothing, or a character that is not East Asian, was before a quotation mark, when that is a line end, a space or a joiner, or when only marks follow the quotation mark | LB19a |
| Lines | It breaks before a vowel sign after U+25CC DOTTED CIRCLE, or before U+25CC in a syllable | LB28a |
| Lines | It breaks between an unassigned pictograph and a skin tone | LB30b |
| Lines | It breaks between a skin tone and a character such as `%` | LB23a |
| Lines | It breaks inside the pair of regional indicators after a quotation mark | LB30a |
| Lines | It does not break before U+FFFC after a Hebrew letter and a hyphen | LB20 |
| Lines | When it looks ahead, it takes the marks of Thai, Khmer and other such scripts for letters | LB1, LB20a |
| Lines | After an opening quotation mark and a space, it joins a combining mark to the space | LB10 |

### To repeat it

Write the strings:

```smalltalk
UnicodeImplementationComparison new writeStrings: 100000 to: 'strings.txt' asFileReference
```

Give them to the two programs of `scripts/compare`. The files `go.sum` and
`Cargo.lock` name the exact versions.

```sh
(cd scripts/compare/uniseg && go run .) < strings.txt > uniseg.txt
grep -v '^L' strings.txt > strings-gws.txt
cargo run --release --manifest-path scripts/compare/unicode-segmentation/Cargo.toml < strings-gws.txt > rust.txt
```

Then ask for the strings that differ:

```smalltalk
UnicodeImplementationComparison new differencesBetween: 'strings.txt' asFileReference and: 'uniseg.txt' asFileReference
```
