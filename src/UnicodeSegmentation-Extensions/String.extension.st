Extension { #name : 'String' }

{ #category : '*UnicodeSegmentation-Extensions' }
String >> unicodeGraphemes [
	"Answer my grapheme clusters: what a reader sees as my characters."

	^ UnicodeGraphemes on: self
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
