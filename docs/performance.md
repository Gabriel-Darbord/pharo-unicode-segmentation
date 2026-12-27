# Speed and size

## Speed

Each text has 1,000,000 characters. The times are in milliseconds, in Pharo 14
on an Apple M5 Max, in December 2026. They say how the kinds and the directions
compare; your machine gives other numbers.

- **Forward** finds every boundary from the start to the end.
- **Backward** finds every boundary from the end to the start.
- **Each index** asks for the previous boundary at each index, from the end to
  the start.

| Text | Kind | Forward | Backward | Each index |
|---|---|--:|--:|--:|
| ASCII | Graphemes | 15 | 173 | 193 |
| ASCII | Words | 14 | 92 | 179 |
| ASCII | Sentences | 9 | 20 | 124 |
| ASCII | Lines | 12 | 53 | 164 |
| Accented Latin | Graphemes | 16 | 174 | 195 |
| Accented Latin | Words | 16 | 109 | 185 |
| Accented Latin | Sentences | 10 | 24 | 133 |
| Accented Latin | Lines | 13 | 55 | 165 |
| CJK | Graphemes | 16 | 175 | 209 |
| CJK | Words | 15 | 157 | 210 |
| CJK | Sentences | 10 | 26 | 154 |
| CJK | Lines | 17 | 181 | 214 |
| Emoji | Graphemes | 16 | 94 | 189 |
| Emoji | Words | 16 | 94 | 190 |
| Emoji | Sentences | 9 | 13 | 44 |
| Emoji | Lines | 16 | 91 | 189 |
| Devanagari | Graphemes | 18 | 121 | 197 |
| Devanagari | Words | 15 | 94 | 184 |
| Devanagari | Sentences | 10 | 21 | 129 |
| Devanagari | Lines | 12 | 50 | 162 |
| Combining marks | Graphemes | 9 | 17 | 45 |
| Combining marks | Words | 9 | 17 | 45 |
| Combining marks | Sentences | 9 | 17 | 45 |
| Combining marks | Lines | 9 | 17 | 45 |
| Regional indicators | Graphemes | 12 | 91 | 176 |
| Regional indicators | Words | 12 | 91 | 175 |
| Regional indicators | Sentences | 9 | 13 | 40 |
| Regional indicators | Lines | 12 | 91 | 175 |

Combining marks and regional indicators are texts made to be hard: one million
accents on nothing, and one million halves of flags. A rule that looks back
over them for each character would take a time that grows with the square of the
length.

To repeat the measure, load the group `Tests` and run:

```smalltalk
UnicodeSegmentationBenchmark new report
```

### Dictionaries

These are the times of `UnicodeDictionaryWords` and `UnicodeDictionaryLines`,
again for 1,000,000 characters and in Pharo 14, with all the dictionaries. They
come from a slower computer with Windows, which also ran other programs. The
rows for ASCII say how the two computers compare.

| Text | Kind | Forward | Backward | Each index |
|---|---|--:|--:|--:|
| Thai | Words | 399 | 539 | 758 |
| Thai | Lines | 405 | 576 | 783 |
| Lao | Words | 323 | 543 | 678 |
| Lao | Lines | 348 | 571 | 732 |
| Khmer | Words | 362 | 534 | 683 |
| Khmer | Lines | 354 | 562 | 737 |
| Burmese | Words | 312 | 519 | 629 |
| Burmese | Lines | 369 | 534 | 701 |
| Chinese | Words | 414 | 805 | 933 |
| Chinese | Lines | 294 | 680 | 641 |
| Japanese | Words | 445 | 751 | 901 |
| Japanese | Lines | 307 | 638 | 682 |
| A Thai run that can be read in many ways | Words | 430 | 719 | 898 |
| A Thai run that can be read in many ways | Lines | 489 | 667 | 868 |
| A Thai run where no word is known | Words | 590 | 740 | 685 |
| A Thai run where no word is known | Lines | 518 | 715 | 796 |
| One Japanese sentence, again and again | Words | 369 | 727 | 818 |
| One Japanese sentence, again and again | Lines | 281 | 871 | 875 |
| A Japanese run without a certain cut | Words | 625 | 1366 | 1350 |
| A Japanese run without a certain cut | Lines | 250 | 589 | 550 |
| Katakana | Words | 373 | 1120 | 1225 |
| Katakana | Lines | 309 | 740 | 628 |
| ASCII | Words | 61 | 208 | 352 |
| ASCII | Lines | 36 | 123 | 315 |

Each text is one paragraph, and the runs have no space. In Thai, words that begin
alike lead to the same places again and again. The run keeps the answers of the
dictionary for these places, so the work for one cut has a limit that does not
depend on the length of the run. `UnicodeDictionaryNavigationTest` counts the
characters that are read when the length of these texts doubles, up to more than
100,000: the number for each character stays the same, forward, backward and
from each index.

