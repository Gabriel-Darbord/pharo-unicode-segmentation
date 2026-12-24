"
I write the table of a `UnicodeWordList` from words.

```smalltalk
| bytes list |
bytes := (UnicodeWordListBuilder firstCodePoint: 16r0E00 words: #( 'ตา' 'ตาก' 'มา' )) bytes.
list := UnicodeWordList firstCodePoint: 16r0E00 bytes: bytes.
list size. ""3""
list sizesIn: 'ตากลม' from: 1 to: 5. ""#(2 3)""
```

`words` has each word as an array of the numbers of its characters, as `UnicodeWordList` gives them, in ascending order. The words that begin with the same characters are side by side, so a node is a part of `words`. I write a node after those it leads to. When I find a node that has the same entries as one before it, I use that one: `nodes` gives the index of its first entry.
"
Class {
	#name : 'UnicodeWordListBuilder',
	#superclass : 'Object',
	#instVars : [
		'words',
		'entries',
		'nodes'
	],
	#category : 'UnicodeSegmentation-DictionaryGenerator',
	#package : 'UnicodeSegmentation-DictionaryGenerator'
}

{ #category : 'instance creation' }
UnicodeWordListBuilder class >> firstCodePoint: anInteger words: strings [
	"A word can have the 128 characters from this code point on, and the two joiners."

	^ self new setFirstCodePoint: anInteger words: strings
]

{ #category : 'accessing' }
UnicodeWordListBuilder >> bytes [
	"Answer the table as UnicodeWordList reads it. It depends only on the words."

	| root |
	entries := OrderedCollection new.
	nodes := Dictionary new.
	root := words ifEmpty: [ 0 ] ifNotEmpty: [ self nodeFrom: 1 to: words size after: 0 ].
	^ ByteArray streamContents: [ :stream |
			  {
				  entries size.
				  root.
				  words size.
				  (words inject: 0 into: [ :longest :each | longest max: each size ]) } do: [ :number |
				  1 to: 4 do: [ :byte | stream nextPut: (number byteAt: byte) ] ].
			  1 to: 4 do: [ :byte | entries do: [ :entry | stream nextPut: (entry byteAt: byte) ] ] ]
]

{ #category : 'private' }
UnicodeWordListBuilder >> codesOf: aString firstCodePoint: anInteger [

	^ aString asArray collect: [ :character |
			  | code |
			  code := UnicodeWordList codeOf: character firstCodePoint: anInteger.
			  code > 255 ifTrue: [ self error: 'No place in the table for ' , character printString ].
			  code ]
]

{ #category : 'private' }
UnicodeWordListBuilder >> entryFor: code from: first to: last after: depth [

	| isWord next |
	isWord := (words at: first) size = depth.
	next := isWord
		        ifTrue: [ first + 1 ]
		        ifFalse: [ first ].
	^ code + (isWord
		   ifTrue: [ 16r200 ]
		   ifFalse: [ 0 ]) + (next > last
		   ifTrue: [ 0 ]
		   ifFalse: [ (self nodeFrom: next to: last after: depth) bitShift: 10 ])
]

{ #category : 'private' }
UnicodeWordListBuilder >> is: codes before: otherCodes [
	"A word comes before those that begin with it."

	1 to: (codes size min: otherCodes size) do: [ :index |
	(codes at: index) = (otherCodes at: index) ifFalse: [ ^ (codes at: index) < (otherCodes at: index) ] ].
	^ codes size <= otherCodes size
]

{ #category : 'private' }
UnicodeWordListBuilder >> nodeFrom: first to: last after: depth [
	"The words from first to last begin with the same characters, depth of them, and go on. Write the node for the next character, and answer the index of its first entry."

	| node index |
	node := OrderedCollection new.
	index := first.
	[ index <= last ] whileTrue: [
			| code end |
			code := (words at: index) at: depth + 1.
			end := index.
			[ end < last and: [ ((words at: end + 1) at: depth + 1) = code ] ] whileTrue: [ end := end + 1 ].
			node addLast: (self
					 entryFor: code
					 from: index
					 to: end
					 after: depth + 1).
			index := end + 1 ].
	node addLast: node removeLast + 16r100.
	^ nodes at: node asArray ifAbsentPut: [
			  entries addAllLast: node.
			  entries size - node size + 1 ]
]

{ #category : 'initialization' }
UnicodeWordListBuilder >> setFirstCodePoint: anInteger words: strings [

	words := strings asSet asArray collect: [ :each | self codesOf: each firstCodePoint: anInteger ].
	words sort: [ :one :other | self is: one before: other ]
]
