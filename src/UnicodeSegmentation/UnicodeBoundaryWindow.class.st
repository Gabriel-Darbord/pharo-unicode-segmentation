"
I answer questions about the boundaries near any index of a string, without reading the string from its start.

I know the boundaries of one part of the string: every boundary after the index `start`, up to the position of `scanner`, is in `boundaries`, in ascending order. A question about another part extends me, or moves me when that part is far. To start in the middle of the string, I go back to a character after which the context is known whatever comes before it, as the resets of `UnicodeBreakAutomaton` say, and `scanner` goes forward from there. In ordinary text such a character is never far.

Some texts have none for a long way, such as many regional indicators in a row, and some segments are very long, such as a letter with many combining marks. I remember what I have read, so asking for the previous boundary at each index of such a text does not read it again each time.

```smalltalk
| window |
window := UnicodeBoundaryWindow on: 'Hello world' automaton: UnicodeWordContext automaton.
window isBoundary: 7. ""true""
window boundaryBefore: 11. ""7""
window boundaryAfter: 7. ""12""
```

The string must not change while I am in use.
"
Class {
	#name : 'UnicodeBoundaryWindow',
	#superclass : 'Object',
	#instVars : [
		'string',
		'automaton',
		'scanner',
		'start',
		'boundaries'
	],
	#category : 'UnicodeSegmentation-Boundaries',
	#package : 'UnicodeSegmentation',
	#tag : 'Boundaries'
}

{ #category : 'instance creation' }
UnicodeBoundaryWindow class >> on: aString automaton: anAutomaton [

	^ self new setString: aString automaton: anAutomaton
]

{ #category : 'accessing' }
UnicodeBoundaryWindow >> boundaryAfter: anIndex [
	"Answer the first boundary after anIndex, which is between 1 and the size of the string."

	| count |
	anIndex = string size ifTrue: [ ^ anIndex + 1 ].
	self cover: anIndex + 1.
	count := self numberOfBoundariesBefore: anIndex + 1.
	count < boundaries size ifTrue: [ ^ boundaries at: count + 1 ].
	^ (scanner nextBoundaryUpTo: string size) ifNotNil: [ :boundary | boundaries addLast: boundary ] ifNil: [ string size + 1 ]
]

{ #category : 'accessing' }
UnicodeBoundaryWindow >> boundaryBefore: anIndex [
	"Answer the last boundary before anIndex, which is between 2 and the size of the string plus 1."

	| count |
	anIndex > 2
		ifTrue: [ self cover: anIndex - 1 ]
		ifFalse: [ ^ 1 ].
	[ (count := self numberOfBoundariesBefore: anIndex) = 0 ] whileTrue: [
			start = 0 ifTrue: [ ^ 1 ].
			self extendBackwardTo: start ].
	^ boundaries at: count
]

{ #category : 'private' }
UnicodeBoundaryWindow >> cover: anIndex [
	"Learn whether there is a boundary before the character at anIndex."

	anIndex > scanner position ifTrue: [ ^ self extendForwardTo: anIndex ].
	anIndex <= start ifTrue: [ self extendBackwardTo: anIndex ]
]

{ #category : 'private' }
UnicodeBoundaryWindow >> extendBackwardTo: anIndex [
	"Learn the boundaries from some characters before anIndex up to what I know. When that is far, forget it instead."

	| reset known reader |
	reset := self lastResetFrom: anIndex - self stride downTo: 0.
	start - anIndex > self nearness ifTrue: [
			self
				moveTo: reset;
				readUpTo: anIndex.
			^ self ].
	known := OrderedCollection new.
	reader := self newScanner.
	self start: reader after: reset.
	reader boundariesUpTo: start do: [ :boundary | known addLast: boundary ].
	boundaries addAllFirst: known.
	start := reset
]

{ #category : 'private' }
UnicodeBoundaryWindow >> extendForwardTo: anIndex [
	"Read on when anIndex is near. When it is far, move to the last reset before it, unless there is none after what I know."

	anIndex - scanner position > self nearness ifTrue: [
			| reset |
			reset := self lastResetFrom: anIndex - 1 downTo: scanner position.
			reset > scanner position ifTrue: [ self moveTo: reset ] ].
	self readUpTo: anIndex
]

{ #category : 'accessing' }
UnicodeBoundaryWindow >> isBoundary: anIndex [

	| count |
	(anIndex between: 1 and: string size + 1) ifFalse: [ ^ false ].
	(anIndex = 1 or: [ anIndex > string size ]) ifTrue: [ ^ string isNotEmpty ].
	self cover: anIndex.
	count := self numberOfBoundariesBefore: anIndex.
	^ count < boundaries size and: [ (boundaries at: count + 1) = anIndex ]
]

{ #category : 'private' }
UnicodeBoundaryWindow >> lastResetFrom: first downTo: last [
	"Answer the index of the last character with a reset, going back from first, or last when none comes after it."

	first to: last + 1 by: -1 do: [ :index | (self resetAt: (string at: index) asInteger) = 0 ifFalse: [ ^ index ] ].
	^ last
]

{ #category : 'private' }
UnicodeBoundaryWindow >> moveTo: anIndex [
	"Forget what I know, and start again after a character that has a reset, or at the start of the string."

	start := anIndex.
	self start: scanner after: anIndex.
	boundaries := OrderedCollection new
]

{ #category : 'private' }
UnicodeBoundaryWindow >> nearness [
	"How many unknown characters I read rather than forget what I know."

	^ 256
]

{ #category : 'private' }
UnicodeBoundaryWindow >> newScanner [

	^ UnicodeBoundaryScanner on: string automaton: automaton
]

{ #category : 'private' }
UnicodeBoundaryWindow >> numberOfBoundariesBefore: anIndex [
	"Count the boundaries I know before anIndex, with a binary search."

	| low high |
	low := 0.
	high := boundaries size.
	[ low < high ] whileTrue: [
			| middle |
			middle := low + high + 1 // 2.
			(boundaries at: middle) < anIndex
				ifTrue: [ low := middle ]
				ifFalse: [ high := middle - 1 ] ].
	^ low
]

{ #category : 'private' }
UnicodeBoundaryWindow >> readUpTo: anIndex [

	scanner boundariesUpTo: anIndex do: [ :boundary | boundaries addLast: boundary ]
]

{ #category : 'private' }
UnicodeBoundaryWindow >> resetAt: codePoint [
	"Answer the number of the context after this character when a scanner can start there, and 0 otherwise."

	^ automaton resetAt: codePoint
]

{ #category : 'initialization' }
UnicodeBoundaryWindow >> setString: aString automaton: anAutomaton [

	string := aString.
	automaton := anAutomaton.
	scanner := self newScanner.
	start := 0.
	boundaries := OrderedCollection new
]

{ #category : 'private' }
UnicodeBoundaryWindow >> start: aScanner after: anIndex [

	aScanner startAfter: anIndex context: (anIndex = 0
			 ifTrue: [ 1 ]
			 ifFalse: [ automaton resetAt: (string at: anIndex) asInteger ])
]

{ #category : 'private' }
UnicodeBoundaryWindow >> stride [
	"How many characters I go back at least. Going one by one would be slower for who asks for one previous boundary after the other."

	^ 32
]
