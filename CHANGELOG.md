# Changelog

## Unreleased

- Graphemes, words and sentences of a string, by the default rules of UAX #29
  at Unicode 18.0.0.
- Line breaks of a string, by the rules of UAX #14 at Unicode 18.0.0, with the
  mandatory breaks apart from the allowed ones.
- Boundaries from any index, in both directions.
- A string cut to a number of graphemes, with an ellipsis.
- A text wrapped to a width that a block measures.
- Words and line breaks of Thai, Lao and Khmer, with the dictionaries of ICU
  79.1. They are in optional groups: `Thai`, `Lao`, `Khmer`, and `Dictionaries`
  for the three. The default words and lines do not change.
- Words and line breaks of Burmese, and words of Chinese and Japanese, with the
  dictionaries of ICU 79.1. They are in the optional groups `Burmese` and
  `ChineseJapanese`. For Chinese and Japanese, each word has a cost, and the text
  is cut where the sum of the costs is the lowest, as ICU does.
- Line breaks of Chinese and Japanese in the styles strict, normal and loose, with the
  rules that ICU 79.1 has for a locale: `UnicodeLines on:locale:style:`. All the
  questions about lines, the wrap and the dictionaries follow them. Without a locale,
  the lines do not change.
- The normalization forms NFC, NFD, NFKC and NFKD at Unicode 18.0.0, with the quick
  check and the index in the original string of each character:
  `UnicodeNormalizationForm`. They are in the optional group `Normalization`, which
  needs nothing else. The dictionary of Chinese and Japanese uses it.
- A generator that makes the tables from the files of the Unicode Character
  Database.
