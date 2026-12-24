"
I answer questions about the boundaries near any index of a string that is cut with dictionaries.

A cut in a run of dictionary characters depends on the cuts before it in this run. So I do not start in the middle of a run: I go back to its start, once, and keep what I learn as my superclass does. A dictionary can know better: that of Chinese and Japanese finds places inside of a run where there is a cut whatever is around, and I start there.

```smalltalk
| window |
window := UnicodeDictionaryWindow on: 'ภาษาไทยง่าย ok' automaton: UnicodeDictionaryWordContext automaton dictionaries: UnicodeDictionarySet loaded.
window boundaryBefore: 7. ""5""
window boundaryAfter: 5. ""8""
```

`reader` is the scanner that I use each time I read backward.
"
Class {
	#name : 'UnicodeDictionaryWindow',
	#superclass : 'UnicodeBoundaryWindow',
	#instVars : [
		'dictionaries',
		'reader'
	],
	#category : 'UnicodeSegmentation-Dictionaries-Boundaries',
	#package : 'UnicodeSegmentation-Dictionaries',
	#tag : 'Boundaries'
}

{ #category : 'instance creation' }
UnicodeDictionaryWindow class >> on: aString automaton: anAutomaton dictionaries: aDictionarySet [

	^ self new setString: aString automaton: anAutomaton dictionaries: aDictionarySet
]

{ #category : 'private' }
UnicodeDictionaryWindow >> canStartAfter: anIndex [
	"Tell whether a scanner can start after this character. The rules must know their context there, and so must the dictionaries."

	| codePoint |
	codePoint := (string at: anIndex) asInteger.
	(automaton resetAt: codePoint) = 0 ifTrue: [ ^ false ].
	^ (dictionaries dictionaryFor: codePoint)
		  ifNil: [ (self isMaybeInGap: codePoint) not ]
		  ifNotNil: [ :dictionary | dictionary canStartAfter: anIndex in: string ]
]

{ #category : 'private' }
UnicodeDictionaryWindow >> isMaybeInGap: codePoint [
	"Tell whether a gap that began before this character can go on after it. The rules put a boundary after most of the characters that a gap can have, and it ends there."

	^ (dictionaries continuesGapAt: codePoint) and: [
		  (automaton classAt: codePoint) isAnyOf: #( ALetter Numeric ExtendNumLet Katakana ) ]
]

{ #category : 'private' }
UnicodeDictionaryWindow >> lastResetFrom: first downTo: last [

	first to: last + 1 by: -1 do: [ :index | (self canStartAfter: index) ifTrue: [ ^ index ] ].
	^ last
]

{ #category : 'private' }
UnicodeDictionaryWindow >> newScanner [
	"My superclass asks for its own scanner first, and then for one each time it reads backward. It is done with that one before it asks again, so I keep it. What it knows about a long run is then not looked for at each step."

	| new |
	reader ifNotNil: [ ^ reader ].
	new := UnicodeDictionaryScanner on: string automaton: automaton dictionaries: dictionaries.
	scanner ifNotNil: [ reader := new ].
	^ new
]

{ #category : 'initialization' }
UnicodeDictionaryWindow >> setString: aString automaton: anAutomaton dictionaries: aDictionarySet [

	dictionaries := aDictionarySet.
	self setString: aString automaton: anAutomaton
]
