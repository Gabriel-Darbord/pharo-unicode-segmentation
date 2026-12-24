"
I am a list of words of one script, in a compact table. I find which of my words start at an index of a string.

```smalltalk
| words |
words := UnicodeThaiDictionary default words.
words size. ""26383""
words includes: 'ไทย'. ""true""
words sizesIn: 'ตากลม' from: 1 to: 5. ""#(2 3 5)""
```

`entries` is a graph. A node is a group of entries that follow each other, one for each character that can come next, in ascending order. A path from the node at `root` spells a word. Two words with the same end share the entries of that end. An entry has 32 bits:

- 0 to 7: the character, as `codeOf:` answers it;
- 8: 1 for the last entry of a node;
- 9: 1 when a word ends with this character;
- 10 to 31: the index of the first entry of the next node, or 0 when no word goes on.

`firstCodePoint` is the start of the block of 128 code points of the script. `size` is the number of words, and `longest` the number of characters of the longest one.

`UnicodeWordListBuilder` writes the bytes that I read. I signal an error when some are missing.
"
Class {
	#name : 'UnicodeWordList',
	#superclass : 'Object',
	#instVars : [
		'firstCodePoint',
		'entries',
		'root',
		'size',
		'longest'
	],
	#category : 'UnicodeSegmentation-Dictionaries-Words',
	#package : 'UnicodeSegmentation-Dictionaries',
	#tag : 'Words'
}

{ #category : 'accessing' }
UnicodeWordList class >> codeOf: aCharacter firstCodePoint: anInteger [
	"Answer the number of the character after the first one, up to 253, then 254 and 255 for the two joiners that some words have, or 256 for a character that no word has."

	| codePoint |
	codePoint := aCharacter asInteger.
	(codePoint between: anInteger and: anInteger + 253) ifTrue: [ ^ codePoint - anInteger ].
	codePoint = 16r200C ifTrue: [ ^ 254 ].
	codePoint = 16r200D ifTrue: [ ^ 255 ].
	^ 256
]

{ #category : 'instance creation' }
UnicodeWordList class >> firstCodePoint: anInteger bytes: aByteArray [
	"UnicodeWordListBuilder>>bytes writes the bytes."

	^ self new setFirstCodePoint: anInteger bytes: aByteArray
]

{ #category : 'private' }
UnicodeWordList >> characterOf: aCode [

	aCode = 254 ifTrue: [ ^ 16r200C asCharacter ].
	aCode = 255 ifTrue: [ ^ 16r200D asCharacter ].
	^ (firstCodePoint + aCode) asCharacter
]

{ #category : 'private' }
UnicodeWordList >> codeOf: aCharacter [

	^ self class codeOf: aCharacter firstCodePoint: firstCodePoint
]

{ #category : 'enumerating' }
UnicodeWordList >> do: aBlock [
	"Evaluate aBlock with each word."

	self wordsIn: root after: '' do: aBlock
]

{ #category : 'accessing' }
UnicodeWordList >> entries [

	^ entries
]

{ #category : 'private' }
UnicodeWordList >> entryFor: aCode in: aNode [
	"Answer the entry of the node for this character, or 0."

	| index entry |
	index := aNode.
	[
		| code |
		entry := entries at: index.
		code := entry bitAnd: 255.
		code = aCode ifTrue: [ ^ entry ].
		code > aCode or: [ (entry bitAnd: 16r100) ~= 0 ] ] whileFalse: [ index := index + 1 ].
	^ 0
]

{ #category : 'testing' }
UnicodeWordList >> includes: aString [

	^ aString isNotEmpty and: [ (self sizesIn: aString from: 1 to: aString size) includes: aString size ]
]

{ #category : 'searching' }
UnicodeWordList >> isStartOfWordIn: aString from: start to: end [
	"Tell whether one of my words begins with these characters."

	| node |
	node := root.
	start to: end do: [ :index |
			| entry |
			node = 0 ifTrue: [ ^ false ].
			entry := self entryFor: (self codeOf: (aString at: index)) in: node.
			entry = 0 ifTrue: [ ^ false ].
			node := entry bitShift: -10 ].
	^ true
]

{ #category : 'accessing' }
UnicodeWordList >> longest [
	"Answer the number of characters of my longest word."

	^ longest
]

{ #category : 'printing' }
UnicodeWordList >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		print: size;
		nextPutAll: ' words)'
]

{ #category : 'initialization' }
UnicodeWordList >> setFirstCodePoint: anInteger bytes: aByteArray [
	"The bytes are four numbers of four bytes, then the lowest byte of every entry, then the next byte of every entry, and so on. Bytes that look alike are together, so that gzip finds them."

	| count |
	firstCodePoint := anInteger.
	aByteArray size < 16 ifTrue: [ ^ self signalDamaged ].
	count := aByteArray unsignedLongAt: 1 bigEndian: false.
	root := aByteArray unsignedLongAt: 5 bigEndian: false.
	size := aByteArray unsignedLongAt: 9 bigEndian: false.
	longest := aByteArray unsignedLongAt: 13 bigEndian: false.
	aByteArray size = (count * 4 + 16) ifFalse: [ ^ self signalDamaged ].
	entries := WordArray new: count.
	1 to: count do: [ :index |
			| entry |
			entry := 0.
			3 to: 0 by: -1 do: [ :plane | entry := (entry bitShift: 8) + (aByteArray at: plane * count + index + 16) ].
			entries at: index put: entry ]
]

{ #category : 'initialization' }
UnicodeWordList >> signalDamaged [

	^ self error: 'The table of words is not complete'
]

{ #category : 'accessing' }
UnicodeWordList >> size [
	"Answer the number of my words."

	^ size
]

{ #category : 'accessing' }
UnicodeWordList >> sizeOfTables [
	"Answer how many bytes I take in the image."

	^ entries sizeInMemory
]

{ #category : 'searching' }
UnicodeWordList >> sizesIn: aString from: start to: end [
	"Answer the number of characters of each of my words that is in aString at start and goes no further than end, in ascending order."

	| sizes node index |
	sizes := #(  ).
	node := root.
	index := start.
	[ node > 0 and: [ index <= end ] ] whileTrue: [
			| entry |
			entry := self entryFor: (self codeOf: (aString at: index)) in: node.
			entry = 0 ifTrue: [ ^ sizes ].
			(entry bitAnd: 16r200) = 0 ifFalse: [ sizes := sizes copyWith: index - start + 1 ].
			node := entry bitShift: -10.
			index := index + 1 ].
	^ sizes
]

{ #category : 'private' }
UnicodeWordList >> wordsIn: aNode after: aString do: aBlock [

	| index entry |
	aNode = 0 ifTrue: [ ^ self ].
	index := aNode.
	[
		| word |
		entry := entries at: index.
		word := aString copyWith: (self characterOf: (entry bitAnd: 255)).
		(entry bitAnd: 16r200) = 0 ifFalse: [ aBlock value: word ].
		self wordsIn: (entry bitShift: -10) after: word do: aBlock.
		(entry bitAnd: 16r100) = 0 ] whileTrue: [ index := index + 1 ]
]
