# Line rules for Chinese and Japanese

In Chinese and Japanese, a line can end between most characters. Printers and
editors do not agree on the exceptions. A strict rule does not let a line begin
with a small Kana, such as っ. A loose rule allows it, and fills narrow columns
better. CSS has the same choice, in its property `line-break`.

This project has the rules that ICU 79.1 has for this. You choose a locale and a
style:

```smalltalk
| parts |
parts := [ :style | (UnicodeLines on: 'やっぱり……' locale: 'ja' style: style) asArray ].
parts value: #strict. "#('やっ' 'ぱ' 'り……')"
parts value: #normal. "#('や' 'っ' 'ぱ' 'り……')"
parts value: #loose. "#('や' 'っ' 'ぱ' 'り…' '…')"
```

When you do not ask, nothing changes: `UnicodeLines on: aString` follows UAX #14,
and never looks at the locale of the image or of the computer.

## Ways to ask

| Code | Rules |
|---|---|
| `UnicodeLines on: aString` | UAX #14 |
| `UnicodeLines on: aString locale: 'ja' style: #loose` | those of a locale and a style |
| `UnicodeLines on: aString rules: someRules` | those of a `UnicodeLineRules`, which many texts can share |
| `aString unicodeLinesForLocale: 'ja' style: #loose` | the same as the second, from the package `UnicodeSegmentation-Extensions` |
| `UnicodeDictionaryLines on: aString locale: 'ja' style: #loose` | with the [dictionaries](dictionaries.md) that are loaded |
| `UnicodeDictionaryLines on: aString dictionaries: aCollection rules: someRules` | with some of the dictionaries |

The object answers the same questions as before. They all follow the rules that
you chose:

```smalltalk
| rules lines |
rules := UnicodeLineRules locale: 'ja' style: #normal.
lines := UnicodeLines on: 'やっぱり' , String lf , 'コーヒー' rules: rules.
lines allowedBreaks. "#(2 3 4 7 8 9)"
lines mandatoryBreaks. "#(6 10)"
lines isAllowedBreak: 2. "true"
lines isMandatoryBreak: 6. "true"
lines nextBoundaryAfter: 2. "3"
lines previousBoundaryBefore: 9. "8"
(lines wrapTo: 3 measuredBy: [ :part | part size ]) asArray. "#('やっぱ' 'り' 'コーヒ' 'ー')"
```

Two objects can have different rules at the same time. One does not change the
other.

A mandatory break, after a line end, is the same in all the rules.

## Which rules a locale has

ICU has six sets of rules, and this project gives them the same names:

| Name | Class | What it is |
|---|---|---|
| `line` | `UnicodeLineContext` | UAX #14 |
| `line_normal` | `UnicodeNormalLineContext` | normal |
| `line_loose` | `UnicodeLooseLineContext` | loose |
| `line_cj` | `UnicodeChineseJapaneseStrictLineContext` | strict, for Chinese, Japanese and Korean |
| `line_normal_cj` | `UnicodeChineseJapaneseNormalLineContext` | normal, for the same |
| `line_loose_cj` | `UnicodeChineseJapaneseLooseLineContext` | loose, for the same |

| Locale asked for | Rules found in ICU | `#default` | `#strict` | `#normal` | `#loose` |
|---|---|---|---|---|---|
| `ja` | `ja` | `line_normal` | `line_cj` | `line_normal_cj` | `line_loose_cj` |
| `zh` | `zh` | `line_cj` | `line_cj` | `line_normal_cj` | `line_loose_cj` |
| `zh-Hans` | `zh` | `line_cj` | `line_cj` | `line_normal_cj` | `line_loose_cj` |
| `zh-Hant` | `zh_Hant` | `line_cj` | `line_cj` | `line_normal_cj` | `line_loose_cj` |
| `ko` | `ko` | `line_normal` | `line_cj` | `line_normal_cj` | `line_loose_cj` |
| `root` and all others | `root` | `line` | `line` | `line_normal` | `line_loose` |

Some of this is not what one expects:

- **The default is not the same in Chinese and in Japanese.** Without a style,
  Chinese is strict and Japanese is normal.
