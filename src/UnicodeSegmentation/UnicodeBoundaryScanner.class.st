"
I go forward through a string and find its boundaries with a `UnicodeBreakAutomaton`.

`position` is the index of the last character I have read, and `context` the number of the context after it. A boundary is the index of the character it comes before.

```smalltalk
| scanner |
scanner := UnicodeBoundaryScanner on: 'Hello world' automaton: UnicodeWordContext automaton.
scanner nextBoundaryUpTo: 11. ""6""
scanner nextBoundaryUpTo: 11. ""7""
scanner nextBoundaryUpTo: 11. ""nil""
```

I do not answer the boundaries at the start and at the end of the text, which every text has.
"
Class {
	#name : 'UnicodeBoundaryScanner',
	#superclass : 'Object',
	#instVars : [
		'string',
		'automaton',
		'position',
		'context'
	],
	#category : 'UnicodeSegmentation-Boundaries',
	#package : 'UnicodeSegmentation',
	#tag : 'Boundaries'
}

{ #category : 'instance creation' }
UnicodeBoundaryScanner class >> on: aString automaton: anAutomaton [

	^ self new setString: aString automaton: anAutomaton
]

{ #category : 'scanning' }
UnicodeBoundaryScanner >> boundariesUpTo: limit do: aBlock [
	"Evaluate aBlock with each boundary from here up to the character at limit."

	[ position < limit ] whileTrue: [ (self nextBoundaryUpTo: limit) ifNotNil: [ :boundary | aBlock value: boundary ] ]
]

{ #category : 'scanning' }
UnicodeBoundaryScanner >> nextBoundaryUpTo: limit [
	"Read characters up to the one at limit, and stop at the first that has a boundary before it. Answer its index, or nil when there is none. This finds the class of a character as UnicodeBreakAutomaton>>classNumberAt: does, without a message for each character."

	| blockStarts blocks transitions lookaheads width index state |
	blockStarts := automaton blockStarts.
	blocks := automaton blocks.
	transitions := automaton transitions.
	lookaheads := automaton lookaheads.
	width := automaton classes size.
	index := position.
	state := context.
	[ index < limit ] whileTrue: [
			| codePoint entry verdict |
			index := index + 1.
			codePoint := (string at: index) asInteger.
			codePoint > 16r10FFFF ifTrue: [ codePoint := 16r10FFFF ].
			entry := transitions at:
				         state - 1 * width + (blocks at: (blockStarts at: (codePoint bitShift: -7) + 1) + (codePoint bitAnd: 127) + 1).
			state := entry bitShift: -4.
			verdict := entry bitAnd: 15.
			(verdict > 0 and: [ verdict = 1 or: [ (lookaheads at: verdict - 1) breaksIn: string after: index with: automaton ] ]) ifTrue: [
					context := state.
					^ position := index ] ].
	position := index.
	context := state.
	^ nil
]

{ #category : 'accessing' }
UnicodeBoundaryScanner >> position [

	^ position
]

{ #category : 'initialization' }
UnicodeBoundaryScanner >> setString: aString automaton: anAutomaton [

	string := aString.
	automaton := anAutomaton.
	self startAfter: 0 context: 1
]

{ #category : 'initialization' }
UnicodeBoundaryScanner >> startAfter: anIndex context: aNumber [
	"Go on from anIndex, the index of the last character read. aNumber is the context after it."

	position := anIndex.
	context := aNumber
]
