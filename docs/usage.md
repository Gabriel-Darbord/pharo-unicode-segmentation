# Using the segments

There are four kinds of segments, each with its class and a message of
`String`:

| Class | Message | A segment is |
|---|---|---|
| `UnicodeGraphemes` | `unicodeGraphemes` | what a reader sees as one character |
| `UnicodeWords` | `unicodeWords` | a word, or what stands between two words |
| `UnicodeSentences` | `unicodeSentences` | a sentence, with the spaces after it |
| `UnicodeLines` | `unicodeLines` | what must stay on one line |

The messages are in the package `UnicodeSegmentation-Extensions`. Without it,
write `UnicodeWords on: aString`. The string can be a `ByteString`, a
`WideString` or a `Symbol`.

## Segments

The segments are a collection of strings. Every character is in one segment,
so the segments joined together are the string.

```smalltalk
| words |
words := 'Hello, world' unicodeWords.
words asArray. "#('Hello' ',' ' ' 'world')"
words size. "4"
(String empty join: words) = words string. "true"
words detect: [ :each | each size = 1 ]. "','"
```

The segments are computed while they are read. An iteration that stops early
does not read the rest of the string: `detect:` above reads only the first two
segments and what the rules need after them. `first:` does the same, and
answers fewer segments when there are not enough:

```smalltalk
('Hello, world' unicodeGraphemes first: 3) asArray. "#('H' 'e' 'l')"
('Hi' unicodeGraphemes first: 3) asArray. "#('H' 'i')"
```

`reverseDo:` gives the segments from the last one. `startsAndEndsDo:` and
`reverseStartsAndEndsDo:` give the first and the last index of each segment,
and make no copy.

## Boundaries

A boundary is an index of the string: it is before the character at that index.
The first boundary is 1, and the last is the size of the string plus 1.

```smalltalk
| words |
words := 'Hello, world' unicodeWords.
words boundaries. "#(1 6 7 8 13)"
words isBoundary: 7. "true"
words isBoundary: 9. "false"
words nextBoundaryAfter: 9. "13"
words previousBoundaryBefore: 9. "8"
words segmentAt: 9. "'world'"
words intervalAt: 9. "(8 to: 12)"
```

`nextBoundaryAfter:` answers nil when there is no boundary after the index, and
`previousBoundaryBefore:` when there is none before it.

These questions can start at any index. The object keeps what it learns to
answer the next question, so:

- keep the same object for many questions about one string;
- make a new object when the string changes;
- do not share one object between processes.

## Moving a cursor

A cursor of an editor stands on a boundary of the graphemes. The arrow keys
move it to the next one or to the previous one, and an erase removes what is
between the two:

```smalltalk
| text graphemes cursor |
text := 'cafe' , (String with: 16r301 asCharacter) , '!'.
graphemes := text unicodeGraphemes.
cursor := graphemes previousBoundaryBefore: 6. "4"
(graphemes segmentAt: cursor) size. "2"
```

For a double click, `unicodeWords intervalAt:` answers what to select. In a
language that puts no space between words, such as Thai or Japanese,
`UnicodeDictionaryWords` answers a whole word: see
[Words from a dictionary](dictionaries.md).

## Words without what is between them

```smalltalk
| words |
words := 'It costs $3.50, no?' unicodeWords.
words words. "#('It' 'costs' '3.50' 'no')"
words isWordAt: 4. "true"
words isWordAt: 3. "false"
```

A segment is a word when it holds a letter or a number of any script.
`wordsDo:` gives them one by one.

## Cutting a label

```smalltalk
'Hello world' unicodeGraphemes truncateTo: 5. "'Hell…'"
'Hello world' unicodeGraphemes truncateTo: 5 ellipsis: '...'. "'He...'"
'Hello' unicodeGraphemes truncateTo: 5 ellipsis: '...'. "'Hello'"
```

Without a second argument, the ellipsis is U+2026.

The result never has more graphemes than asked for, the ellipsis included. A
string that is short enough is left as it is. Only the start of a long string
is read.

## Wrapping a paragraph

`wrapTo:measuredBy:` answers the lines of a text. The block takes a part of the
text and answers its width. The unit is yours: characters, graphemes or pixels.

```smalltalk
| text |
text := 'The quick brown fox' , String lf , 'jumps.'.
(text unicodeLines wrapTo: 10 measuredBy: [ :part | part unicodeGraphemes size ]) asArray. "#('The quick' 'brown fox' 'jumps.')"
```

In a user interface, the block asks the font: `[ :part | aFont widthOfString:
part ]`.

- The spaces and the line end at the end of a line are not in the line, and are
  not measured.
- A part that is wider than the width, such as a very long word, is cut between
  two graphemes. A grapheme that is itself too wide is alone on its line, with
  the spaces and the line end that follow it.
- UAX #14 allows a break between a space and a combining mark after it. These
  two are one grapheme, so the wrap does not use that break.
- An empty text has no line, and a line end at the end of the text does not add
  an empty line.
- The block must answer at least as much for a longer part as for a shorter one
  that begins at the same place. It is called several times for each line, not
  once for each character.

`UnicodeDictionaryLines` wraps in the same way, and also breaks between
[the words of Thai, Lao, Khmer and Burmese](dictionaries.md).

`wrapIntervalsTo:measuredBy:` answers the intervals of the lines in the text
instead of copies.

The breaks themselves are there too:

```smalltalk
| lines |
lines := ('One two' , String lf , 'three') unicodeLines.
lines mandatoryBreaks. "#(9 14)"
lines allowedBreaks. "#(5)"
```

The end of the text is a mandatory break. The start of the text is a boundary,
but not a break.

An allowed break is only a place where a line can end. The wrap takes the last one
that fits. Where there is none, it cuts between two graphemes, which is not a break of
the rules.

### Chinese and Japanese lines

Without anything else, the lines follow UAX #14. You can ask for the rules of a locale,
in the style `#strict`, `#normal` or `#loose`:

```smalltalk
| text |
text := 'やっぱり'.
text unicodeLines asArray. "#('やっ' 'ぱ' 'り')"
(text unicodeLinesForLocale: 'ja' style: #normal) asArray. "#('や' 'っ' 'ぱ' 'り')"
(UnicodeLines on: text locale: 'ja' style: #strict) asArray. "#('やっ' 'ぱ' 'り')"
```

The result answers all the questions of this page. [Line rules for Chinese and
Japanese](line-rules.md) has the differences, and a recipe for a user interface.