- **The default of Japanese is not the same as its style normal.** The default is
  `line_normal`, which does not know the quotation marks “ and ”. Ask for a style
  when you want the rules made for Japanese.
- **The style of one locale is not the style of another.** `#loose` in English or in
  `root` allows a break before っ and between two ellipses, but not before ！ or ％.

### Fallback

When ICU has no rules for the whole tag, the last part of the tag is dropped, and
so on, up to `root`. `foundLocale` says where the rules were found:

```smalltalk
(UnicodeLineRules locale: 'ja-JP') foundLocale. "'ja'"
(UnicodeLineRules locale: 'zh-Hans-CN') foundLocale. "'zh'"
(UnicodeLineRules locale: 'zh-Hant-TW') foundLocale. "'zh_Hant'"
(UnicodeLineRules locale: 'fr') foundLocale. "'root'"
(UnicodeLineRules locale: 'yue') foundLocale. "'root'"
(UnicodeLineRules locale: 'fr' style: #loose) name. "#line_loose"
```

- Cantonese, `yue`, has the rules of `root`, as in ICU. Ask for `zh-Hant` to have
  those of Chinese.
- ICU has a file for some locales that have no line rules, such as `fr`. Then ICU
  answers that name, and `foundLocale` answers `root`. The rules are the same.
- For `zh-TW`, ICU finds `zh_Hant` and this project finds `zh`. The rules are the
  same.
- The codes of three letters `jpn`, `zho` and `kor` are taken for `ja`, `zh` and
  `ko`, as in ICU.
- A tag can hold a style: `ja-u-lb-strict`. The argument `style:` wins over it.
  `UnicodeLineRules locale:` reads it. A style in a tag that does not exist is
  ignored, as in ICU.
- A tag that is not well formed, and an argument that is not one of the four styles,
  signal an error.

[`data/icu4j-79.1/line-locales.txt`](../data/icu4j-79.1/line-locales.txt) has the
answers of ICU4J for 30 tags. In each line are the tag, the locale that ICU found,
and the names of the rules for the styles default, strict, normal and loose. The
tests compare them with `UnicodeLineRules`.

## What the styles change

This table has the smallest example of each difference. The sign ¦ is a place where
a line can end. The columns `line` and `line_normal` are also the defaults of `root`
and of Japanese. The last column has the rule of UAX #14 that a style applies in
another way.

