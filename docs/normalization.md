# Normalization

Unicode can write the same text in more than one way. The letter é is one
character, or an e and an accent. The two strings look the same, and are not
equal:

```smalltalk
| composed decomposed |
composed := String with: 16rE9 asCharacter.
decomposed := String with: $e with: 16r301 asCharacter.
composed = decomposed. "false"
(UnicodeNormalizationForm nfc normalize: decomposed) = composed. "true"
(UnicodeNormalizationForm nfd normalize: composed) = decomposed. "true"
```

`UnicodeNormalizationForm` puts a string in one of the four forms of
[UAX #15](https://www.unicode.org/reports/tr15/). Two strings that mean the same
characters are equal when both are in the same form.

| Form | A letter and its accent | Ligatures, wide letters and other variants |
|---|---|---|
| `nfc` | one character, when there is one | stay |
| `nfd` | two characters | stay |
| `nfkc` | one character, when there is one | become the usual characters |
| `nfkd` | two characters | become the usual characters |

```smalltalk
UnicodeNormalizationForm nfc normalize: 'ﬁn'. "'ﬁn'"
UnicodeNormalizationForm nfkc normalize: 'ﬁn'. "'fin'"
UnicodeNormalizationForm nfkc normalize: 'ｶﾞ①'. "'ガ1'"
```

Take `nfc` to store or to compare texts. `nfkc` and `nfkd` lose something: ² becomes
2. Use them to search, and not to change what a user wrote.

## Load

The default group does not have this package. Load the group `Normalization`. It
needs no other package of this project:

```smalltalk
Metacello new
	baseline: 'UnicodeSegmentation';
	repository: 'github://Gabriel-Darbord/pharo-unicode-segmentation:main/src';
	load: 'Normalization'
```

It adds no method to `String`. The group `ChineseJapanese` loads it too, because
[its dictionary](dictionaries.md#chinese-and-japanese) looks up a text in the form
NFKC.

## A text that is normalized already

Most texts are. Then `normalize:` answers your string, and not a copy:

```smalltalk
| text |
text := 'déjà vu'.
(UnicodeNormalizationForm nfc normalize: text) == text. "true"
```

A string in ASCII is known at once. Another one is read first, without making
anything. This is the quick check of UAX #15. In most languages it is enough.

It is not enough when a character of the text can join the one before it. The text is
then normalized to know, and you still get your own string when nothing changes. This is
common in some languages: for example the vowel sign AA in Bengali and Tamil, the nukta
in Hindi, and a vowel sign in Burmese. [Speed and size](performance.md#normalization)
says what it costs.

You can ask for the quick check alone. It answers false when the text is surely not in
the form, and nil when only the normalization can tell:

```smalltalk
| nfc accentOnQ |
nfc := UnicodeNormalizationForm nfc.
accentOnQ := String with: $q with: 16r301 asCharacter.
nfc quickCheck: 'déjà vu'. "true"
nfc quickCheck: accentOnQ. "nil"
nfc isNormalized: accentOnQ. "true"
```

## Where each character comes from

`normalize:originsIn:` also gives the block, for each character of the answer, the
index in your string of the character that it comes from. A composed character comes
from the letter, and not from the accent.

```smalltalk
| origins |
UnicodeNormalizationForm nfkd normalize: 'aﬁb' originsIn: [ :indices | origins := indices asArray ].
origins. "#(1 2 2 3)"
```

A program that sorts or compares can so work on the normalized text, and answer
places in the original one.

## One character

`excludes:` tells whether a form never has a character. `UnicodeNormalizationTables`
answers the combining class, which gives the order of the marks after a letter:

```smalltalk
UnicodeNormalizationForm nfc excludes: 16r212B. "true"
UnicodeNormalizationTables default combiningClassOf: 16r301. "230"
UnicodeNormalizationTables default combiningClassOf: $e codePoint. "0"
```

U+212B is the sign of the ångström. In every form, it becomes the letter Å, or A and
a ring.

## Limits

- The version of Unicode is fixed. `UnicodeNormalizationData unicodeVersion` answers
  it. A program that must give the same bytes as another library, such as a tokenizer
  of a language model, needs the version of that library.
- Case does not change, and accents stay. To compare without case or accents, use a
  collation.
- A text of any length is normalized as a whole. There is no way to read it from a
  stream.
- UAX #15 also has a "Stream-Safe Text Format", with at most 30 marks one after the
  other. It is not here. It protects programs that are slow on many marks. Here the
  time grows with the length of the text, also when it has only marks.

## Why there is one package

Several Pharo projects had each their own normalization, with its own tables: for
collation, for message formatting, for the checks of confusable names, for the
addresses of web pages, and for the dictionary of Chinese and Japanese here. We
compared three ways, each in copies of these projects:

- **Keep the copies**, all at the same version of Unicode. This changes only a table.
  But most of the copies put marks in order one by one, in a time that grows with the
  square of their number, and some take time for a text that is normalized already.
- **Use [pharo-unicode](https://github.com/pharo-contributions/pharo-unicode).** It has
  the four forms. But it was slow on the texts of these projects, does not say where a
  character comes from, and takes much more memory. Some tests of the projects failed
  with it.
- **One package here.** The tests of all the projects passed with it, and none of the
  projects was slower. The code and the tables that go away are about as large as
  what comes.

So the package is here. It costs a project one more dependency, and some memory for
the tables of all four forms, also when the project uses only one of them.

## How it works

`UnicodeNormalizationTables` has one number for each code point, in pages. It says what
the quick check, the order of the marks and the decomposition need. The syllables of
Korean are not in the tables, because the Unicode Standard gives their arithmetic.

`UnicodeNormalizationBuffer` takes the characters of a decomposition with their
origins. It sorts the marks that follow each letter, and then composes.

The tables are made when a text first needs them. This frees them, and the next text
makes them again:

```smalltalk
UnicodeNormalizationForm reset
```

When Metacello loads the package, it does this too.

[Unicode data](unicode-data.md#normalization) says which files the tables come from,
[Tests](testing.md#normalization) how they are checked, and
[Speed and size](performance.md#normalization) what they cost.
