Extension { #name : 'String' }

{ #category : '*UnicodeSegmentation-Extensions' }
String >> unicodeGraphemes [
	"Answer my grapheme clusters: what a reader sees as my characters."

	^ UnicodeGraphemes on: self
]