| `line` | `line_loose` | `line_normal` | `line_cj` | `line_normal_cj` | `line_loose_cj` | Why |
|---|---|---|---|---|---|---|
| `やっ` | `や¦っ` | `や¦っ` | `やっ` | `や¦っ` | `や¦っ` | Small Kana, class CJ: NS in strict, ID in the others |
| `コー` | `コ¦ー` | `コ¦ー` | `コー` | `コ¦ー` | `コ¦ー` | The prolonged sound mark is also CJ |
| `っ¦％` | `っ％` | `っ％` | `っ¦％` | `っ％` | `っ¦％` | LB23a keeps a character of the class ID with a sign of a unit |
| `」 っ` | `」 ¦っ` | `」 ¦っ` | `」 っ` | `」 ¦っ` | `」 ¦っ` | LB16, for the class NS only |
| `人々` | `人¦々` | `人々` | `人々` | `人々` | `人¦々` | Iteration marks: 々 〻 ゝ ゞ ヽ ヾ |
| `3〜` | `3〜` | `3〜` | `3〜` | `3¦〜` | `3¦〜` | 〜 and ゠ |
| `中・` | `中・` | `中・` | `中・` | `中・` | `中¦・` | Centered punctuation: ・ ： ； ･ ‼ ⁇ ⁈ ⁉ |
| `中：` | `中：` | `中：` | `中：` | `中：` | `中¦：` | The same |
| `中！` | `中！` | `中！` | `中！` | `中！` | `中¦！` | LB13, for ！ and ？ |
| `……` | `…¦…` | `……` | `……` | `……` | `…¦…` | LB22, between two characters of the class IN |
| `中‐` | `中‐` | `中‐` | `中‐` | `中‐` | `中¦‐` | LB21, between the class ID and a hyphen of the class HH, such as U+2010 |
| `中‐¦a` | `中‐¦a` | `中‐¦a` | `中‐¦a` | `中‐¦a` | `中¦‐a` | LB20a: a hyphen that begins a line stays with the letter after it |
| `中–` | `中–` | `中–` | `中–` | `中–` | `中¦–` | LB21, for the en dash, U+2013 |
| `中％` | `中％` | `中％` | `中％` | `中％` | `中¦％` | LB23a, for ％ ‰ ° ′ ″ ‵ ℃ ℉ ﹪ ￠ |
| `5％` | `5％` | `5％` | `5％` | `5％` | `5¦％` | LB25, for the same |
| `￥5` | `￥5` | `￥5` | `￥5` | `￥5` | `￥¦5` | LB25, for ￥ € ¤ ± № ﹩ ＄ ￡ ￦ |
| `￥(5` | `￥(5` | `￥(5` | `￥(5` | `￥(5` | `￥¦(5` | The same, with a bracket |
| `a￥` | `a￥` | `a￥` | `a￥` | `a￥` | `a¦￥` | LB24, for the same |
| `中“` | `中“` | `中“` | `中¦“` | `中¦“` | `中¦“` | “ is an opening bracket, class OP and not QU |
| `”中` | `”中` | `”中` | `”¦中` | `”¦中` | `”¦中` | ” is a closing bracket, class CL and not QU |
| `”5` | `”5` | `”5` | `”¦5` | `”¦5` | `”¦5` | The same |
| ` ¦”a` | ` ¦”a` | ` ¦”a` | ` ”¦a` | ` ”¦a` | ` ”¦a` | LB13: no line begins with a closing bracket, also after a space |
| `っ゙っ` | `っ゙¦っ` | `っ゙¦っ` | `っ゙っ` | `っ゙¦っ` | `っ゙¦っ` | LB9: a mark stays with the character before it, and takes its class |
| `中󠄀！` | `中󠄀！` | `中󠄀！` | `中󠄀！` | `中󠄀！` | `中󠄀¦！` | The same, with a variation selector |
| `😀っ` | `😀¦っ` | `😀¦っ` | `😀っ` | `😀¦っ` | `😀¦っ` | An emoji is as an ideograph |

A test makes this table again and looks for each line of it in this page.

What does not change, in any style:

- A line never begins with a full stop or a comma, 。 or 、, or with a closing
  bracket such as 」, and never ends with an opening one such as 「.
- The two halves of a long dash, ——, stay together.
- A number stays with an ASCII sign: `$100%` has no break.
- WORD JOINER and NO-BREAK SPACE forbid a break, also before a small Kana.
- The East Asian Width decides between a wide and a narrow bracket: a line can break
  between a letter and 「, but not between a letter and `(` or “.

A looser style does not only add breaks. In strict, a line can break between っ and
％. In normal it cannot, because っ is then as an ideograph.

### Chinese and Japanese in one paragraph

A paragraph has one locale. The rules look at the characters only, and do not know
that one part of the text is Chinese and another one Japanese. So the locale of the
paragraph decides for both:

```smalltalk
| text parts |
text := '说“OK”やっぱり'.
parts := [ :locale :style | (UnicodeLines on: text locale: locale style: style) asArray ].
parts value: 'zh' value: #default. "#('说' '“OK”' 'やっ' 'ぱ' 'り')"
parts value: 'ja' value: #default. "#('说“OK”や' 'っ' 'ぱ' 'り')"
(parts value: 'zh' value: #normal) = (parts value: 'ja' value: #normal). "true"
```

With an explicit style, Chinese, Japanese and Korean have the same rules, so only
the default depends on the choice between them.

## Wrapping a paragraph

This is one paragraph at several widths. The block says that a wide character is as
wide as two others:

