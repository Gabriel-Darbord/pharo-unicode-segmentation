Extension { #name : 'String' }

{ #category : '*UnicodeSegmentation-Extensions' }
String >> unicodeGraphemes [
	"Answer my grapheme clusters: what a reader sees as my characters."

	^ UnicodeGraphemes on: self
]

{ #category : '*UnicodeSegmentation-Extensions' }
String >> unicodeLines [
	"Answer my parts between the places where a line can end."

	^ UnicodeLines on: self
]

{ #category : '*UnicodeSegmentation-Extensions' }
String >> unicodeLinesForLocale: aLanguageTag style: aSymbol [
	"Answer my parts between the places where a line can end in this locale, such as ja or zh-Hant. The style is #strict, #normal, #loose or #default."

	^ UnicodeLines on: self locale: aLanguageTag style: aSymbol
]

{ #category : '*UnicodeSegmentation-Extensions' }
String >> unicodeSentences [
	"Answer my sentences."

	^ UnicodeSentences on: self
]

{ #category : '*UnicodeSegmentation-Extensions' }
String >> unicodeWords [
	"Answer my words and what stands between them."

	^ UnicodeWords on: self
]
