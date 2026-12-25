"
I cut a string at its word boundaries: the places where a double click stops a selection. My rules are the default ones of UAX #29, in `UnicodeWordContext`.

My segments are the words and also all that stands between them, as every character is in a segment:

```smalltalk
(UnicodeWords on: 'It costs $3.50, no?') asArray. ""#('It' ' ' 'costs' ' ' '$' '3.50' ',' ' ' 'no' '?')""
```

A segment is a word when it holds a letter or a number, of any script. These messages keep only the words:

```smalltalk
| words |
words := UnicodeWords on: 'It costs $3.50, no?'.
words words. ""#('It' 'costs' '3.50' 'no')""
words isWordAt: 4. ""true""
words isWordAt: 3. ""false""
```

I have no dictionary. In a script that does not put spaces between words, such as Chinese or Thai, my segments are often shorter than the words, or longer. For Thai, Lao, Khmer, Burmese, Chinese and Japanese, `UnicodeDictionaryWords` finds the words. It is in the optional package `UnicodeSegmentation-Dictionaries`.
"
Class {
	#name : 'UnicodeWords',
	#superclass : 'UnicodeSegmentation',
	#category : 'UnicodeSegmentation-Segments',
	#package : 'UnicodeSegmentation',
	#tag : 'Segments'
}

{ #category : 'accessing' }
UnicodeWords class >> contextClass [

	^ UnicodeWordContext
]

{ #category : 'private' }
UnicodeWords >> hasWordFrom: start to: end [

	start to: end do: [ :index | ((self classAt: index) has: #WordLike) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'words' }
UnicodeWords >> isWordAt: anIndex [
	"Tell whether the segment that holds the character at anIndex is a word."

	| interval |
	interval := self intervalAt: anIndex.
	^ self hasWordFrom: interval first to: interval last
]

{ #category : 'words' }
UnicodeWords >> words [
	"Answer the segments that are words, in an array."

	^ Array streamContents: [ :stream | self wordsDo: [ :each | stream nextPut: each ] ]
]

{ #category : 'words' }
UnicodeWords >> wordsDo: aBlock [
	"Evaluate aBlock with each segment that is a word."

	self startsAndEndsDo: [ :start :end |
		(self hasWordFrom: start to: end) ifTrue: [ aBlock value: (string copyFrom: start to: end) ] ]
]