```smalltalk
| wrap |
wrap := [ :style :width |
	((UnicodeLines on: '彼は「やっぱり、コーヒー……」と言った。値段は100％！' locale: 'ja' style: style)
		wrapTo: width
		measuredBy: [ :part | part inject: 0 into: [ :sum :each | sum + (each codePoint < 16r1100 ifTrue: [ 1 ] ifFalse: [ 2 ]) ] ]) asArray ].
wrap value: #strict value: 24. "#('彼は「やっぱり、コー' 'ヒー……」と言った。値段' 'は100％！')"
wrap value: #loose value: 24. "#('彼は「やっぱり、コーヒ' 'ー……」と言った。値段は' '100％！')"
wrap value: #strict value: 8. "#('彼は' '「やっぱ' 'り、コー' 'ヒー……' '」と言っ' 'た。値段' 'は' '100％！')"
wrap value: #loose value: 8. "#('彼は「や' 'っぱり、' 'コーヒ' 'ー……」' 'と言っ' 'た。値段' 'は100％' '！')"
```

The fifth line of the strict text begins with 」. No line should. But ヒー……」 is a unit
that must stay on one line, and it is 10 wide. It had to be cut.

There are three different things here:

- An **opportunity** is a place where the rules let a line end. `allowedBreaks` answers
  them. They do not depend on the width.
- The **wrap** chooses some of the opportunities. It goes from the first line to the
  last, and puts as much as it can on each line. It takes each mandatory break. It does
  not come back to a line to make the paragraph more even.
- An **emergency split** is a cut where the rules allow none. The wrap makes one only
  when a unit is wider than a whole line. It cuts the unit after the last grapheme
  that fits. When not even one grapheme fits, for example when the width is 0, a line
  has one grapheme, and the spaces and the line end after it. The rest of the unit
  shares its line with what follows.

An emergency split never cuts a grapheme, so an emoji and a letter with its marks
stay whole. It can put a character at the start of a line where the rules forbid it, as
above. When this must not happen, use a wider line or a looser style. To know
whether it happened, ask for the start of each line:

```smalltalk
| lines isSplit |
lines := UnicodeLines on: '…………。' locale: 'ja' style: #strict.
isSplit := (lines wrapIntervalsTo: 2 measuredBy: [ :part | part size ]) collect: [ :each | (lines isBreak: each last + 1) not ].
isSplit. "#(true true false)"
```

## A recipe for a user interface

This project draws nothing and does not know the fonts. An editor or a report does
this:

1. Keep the locale and the style with the paragraph or with the document. Do not take
   them from the computer: the same document would then have other lines on another
   one.
2. Make one `UnicodeLineRules` for each pair of a locale and a style, and keep it.
3. Give the wrap a block that asks the font for the width of a string. The unit is
   that of the width: for example pixels.
4. Keep the intervals. Draw the characters of each one, without the spaces at the
   end. The interval also says where the cursor can go.
5. When the text or the width changes, wrap the paragraph again. A mandatory break
   ends a paragraph, so the other paragraphs do not change. When the text changes,
   make a new `UnicodeLines`.

```smalltalk
| rules paragraphs font wrap |
rules := UnicodeLineRules locale: 'ja' style: #strict.
paragraphs := { 'やっぱり、コーヒー。' . 'はい。' }.
font := [ :part | part size * 16 ].
wrap := [ :each | (UnicodeLines on: each rules: rules) wrapIntervalsTo: 100 measuredBy: font ].
(paragraphs collect: wrap) second. "{(1 to: 3)}"
(paragraphs collect: wrap) first. "{(1 to: 5). (6 to: 10)}"
```

