"
I am the grapheme clusters of a string: what a reader sees as one character, even when the string has several code points for it. My rules are those of UAX #29 for extended grapheme clusters, in `UnicodeGraphemeContext`.

```smalltalk
| cafe |
cafe := 'cafe' , (String with: 16r301 asCharacter).
cafe size. ""5""
(UnicodeGraphemes on: cafe) size. ""4""
(UnicodeGraphemes on: cafe) last size. ""2""
```

An editor moves its cursor and erases by one of my segments. A label that is too long is cut between two of them:

```smalltalk
((UnicodeGraphemes on: 'Hello world') truncateTo: 5 ellipsis: '...') . ""'He...'""
(UnicodeGraphemes on: 'Hello') truncateTo: 5. ""'Hello'""
```
"
Class {
	#name : 'UnicodeGraphemes',
	#superclass : 'UnicodeSegmentation',
	#category : 'UnicodeSegmentation-Segments',
	#package : 'UnicodeSegmentation',
	#tag : 'Segments'
}

{ #category : 'accessing' }
UnicodeGraphemes class >> contextClass [

	^ UnicodeGraphemeContext
]

{ #category : 'truncating' }
UnicodeGraphemes >> endOfFirst: aNumber [
	"Answer the index of the last character of the first graphemes, aNumber of them or all when there are fewer."

	| count |
	aNumber < 1 ifTrue: [ ^ 0 ].
	count := 0.
	self startsAndEndsDo: [ :start :end | (count := count + 1) = aNumber ifTrue: [ ^ end ] ].
	^ string size
]

{ #category : 'truncating' }
UnicodeGraphemes >> truncateTo: aNumber [
	"Answer my string when it has at most aNumber graphemes. Otherwise cut it, and end it with an ellipsis, U+2026, which is one of the aNumber."

	^ self truncateTo: aNumber ellipsis: (String with: 16r2026 asCharacter)
]

{ #category : 'truncating' }
UnicodeGraphemes >> truncateTo: aNumber ellipsis: aString [
	"Answer my string when it has at most aNumber graphemes. Otherwise cut it, and end it with aString. The answer has at most aNumber graphemes, those of aString included: when aString has more, it is cut too. This reads no further than it needs."

	| ellipsis |
	(self endOfFirst: aNumber) = string size ifTrue: [ ^ string ].
	ellipsis := self class on: aString.
	ellipsis size >= aNumber ifTrue: [ ^ aString copyFrom: 1 to: (ellipsis endOfFirst: aNumber) ].
	^ (string copyFrom: 1 to: (self endOfFirst: aNumber - ellipsis size)) , aString
]
