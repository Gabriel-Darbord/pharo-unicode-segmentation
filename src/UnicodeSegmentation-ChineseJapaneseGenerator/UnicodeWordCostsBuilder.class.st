"
I write the table of a `UnicodeWordCosts` from words and their costs.

```smalltalk
| bytes list |
bytes := (UnicodeWordCostsBuilder words: { '東' -> 68. '東京' -> 61. '京都' -> 68 } asDictionary) bytes.
list := UnicodeWordCosts readFrom: bytes.
list size. ""3""
list costOf: '東京'. ""61""
list costOf: '京'. ""nil""
```

`words` has the words in ascending order of their characters, and `costs` the cost of each. The words that begin with the same characters are side by side, so an entry of the table is a part of `words`. I write the entries of one character first, then those of two, and so on.
"
Class {
	#name : 'UnicodeWordCostsBuilder',
	#superclass : 'Object',
	#instVars : [
		'words',
		'costs',
		'longest'
	],
	#category : 'UnicodeSegmentation-ChineseJapaneseGenerator',
	#package : 'UnicodeSegmentation-ChineseJapaneseGenerator'
}

{ #category : 'instance creation' }
UnicodeWordCostsBuilder class >> words: aDictionary [
	"The keys are the words, and the values are their costs, from 1 to 255."

	^ self new setWords: aDictionary
]

{ #category : 'accessing' }
UnicodeWordCostsBuilder >> bytes [
	"Answer the table as UnicodeWordCosts reads it. It depends only on the words and their costs."

	| entries counts |
	entries := OrderedCollection new.
	counts := OrderedCollection new.
	self partsDo: [ :part :following |
			part last > 0 ifTrue: [ entries addLast: part ].
			counts addLast: following size ].
	^ ByteArray streamContents: [ :stream |
			  self
				  writeNumbers: {
						  entries size.
						  words size.
						  longest }
				  on: stream.
			  self writeCharactersOf: entries on: stream.
			  entries do: [ :part | stream nextPut: (self costOf: part) ].
			  counts do: [ :each | self writeInteger: each on: stream ] ]
]

{ #category : 'private' }
UnicodeWordCostsBuilder >> costOf: aPart [
	"Answer 0 when no word ends there."

	^ (words at: aPart first) size = aPart last
		  ifTrue: [ costs at: aPart first ]
		  ifFalse: [ 0 ]
]

{ #category : 'private' }
UnicodeWordCostsBuilder >> is: aString before: otherString [
	"A word comes before those that begin with it."

	1 to: (aString size min: otherString size) do: [ :index |
		(aString at: index) = (otherString at: index) ifFalse: [ ^ (aString at: index) asInteger < (otherString at: index) asInteger ] ].
	^ aString size <= otherString size
]

{ #category : 'private' }
UnicodeWordCostsBuilder >> partsDo: aBlock [
	"Evaluate aBlock with each part of the words and those that follow it, in the order of their depth. A part is an array: its first and last index, and how many characters its words share. The first part is all the words."

	| parts |
	parts := OrderedCollection with: {
			         1.
			         words size.
			         0 }.
	[ parts isEmpty ] whileFalse: [
			| part following |
			part := parts removeFirst.
			following := self partsIn: part.
			aBlock value: part value: following.
			parts addAllLast: following ]
]

{ #category : 'private' }
UnicodeWordCostsBuilder >> partsIn: aPart [
	"Answer a part for each character that can come next in the words of aPart. Only its first word can be at its end already."

	| index last depth |
	index := aPart first.
	last := aPart second.
	depth := aPart last + 1.
	(index <= last and: [ (words at: index) size < depth ]) ifTrue: [ index := index + 1 ].
	^ Array streamContents: [ :stream |
			  [ index <= last ] whileTrue: [
					  | character end |
					  character := (words at: index) at: depth.
					  end := index.
					  [ end < last and: [ ((words at: end + 1) at: depth) = character ] ] whileTrue: [ end := end + 1 ].
					  stream nextPut: {
							  index.
							  end.
							  depth }.
					  index := end + 1 ] ]
]

{ #category : 'initialization' }
UnicodeWordCostsBuilder >> setWords: aDictionary [

	words := aDictionary keys asArray sort: [ :one :other | self is: one before: other ].
	costs := words collect: [ :each | aDictionary at: each ].
	(costs allSatisfy: [ :each | each between: 1 and: 255 ]) ifFalse: [ self error: 'A cost must be from 1 to 255' ].
	longest := words inject: 0 into: [ :size :each | size max: each size ].
	words do: [ :word |
			word do: [ :character |
				character asInteger > 16rFFFF ifTrue: [ self error: 'No place in the table for ' , character printString ] ] ]
]

{ #category : 'private' }
UnicodeWordCostsBuilder >> writeCharactersOf: parts on: aStream [
	"The low bytes, and then the high bytes."

	| characters |
	characters := parts collect: [ :part | ((words at: part first) at: part last) asInteger ].
	characters do: [ :each | aStream nextPut: (each bitAnd: 255) ].
	characters do: [ :each | aStream nextPut: (each bitShift: -8) ]
]

{ #category : 'private' }
UnicodeWordCostsBuilder >> writeInteger: anInteger on: aStream [
	"Seven bits in each byte, the lowest first. The high bit says that more follow."

	| rest |
	rest := anInteger.
	[ rest > 127 ] whileTrue: [
			aStream nextPut: (rest bitAnd: 127) + 128.
			rest := rest bitShift: -7 ].
	aStream nextPut: rest
]

{ #category : 'private' }
UnicodeWordCostsBuilder >> writeNumbers: integers on: aStream [
	"Four bytes for each, the lowest first."

	integers do: [ :number | 1 to: 4 do: [ :byte | aStream nextPut: (number byteAt: byte) ] ]
]