In [Bloc](https://github.com/pharo-graphics/Bloc) or in Morphic, the block `font` is
the message of the font that measures a string. The block must answer at least as much
for a longer part as for a shorter one that begins at the same place. Kerning can break
this by a very small amount, and then a line can be a little shorter than it could be.

## What it costs

- Each set of rules has a table of its own. It is made when a text first needs it, and
  stays in the image. [Speed and size](performance.md#line-rules) has its size, and the
  time of each set.
- The work of a wrap grows with the length of the paragraph, also when a unit is very
  long, and also when the width is 0. A test counts the characters that are read, and
  those that are given to the block, up to 100,000 characters.

## What is left out

- ICU also has rules for lines that end between phrases: `lw=phrase` in ICU, and
  `word-break: auto-phrase` in CSS. They need a model of the language.
- There is no justification, no hanging punctuation, and no hyphenation.
- The values `anywhere` and `auto` of `line-break` in CSS have no style here.

## Where the rules come from

They are the files of ICU 79.1, at the commit
[`ddc6b66`](https://github.com/unicode-org/icu/tree/ddc6b66926bfac6036144ca9902992a0d6d50af9/icu4c/source/data/brkitr).
`data/icu-79.1/rules/` has the six files of rules, and `data/icu-79.1/locales/` has the
five files that say which locale uses which. They are unchanged, with their SHA-256 in
`SHA256SUMS`. `scripts/fetch-dictionaries.sh` downloads them again.

They are under the Unicode License V3, with the notices in
[`data/icu-79.1/LICENSE.txt`](../data/icu-79.1/LICENSE.txt). The methods made from them
say so too.

`UnicodeLineRulesGenerator` reads these files and `LineBreak.txt` of the Unicode
Character Database. It writes which characters have another class in each set of rules,
and which locale has which set. In an image that has the group `Generator`:

```smalltalk
(UnicodeLineRulesGenerator on: 'data/icu-79.1' asFileReference unicode: 'data/18.0.0' asFileReference) generate
```

The files for strict and normal change classes of characters only. The two files for
loose also change some rules. These are written by hand, in the subclasses of
`UnicodeTailoredLineContext`. A test compares the rules of the files with a list of the
changes that we know. When a new version of ICU changes a rule, this test fails.

## The comparison with ICU4J

The answers were compared with those of ICU4J 79.1, for every index: is there a break,
and is it mandatory? There is no difference. ICU4J first proves that its jar has the
rules of the files in `data/icu-79.1/rules/`. Java counts in UTF-16 units, so the program
changes its indices to those of Pharo.

"Four styles" means default, strict, normal and loose. "Five locales" means `ja`, `zh`,
`zh_Hans`, `zh_Hant` and `root`.

| Texts | Rules | Texts and rules compared | Breaks | Differences |
|---|---|--:|--:|--:|
| Every pair of the kinds of characters: alone, with a space, a mark or a joiner between them, in a sentence, and in a run of 600 ideographs | four styles of five locales | 580920 | 29842780 | 0 |
| Three characters of the kinds that a style changes, or that its rules name | the six sets | 705894 | 1111796 | 0 |
| 20000 mixed texts, always the same | four styles of five locales | 400000 | 3880730 | 0 |
| 2000 mixed texts with Thai, Lao, Khmer and Burmese, with the dictionaries | four styles of five locales | 40000 | 382529 | 0 |
| Wikipedia in Chinese | four styles of five locales | 150420 | 13221074 | 0 |
| Wikipedia in Japanese | four styles of five locales | 247160 | 17276322 | 0 |

Two characters are of the same kind when the six sets give them the same classes. So
each pair of kinds has the answer of all the pairs of their characters.

**Wrapping.** 2000 paragraphs were wrapped at the widths 0, 1, 2, 5, 12, 25, 60 and 1000.
A program in Java does the same in a simple way: it takes the breaks and the graphemes of
ICU, and tries each place in turn. It shares no code with this project. The 16000 answers
have the same lines.

**The test file of ICU.** `rbbitst.txt` has 18 cases for lines in Japanese with a style,
3 in English with one, and 15 in Japanese or Korean without one. All of them pass. The 39
cases with `lw=phrase` are left out.

**Planted errors.** Three tests check that the comparison can fail: a wrong class for っ, a
mandatory break that is missing, and an index that counts an emoji twice.

### To repeat it

You need what [the page about dictionaries](dictionaries.md#to-repeat-it) says: Java 17 or
later, and an image with the group `Tests`, which is not changed.

```sh
scripts/compare/icu4j/lines-with-pharo.sh path/to/pharo path/to/Pharo.image
scripts/compare/corpora/with-pharo.sh path/to/pharo path/to/Pharo.image
```

The second script downloads the texts of Wikipedia. In CI, the job for Pharo 14 runs the
first one. The tests compare a part of the answers of ICU4J without Java, on every version of
Pharo. These answers are in `data/icu4j-79.1/`: `line-rules.txt` for the breaks, and
`line-wraps.txt` for the lines.
