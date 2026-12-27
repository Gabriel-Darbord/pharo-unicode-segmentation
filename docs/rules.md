# Rules and limits

## What is followed

| Kind | Rules | Class with the rules |
|---|---|---|
| Graphemes | UAX #29, extended grapheme clusters, GB9c included | `UnicodeGraphemeContext` |
| Words | UAX #29, default word boundaries | `UnicodeWordContext` |
| Sentences | UAX #29, default sentence boundaries | `UnicodeSentenceContext` |
| Lines | UAX #14, without tailoring | `UnicodeLineContext` |
| Lines of a locale and a style, when you ask for them | UAX #14 with the changes of ICU 79.1 | `UnicodeTailoredLineContext` and its subclasses |

`UnicodeSegmentationData unicodeVersion` answers the version of Unicode. The
rules and the data are always of the same version.

Each rule in the code has the number it has in the Unicode text. An object of
these classes is what must be remembered of the text before an index:
`after:` answers the one that follows a character, and `verdictBefore:` says
whether there is a boundary before a character. Some rules need the characters
that follow; then the verdict is a `UnicodeBreakLookahead`.

The rules do not run for each character of a string. `UnicodeBreakAutomaton`
tries them once on every kind of character in every situation, and keeps the
verdicts in a table. The table is made at the first use and kept, in a
saved image too.

When Metacello loads the package, it removes the tables, so an update uses the
new rules and the new data. Nothing else removes them. After you change a rule
in the image, or load the package without Metacello (a pull or a checkout in
Iceberg), run:

```smalltalk
UnicodeBreakContext resetAutomata
```

## What is left out

**Dictionaries.** Thai, Lao, Khmer, Myanmar and some other scripts put no space
between words. To find their words, or a place to break their lines, a program
needs a dictionary. The four default kinds have none, and [two optional
classes](dictionaries.md) have one for Thai, Lao, Khmer, Burmese, Chinese and
Japanese. For line breaks, the
default does what UAX #14 asks in that case (rule LB1): it treats these
characters as letters, and as combining marks those that are marks. So a line
breaks at spaces, at punctuation, and at ZERO WIDTH SPACE, which a writer can
put between the words. In Chinese and Japanese, a line can break between most
characters. The default words put a boundary on each side of an ideograph and of
a Hiragana, so a word there is not a real word.

**Languages.** The rules look at the characters only. They do not know the
abbreviations of a language. UAX #14 and UAX #29 allow a program to change the rules
for such needs. This package does it for one need only: the [strict, normal and loose
lines](line-rules.md) of Chinese and Japanese. You must ask for them. The locale of the
image is never read.

**Styles of CSS.** The styles strict, normal and loose are those of `line-break`. Its
other values have no style here, and there is no `word-break` setting.

**Hyphenation.** A line can break after a SOFT HYPHEN that is in the text, but
no hyphen is shown and no word is cut at its syllables.

## Strings

Indices are those of the Pharo string, by code point. Any string is accepted,
also one with unassigned code points or surrogates: they have the properties
that Unicode gives them. Unicode ends at U+10FFFF, but Pharo has characters
above it. They are treated as U+10FFFF, which is never assigned.
