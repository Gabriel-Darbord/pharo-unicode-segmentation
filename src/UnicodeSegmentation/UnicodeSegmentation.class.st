"
I am the segments of a string, as a collection of strings that is computed while it is read. My subclasses are `UnicodeGraphemes`, `UnicodeWords`, `UnicodeSentences` and `UnicodeLines`.

```smalltalk
(UnicodeWords on: 'Hello, world') asArray. ""#('Hello' ',' ' ' 'world')""
(UnicodeWords on: 'Hello, world') detect: [ :each | each size = 1 ]. ""','""
```

`do:` and what is made from it read the string only as far as they need to. My segments joined together are the string.

I also answer the boundaries. A boundary is an index of the string: it is before the character at that index. The first one is 1 and the last one is the size of the string plus 1. An empty string has no segment and no boundary.

```smalltalk
| words |
words := UnicodeWords on: 'Hello, world'.
words boundaries. ""#(1 6 7 8 13)""
words isBoundary: 6. ""true""
words nextBoundaryAfter: 6. ""7""
words previousBoundaryBefore: 6. ""1""
```

These questions may start at any index. I keep what I learn to answer the next one, so make a new instance when the string changes, and do not share an instance between processes.
"
Class {
	#name : 'UnicodeSegmentation',
	#superclass : 'Collection',
	#instVars : [
		'string',
		'window'
	],
	#category : 'UnicodeSegmentation-Segments',
	#package : 'UnicodeSegmentation',
	#tag : 'Segments'
}

