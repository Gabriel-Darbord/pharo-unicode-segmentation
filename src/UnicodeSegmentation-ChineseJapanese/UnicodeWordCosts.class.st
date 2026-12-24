"
I am a list of words where each word has a cost, in a compact table. A low cost is for a word that is met often.

```smalltalk
| words |
words := UnicodeChineseJapaneseDictionary default words.
words size. ""315964""
words costOf: '京都'. ""68""
words costOf: '京都京'. ""nil""
```

I am a tree. A path from the root spells the start of a word, and each entry on it is one more character. An entry is a number from 1 on, and 0 is the root. The entries are in the order of their depth, so those that follow one entry are side by side, in ascending order of their characters:

- `characters` has the character of each entry;
- `links` has 32 bits for each entry. The low 8 bits are the cost of the word that ends there, or 0 when none does. The others are the first of the entries that follow. The last of them is the one before the first of the next entry;
- `roots` has the entry of each character that a word can start with, or 0. This step is the most frequent one, so it needs no search.

`size` is the number of words, and `longest` the number of characters of the longest one. All my characters are below U+10000.

`UnicodeWordCostsBuilder` writes the bytes that I read. I signal an error when some are missing.
"
Class {
	#name : 'UnicodeWordCosts',
	#superclass : 'Object',
	#instVars : [
		'characters',
		'links',
		'roots',
		'size',
		'longest'
	],
	#category : 'UnicodeSegmentation-ChineseJapanese',
	#package : 'UnicodeSegmentation-ChineseJapanese'
}

{ #category : 'instance creation' }
UnicodeWordCosts class >> readFrom: aByteArray [
	"UnicodeWordCostsBuilder>>bytes writes the bytes."

	^ self new setBytes: aByteArray
]

{ #category : 'searching' }
UnicodeWordCosts >> costAt: anEntry [
	"Answer the cost of the word that ends with this entry, or 0 when none does."

	^ (links at: anEntry) bitAnd: 255
]

{ #category : 'searching' }
UnicodeWordCosts >> costOf: aString [
	"Answer the cost of a word, or nil when I do not have it."

	| entry cost |
	entry := 0.
	aString do: [ :character |
			entry := self entryFor: character asInteger after: entry.
			entry = 0 ifTrue: [ ^ nil ] ].
	entry = 0 ifTrue: [ ^ nil ].
	cost := self costAt: entry.
	^ cost = 0 ifFalse: [ cost ]
]

{ #category : 'searching' }
UnicodeWordCosts >> entryFor: codePoint after: anEntry [
	"Answer the entry of this character among those that follow anEntry, or 0 when no word goes on with it."

	| low high middle found |
	anEntry = 0 ifTrue: [
			^ codePoint > 16rFFFF
				  ifTrue: [ 0 ]
				  ifFalse: [ roots at: codePoint + 1 ] ].
	low := (links at: anEntry) bitShift: -8.
	high := ((links at: anEntry + 1) bitShift: -8) - 1.
	[ low <= high ] whileTrue: [
			middle := low + high // 2.
			found := characters at: middle.
			found = codePoint ifTrue: [ ^ middle ].
			found < codePoint
				ifTrue: [ low := middle + 1 ]
				ifFalse: [ high := middle - 1 ] ].
	^ 0
]

{ #category : 'enumerating' }
UnicodeWordCosts >> keysAndValuesDo: aBlock [
	"Evaluate aBlock with each word and its cost."

	roots do: [ :entry | entry = 0 ifFalse: [ self wordsFrom: entry after: '' do: aBlock ] ]
]

{ #category : 'accessing' }
UnicodeWordCosts >> longest [
	"Answer the number of characters of my longest word."

	^ longest
]

{ #category : 'printing' }
UnicodeWordCosts >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		print: size;
		nextPutAll: ' words)'
]

{ #category : 'private' }
UnicodeWordCosts >> readIntegerFrom: aStream [

	| value shift byte |
	value := 0.
	shift := 0.
	[
		byte := aStream next ifNil: [ ^ self signalDamaged ].
		value := value + ((byte bitAnd: 127) bitShift: shift).
		shift := shift + 7.
		byte > 127 ] whileTrue.
	^ value
]

{ #category : 'initialization' }
UnicodeWordCosts >> setBytes: aByteArray [
	"The bytes are three numbers of four bytes: how many entries, how many words, and the size of the longest word. Then come the low byte of the character of each entry, the high bytes, and the costs. At the end there is the number of entries that follow the root, and then each entry. Bytes that look alike are together, so that gzip finds them."

	| count |
	aByteArray size < 12 ifTrue: [ ^ self signalDamaged ].
	count := aByteArray unsignedLongAt: 1 bigEndian: false.
	size := aByteArray unsignedLongAt: 5 bigEndian: false.
	longest := aByteArray unsignedLongAt: 9 bigEndian: false.
	aByteArray size < (count * 4 + 13) ifTrue: [ ^ self signalDamaged ].
	characters := DoubleByteArray new: count.
	1 to: count do: [ :entry |
	characters at: entry put: (aByteArray at: 12 + entry) + ((aByteArray at: 12 + count + entry) bitShift: 8) ].
	self setLinks: aByteArray costsAfter: 12 + (2 * count).
	roots := DoubleByteArray new: 16r10000.
	1 to: (links first bitShift: -8) - 1 do: [ :entry | roots at: (characters at: entry) + 1 put: entry ]
]

{ #category : 'initialization' }
UnicodeWordCosts >> setLinks: aByteArray costsAfter: anIndex [
	"A number of entries has seven bits in each byte, the lowest first. The high bit says that more follow. The entries that follow the root are the first ones, and each entry follows exactly one."

	| count stream next |
	count := characters size.
	stream := ReadStream on: aByteArray from: anIndex + count + 1 to: aByteArray size.
	next := 1 + (self readIntegerFrom: stream).
	links := WordArray new: count + 1.
	1 to: count do: [ :entry |
			links at: entry put: (next bitShift: 8) + (aByteArray at: anIndex + entry).
			next := next + (self readIntegerFrom: stream) ].
	links at: count + 1 put: (next bitShift: 8).
	(stream atEnd and: [ next = (count + 1) ]) ifFalse: [ self signalDamaged ]
]

{ #category : 'private' }
UnicodeWordCosts >> signalDamaged [

	^ self error: 'The table of words is not complete'
]

{ #category : 'accessing' }
UnicodeWordCosts >> size [
	"Answer the number of my words."

	^ size
]

{ #category : 'accessing' }
UnicodeWordCosts >> sizeOfTables [
	"Answer how many bytes I take in the image."

	^ characters sizeInMemory + links sizeInMemory + roots sizeInMemory
]

{ #category : 'private' }
UnicodeWordCosts >> wordsFrom: anEntry after: aString do: aBlock [

	| word cost |
	word := aString copyWith: (characters at: anEntry) asCharacter.
	cost := self costAt: anEntry.
	cost = 0 ifFalse: [ aBlock value: word value: cost ].
	((links at: anEntry) bitShift: -8) to: ((links at: anEntry + 1) bitShift: -8) - 1 do: [ :entry |
	self wordsFrom: entry after: word do: aBlock ]
]