```smalltalk
UnicodeDictionaryBenchmark new report
```

When the length doubles, the time doubles too. This is one run of 1,000,000
characters, then one of 2,000,000, in milliseconds. "One question" asks a new
object for the word in the middle.

| Text | Characters | One question | Forward | Backward |
|---|--:|--:|--:|--:|
| A Thai run that can be read in many ways | 1000000 | 324 | 423 | 572 |
| A Thai run that can be read in many ways | 2000000 | 611 | 803 | 1192 |
| A Thai run where no word is known | 1000000 | 636 | 555 | 766 |
| A Thai run where no word is known | 2000000 | 1365 | 1061 | 1481 |
| One Japanese sentence, again and again | 999996 | 0 | 328 | 758 |
| One Japanese sentence, again and again | 1999998 | 0 | 774 | 1561 |
| A Japanese run without a certain cut | 1000000 | 939 | 615 | 1473 |
| A Japanese run without a certain cut | 2000000 | 1780 | 1120 | 2746 |
| Katakana | 1000000 | 443 | 362 | 1205 |
| Katakana | 2000000 | 966 | 747 | 2332 |

ICU reads a whole run before it gives its first cut. In Chinese and Japanese, the
class `UnicodeCheapestRun` reads only up to a place that no word goes over. The
cut there is certain, whatever comes later. In most texts there is one after a few
characters, so a question about one place reads only what is near it. A text can
have none, such as the word つま written again and again. Then the first question
reads the run from its start, as it does in Thai, and the object keeps the answer. The
same is true near the rare marks U+16FF0 and U+16FF1, as their cuts depend on the
whole run.

```smalltalk
UnicodeDictionaryBenchmark new growth
```

### Normalization

These are the times to put a text of 1,000,000 characters in a [normalization
form](normalization.md), in milliseconds, on the computer of the first table. "NFC again"
is for a text that is in NFC already, as most texts are. "NFD to NFC" starts from the
text in NFD, which has more characters when letters have accents.

| Text | NFC again | NFC to NFD | NFD to NFC |
|---|--:|--:|--:|
| ASCII | 0 | 0 | 0 |
| Accented Latin | 0 | 83 | 54 |
| CJK | 8 | 8 | 8 |
| Emoji | 8 | 8 | 8 |
| Devanagari | 8 | 9 | 9 |
| Combining marks | 42 | 8 | 42 |
| Regional indicators | 8 | 8 | 8 |
| Bengali | 73 | 7 | 73 |
| Tamil | 53 | 8 | 53 |
| Korean | 6 | 155 | 163 |

Pharo keeps the first two texts in one byte for each character. No character below
U+0100 changes in NFC, so such a string needs no reading.

The texts in Bengali and Tamil, and the one of marks, have characters that can join the
one before them. So they must be normalized to know that they are in NFC. The same is
true of Burmese, and of Hindi with a nukta, which the text in Devanagari does not have.
The time grows with the number of the marks, and not with its square.

```smalltalk
UnicodeSegmentationBenchmark new normalizationReport
```

### Line rules

These are the times of the six sets of [line rules](line-rules.md), for 1,000,000
characters of Chinese and Japanese, in Pharo 14 on the computer with Windows. The
first row has the rules of UAX #14, which `unicodeLines` uses. The last column is the
size of the table of each set, in bytes.

| Rules | Forward | Backward | Each index | Table |
|---|--:|--:|--:|--:|
| `line` | 22 | 168 | 258 | 63528 |
| `line_normal` | 24 | 190 | 258 | 63528 |
| `line_loose` | 24 | 204 | 272 | 64080 |
| `line_cj` | 22 | 148 | 255 | 63528 |
| `line_normal_cj` | 24 | 179 | 276 | 64080 |
| `line_loose_cj` | 25 | 224 | 262 | 68168 |

A set takes no memory for its table before a text needs it.

```smalltalk
UnicodeSegmentationBenchmark new lineRulesReport
```

### Why a question about the previous boundary is fast

The rules read forward. To answer a question about an index, the object starts
from an earlier place, reads up to the index, and keeps the boundaries it finds
on the way. The next question near this index is answered from what it kept.

The earlier place must be one where the rules need nothing from before. In
ordinary text there is one within a few characters. In a text such as one
million regional indicators there is none, because the pairs count from the
first one. Then the object reads from the start, once, and keeps the
boundaries.

### Wrapping

`wrapTo:measuredBy:` calls the block for a number of parts that grows with the
number of lines and with the logarithm of the breaks in a line. A word that is
longer than a line is not measured again as a whole for each line it fills.