{ #category : 'accessing' }
UnicodeSegmentation class >> contextClass [
	"Answer the subclass of UnicodeBreakContext that has my rules."

	^ self subclassResponsibility
]

{ #category : 'testing' }
UnicodeSegmentation class >> isAbstract [

	^ self == UnicodeSegmentation
]

{ #category : 'instance creation' }
UnicodeSegmentation class >> on: aString [

	^ self new setString: aString
]

{ #category : 'adding' }
UnicodeSegmentation >> add: anObject [
	"I am computed from a string."

	^ self shouldNotImplement
]

{ #category : 'private' }
UnicodeSegmentation >> automaton [

	^ self class contextClass automaton
]

{ #category : 'boundaries' }
UnicodeSegmentation >> boundaries [
	"Answer every boundary, in ascending order."

	^ Array streamContents: [ :stream | self boundariesDo: [ :boundary | stream nextPut: boundary ] ]
]

{ #category : 'boundaries' }
UnicodeSegmentation >> boundariesDo: aBlock [
	"Evaluate aBlock with each boundary, in ascending order: 1, the start of each other segment, and the size of the string plus 1."

	string ifEmpty: [ ^ self ].
	aBlock value: 1.
	self innerBoundariesDo: aBlock.
	aBlock value: string size + 1
]

{ #category : 'private' }
UnicodeSegmentation >> classAt: anIndex [
	"Answer the UnicodeBreakClass of the character at anIndex."

	^ self automaton classAt: (string at: anIndex) asInteger
]

{ #category : 'enumerating' }
UnicodeSegmentation >> do: aBlock [
	"Evaluate aBlock with each segment, from the first to the last. The string is read as the segments are asked for, so a block that returns stops the reading."

	self startsAndEndsDo: [ :start :end | aBlock value: (string copyFrom: start to: end) ]
]

{ #category : 'accessing' }
UnicodeSegmentation >> first [

	self do: [ :each | ^ each ].
	^ self errorEmptyCollection
]

{ #category : 'accessing' }
UnicodeSegmentation >> first: aNumber [
	"Answer the first segments, at most aNumber of them, in an array. This does not read the rest of the string."

	^ Array streamContents: [ :stream |
			  | missing |
			  (missing := aNumber) > 0 ifTrue: [
					  self
						  detect: [ :each |
								  stream nextPut: each.
								  (missing := missing - 1) = 0 ]
						  ifNone: nil ] ]
]

{ #category : 'private' }
UnicodeSegmentation >> innerBoundariesDo: aBlock [
	"Evaluate aBlock with each boundary that is not at an end of the string."

	self newScanner boundariesUpTo: string size do: aBlock
]

{ #category : 'accessing' }
UnicodeSegmentation >> intervalAt: anIndex [
	"Answer the interval of the indices of the segment that holds the character at anIndex."

	| next |
	(anIndex between: 1 and: string size) ifFalse: [ ^ SubscriptOutOfBounds signalFor: anIndex ].
	next := self window boundaryAfter: anIndex.
	^ (self window boundaryBefore: anIndex + 1) to: next - 1
]

{ #category : 'boundaries' }
UnicodeSegmentation >> isBoundary: anIndex [
	"Tell whether a segment starts at anIndex, or ends just before it. An index outside of the string is no boundary."

	^ self window isBoundary: anIndex
]

{ #category : 'testing' }
UnicodeSegmentation >> isEmpty [

	^ string isEmpty
]

{ #category : 'accessing' }
UnicodeSegmentation >> last [

	self reverseDo: [ :each | ^ each ].
	^ self errorEmptyCollection
]

{ #category : 'private' }
UnicodeSegmentation >> newScanner [
	"Answer what goes forward through my string and finds the boundaries."

	^ UnicodeBoundaryScanner on: string automaton: self automaton
]

{ #category : 'private' }
UnicodeSegmentation >> newWindow [
	"Answer what finds the boundaries near any index of my string."

	^ UnicodeBoundaryWindow on: string automaton: self automaton
]

{ #category : 'boundaries' }
UnicodeSegmentation >> nextBoundaryAfter: anIndex [
	"Answer the first boundary after anIndex, or nil when there is none."

	(string isEmpty or: [ anIndex > string size ]) ifTrue: [ ^ nil ].
	anIndex < 1 ifTrue: [ ^ 1 ].
	^ self window boundaryAfter: anIndex
]

{ #category : 'boundaries' }
UnicodeSegmentation >> previousBoundaryBefore: anIndex [
	"Answer the last boundary before anIndex, or nil when there is none."

	(string isEmpty or: [ anIndex <= 1 ]) ifTrue: [ ^ nil ].
	anIndex > (string size + 1) ifTrue: [ ^ string size + 1 ].
	^ self window boundaryBefore: anIndex
]

{ #category : 'removing' }
UnicodeSegmentation >> remove: anObject ifAbsent: aBlock [
	"I am computed from a string."

	^ self shouldNotImplement
]

{ #category : 'enumerating' }
UnicodeSegmentation >> reverseDo: aBlock [
	"Evaluate aBlock with each segment, from the last to the first."

	self reverseStartsAndEndsDo: [ :start :end | aBlock value: (string copyFrom: start to: end) ]
]

{ #category : 'enumerating' }
UnicodeSegmentation >> reverseStartsAndEndsDo: aBlock [
	"The same from the last segment to the first."

	| next |
	next := string size + 1.
	[ next > 1 ] whileTrue: [
			| start |
			start := self window boundaryBefore: next.
			aBlock value: start value: next - 1.
			next := start ]
]

{ #category : 'accessing' }
UnicodeSegmentation >> segmentAt: anIndex [
	"Answer the segment that holds the character at anIndex."

	| interval |
	interval := self intervalAt: anIndex.
	^ string copyFrom: interval first to: interval last
]

{ #category : 'initialization' }
UnicodeSegmentation >> setString: aString [

	string := aString
]

{ #category : 'accessing' }
UnicodeSegmentation >> size [
	"Count the segments. This reads the whole string."

	| count |
	count := 0.
	self startsAndEndsDo: [ :start :end | count := count + 1 ].
	^ count
]

{ #category : 'private' }
UnicodeSegmentation >> species [
	"What collect: and select: answer."

	^ OrderedCollection
]

{ #category : 'enumerating' }
UnicodeSegmentation >> startsAndEndsDo: aBlock [
	"Evaluate aBlock with the index of the first character and of the last character of each segment. This copies nothing."

	| start |
	string ifEmpty: [ ^ self ].
	start := 1.
	self innerBoundariesDo: [ :boundary |
			aBlock value: start value: boundary - 1.
			start := boundary ].
	aBlock value: start value: string size
]

{ #category : 'accessing' }
UnicodeSegmentation >> string [

	^ string
]

{ #category : 'private' }
UnicodeSegmentation >> window [

	^ window ifNil: [ window := self newWindow ]
]
