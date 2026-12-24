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
again for 1,000,000 characters and in Pharo 14, but on a slower computer with
Windows. The rows for ASCII say how the two
computers compare.

| Text | Kind | Forward | Backward | Each index |
|---|---|--:|--:|--:|
| Thai | Words | 253 | 395 | 580 |
| Thai | Lines | 256 | 424 | 542 |
| Lao | Words | 217 | 386 | 554 |
| Lao | Lines | 241 | 418 | 542 |
| Khmer | Words | 259 | 401 | 537 |
| Khmer | Lines | 253 | 443 | 594 |
| A run that can be read in many ways | Words | 282 | 460 | 565 |
| A run that can be read in many ways | Lines | 303 | 459 | 603 |
| A run where no word is known | Words | 340 | 429 | 479 |
| A run where no word is known | Lines | 330 | 452 | 468 |
| ASCII | Words | 43 | 174 | 308 |
| ASCII | Lines | 34 | 100 | 258 |

Each text is one paragraph, and the runs have no space. Words that begin alike
lead to the same places again and again. The run keeps the answers of the
dictionary for these places, so the work for one cut has a limit that does not
depend on the length of the run. `UnicodeDictionaryNavigationTest` counts the
characters that are read when the length of these texts doubles, up to more than
100,000: the number for each character stays the same, forward, backward and
from each index.

```smalltalk
UnicodeDictionaryBenchmark new report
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

## Size

In the image, in bytes:

| What | Bytes |
|---|--:|
| Packed properties, always there | 14600 |
| Table for graphemes | 39264 |
| Table for words | 50872 |
| Table for sentences | 47504 |
| Table for lines | 63528 |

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
| `thaidict.txt` | 26383 | 125504 | 152072 | 20 | 758 |
| `laodict.txt` | 30550 | 159176 | 195600 | 21 | 523 |
| `khmerdict.txt` | 81028 | 449568 | 523488 | 64 | 900 |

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
| `Thai` | 469672 |
| `Lao` | 534848 |
| `Khmer` | 1116336 |
| `Dictionaries` | 1702160 |
| `Dictionaries`, with the three tables made | 2441400 |

This is more than the packed strings, because the version control of Pharo keeps
a copy of the source of the methods it loads.