This table counts the characters that the wrap reads, and those that it gives to the
block, for each character of the text. The width is a number of characters. The rules
are those of `ja` in the style loose, which has the most breaks. The numbers are the
same for texts of 12,500, 25,000, 50,000 and 100,000 characters, so the work does not
grow with the square of the length.

| Text, again and again | Width | Read | Given to the block |
|---|--:|--:|--:|
| やっぱり、コーヒー。 | 0 | 5.40 | 2.40 |
| やっぱり、コーヒー。 | 40 | 3.85 | 9.40 |
| やっぱり、コーヒー。 | 1000000 | 2.80 | 2.64 |
| `a`, one long unit | 0 | 4.00 | 2.00 |
| `a`, one long unit | 40 | 2.27 | 9.25 |
| `a`, one long unit | 1000000 | 1.00 | 1.00 |
| `…` | 0 | 5.00 | 2.00 |
| `…` | 40 | 3.85 | 8.25 |
| `…` | 1000000 | 3.00 | 2.31 |

```smalltalk
UnicodeSegmentationBenchmark new wrappingReport
```

## Size

In the image, in bytes:

| What | Bytes |
|---|--:|
| Packed properties, always there | 14600 |
| Table for graphemes | 39264 |
| Table for words | 50872 |
| Table for sentences | 47504 |
| Table for lines | 63528 |

The other [line rules](#line-rules) have a table each, only when they are used.

A table is made when its kind is first used, in a few tens of milliseconds at
most for all four. `UnicodeBreakContext resetAutomata` frees them. This gives
the numbers again:

```smalltalk
UnicodeSegmentationBenchmark new sizes
```

### Dictionaries

These tables are there only when the packages of the languages are loaded. The
sizes are in bytes, and the times are those of the computer with Windows.

| File | Words | Packed | Table | To make the table, in milliseconds | To look at one place, in nanoseconds |
|---|--:|--:|--:|--:|--:|
| `thaidict.txt` | 26383 | 125504 | 152072 | 12 | 416 |
| `laodict.txt` | 30550 | 159176 | 195600 | 16 | 392 |
| `khmerdict.txt` | 81028 | 449568 | 523488 | 47 | 580 |
| `burmesedict.txt` | 41120 | 240096 | 302416 | 26 | 535 |
| `cjdict.txt` | 315964 | 1389168 | 2779896 | 160 | 158 |

To look at one place is to find every word that starts there.

The packed string is always there. The table is made when a text first needs it,
and `UnicodeDictionary reset` frees it. This gives the numbers again:

```smalltalk
UnicodeDictionaryBenchmark new sizes
```

The file of a saved Pharo 14 image grows by this much, compared with an image
that has only the default group:

| Loaded | Growth, in bytes |
|---|--:|
| `Thai` | 369920 |
| `Lao` | 435312 |
| `Khmer` | 1016536 |
| `Burmese` | 598232 |
| `ChineseJapanese` | 3025008 |
| `ChineseJapanese`, with its tables made | 5993048 |
| `Dictionaries` | 1604720 |
| `Dictionaries`, with the three tables made | 2531840 |
| All five | 5010928 |
| All five, with all the tables made | 9153872 |

This is more than the packed strings, because the version control of Pharo keeps
a copy of the source of the methods it loads.

These numbers are from before `ChineseJapanese` needed the package for normalization,
which is small beside its dictionary.

A Pharo 14 image has 67 MB. The dictionary of Chinese and Japanese adds less than
a tenth of it, so it is in the code as the others are, and no file has to be read
when a program runs.

### Normalization

The package has a packed string of 17496 bytes. The tables take 246848 bytes, and are
made in 12 milliseconds when a text first needs them. The four forms share them.

### The form of the table with costs

The dictionary of Chinese and Japanese has 315,964 words, and a cost for each. We
measured three forms of its table in Pharo 14, with the same 663,990 characters
of real text. All three gave the same cuts.

| Form | Compressed, in bytes | In memory, in bytes | To load, in milliseconds | For each character, in nanoseconds |
|---|--:|--:|--:|--:|
| A tree in the order of its depth | 1033025 | 2779904 | 114 to 149 | 130 |
| A double-array tree | 1849374 | 10117304 | 564 to 608 | 87 |
| Sorted words, each without what it shares with the one before | 1052325 | 3597000 | 123 to 130 | 304 |

`UnicodeWordCosts` has the first form: it is the smallest one, and the fastest to
load. The double-array tree looks up a character faster, but it needs more than
three times the memory. Only 40 % of its places were used. With all of them used,
it would still need 4 MB.

The present dictionaries of the other languages have a fourth form, a graph where
words also share their ends. With costs, words can share very few ends: the graph
had 113,071 nodes and 384,234 entries. It also gives 8 bits to a character, which
is not enough here. So it had no advantage.
