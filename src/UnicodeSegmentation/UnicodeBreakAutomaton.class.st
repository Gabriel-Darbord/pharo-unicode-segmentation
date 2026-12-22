"
I am the tables that find the boundaries of one segmentation, made from the rules of a `UnicodeBreakContext` and from the properties in `UnicodeSegmentationData`.

```smalltalk
UnicodeGraphemeContext automaton classes.
UnicodeGraphemeContext automaton contexts.
UnicodeGraphemeContext automaton classAt: $a codePoint.
```

A character has a class, a number that `classNumberAt:` finds in two steps. `blockStarts` tells where the block of 128 code points is in `blocks`, and `blocks` gives the class. Blocks that are equal are stored once.

`transitions` has a row for each context and a column for each class. An entry holds the number of the next context, and in its low four bits the verdict: 0 to join, 1 to break, and from 2 on the position in `lookaheads` of what decides, plus one.

`resets` holds, for each class, the context after a character of that class when it is the same whatever comes before it, and 0 otherwise. This is what lets a search start in the middle of a text: go back to a character with a reset, and go forward from there. I find the resets in the transitions, so they need no rules of their own.
"
Class {
	#name : 'UnicodeBreakAutomaton',
	#superclass : 'Object',
	#instVars : [
		'classes',
		'contexts',
		'blockStarts',
		'blocks',
		'transitions',
		'lookaheads',
		'resets'
	],
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'instance creation' }
UnicodeBreakAutomaton class >> forContext: aContextClass [
	"aContextClass is a subclass of UnicodeBreakContext."

	^ self new setContext: aContextClass
]

{ #category : 'accessing' }
UnicodeBreakAutomaton >> blockStarts [

	^ blockStarts
]

{ #category : 'accessing' }
UnicodeBreakAutomaton >> blocks [

	^ blocks
]

{ #category : 'building' }
UnicodeBreakAutomaton >> buildTransitionsFrom: aContext [
	"Ask every context that can happen about every class. A context found on the way is asked in its turn."

	| numbers entries next |
	contexts := OrderedCollection with: aContext.
	numbers := Dictionary with: aContext -> 1.
	lookaheads := OrderedCollection new.
	entries := OrderedCollection new.
	next := 0.
	[ next < contexts size ] whileTrue: [
			| context |
			context := contexts at: (next := next + 1).
			entries addAll: (classes collect: [ :class |
						 | following number |
						 following := context after: class.
						 number := numbers at: following ifAbsentPut: [
								           contexts add: following.
								           contexts size ].
						 (number bitShift: 4) + (self numberOfVerdict: (context verdictBefore: class)) ]) ].
	contexts := contexts asArray.
	lookaheads := lookaheads asArray.
	lookaheads do: [ :each | each prepareFor: classes ].
	transitions := entries as: DoubleByteArray
]

{ #category : 'accessing' }
UnicodeBreakAutomaton >> classAt: codePoint [

	^ classes at: (self classNumberAt: codePoint)
]

{ #category : 'accessing' }
UnicodeBreakAutomaton >> classNumberAt: codePoint [
	"A Pharo character can be above U+10FFFF, the last code point of Unicode. It has the class of U+10FFFF, which no version of Unicode assigns."

	| known |
	known := codePoint min: 16r10FFFF.
	^ blocks at: (blockStarts at: (known bitShift: -7) + 1) + (known bitAnd: 127) + 1
]

{ #category : 'building' }
UnicodeBreakAutomaton >> classNumbersFor: aContextClass [
	"Fill classes, and answer the number of the class of each code point. The properties do not change inside a run, so this asks for a class once for each part where all of them stay the same."

	| properties runs numbers codePoints first |
	properties := UnicodeSegmentationData propertiesNamed: aContextClass propertyNames.
	runs := Array new: properties size withAll: 1.
	numbers := Dictionary new.
	codePoints := ByteArray new: 16r110000.
	first := 0.
	[ first <= 16r10FFFF ] whileTrue: [
			| ends last class |
			ends := properties with: runs collect: [ :property :run | property lastCodePointOfRun: run ].
			last := ends min.
			class := aContextClass classForValues: (properties with: runs collect: [ :property :run | property valueOfRun: run ]).
			codePoints from: first + 1 to: last + 1 put: (numbers at: class ifAbsentPut: [ numbers size + 1 ]).
			runs := runs with: ends collect: [ :run :end |
					        end = last
						        ifTrue: [ run + 1 ]
						        ifFalse: [ run ] ].
			first := last + 1 ].
	aContextClass classesOfSingleCharacters keysAndValuesDo: [ :codePoint :class |
		codePoints at: codePoint + 1 put: (numbers at: class ifAbsentPut: [ numbers size + 1 ]) ].
	classes := Array new: numbers size.
	numbers keysAndValuesDo: [ :class :number | classes at: number put: class ].
	^ codePoints
]

{ #category : 'accessing' }
UnicodeBreakAutomaton >> classes [

	^ classes
]

{ #category : 'building' }
UnicodeBreakAutomaton >> compressBlocks: codePoints [
	"Cut the numbers of the classes in blocks of 128, and store equal blocks once."

	| starts |
	starts := Dictionary new.
	blockStarts := DoubleByteArray new: codePoints size // 128.
	blocks := ByteArray streamContents: [ :stream |
			          1 to: blockStarts size do: [ :index |
					          | block |
					          block := codePoints copyFrom: index - 1 * 128 + 1 to: index * 128.
					          blockStarts at: index put: (starts at: block ifAbsentPut: [
								           stream nextPutAll: block.
								           stream position - 128 ]) ] ]
]

{ #category : 'accessing' }
UnicodeBreakAutomaton >> contextAfter: aClassNumber from: aContextNumber [

	^ (transitions at: aContextNumber - 1 * classes size + aClassNumber) bitShift: -4
]

{ #category : 'accessing' }
UnicodeBreakAutomaton >> contexts [

	^ contexts
]

{ #category : 'building' }
UnicodeBreakAutomaton >> findResets [

	resets := (1 to: classes size) collect: [ :class |
			          | next |
			          next := (1 to: contexts size) collect: [ :context | self contextAfter: class from: context ] as: Set.
			          next size = 1
				          ifTrue: [ next anyOne ]
				          ifFalse: [ 0 ] ]
]

{ #category : 'accessing' }
UnicodeBreakAutomaton >> lookaheads [

	^ lookaheads
]

{ #category : 'building' }
UnicodeBreakAutomaton >> numberOfVerdict: aVerdict [

	aVerdict == #join ifTrue: [ ^ 0 ].
	aVerdict == #break ifTrue: [ ^ 1 ].
	^ 1 + (lookaheads indexOf: aVerdict ifAbsent: [
			   lookaheads add: aVerdict.
			   lookaheads size ])
]

{ #category : 'printing' }
UnicodeBreakAutomaton >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		print: classes size;
		nextPutAll: ' classes, ';
		print: contexts size;
		nextPutAll: ' contexts)'
]

{ #category : 'accessing' }
UnicodeBreakAutomaton >> resetAt: codePoint [
	"Answer the number of the context after this character when it is the same whatever comes before it, and 0 otherwise."

	^ resets at: (self classNumberAt: codePoint)
]

{ #category : 'initialization' }
UnicodeBreakAutomaton >> setContext: aContextClass [

	self
		compressBlocks: (self classNumbersFor: aContextClass);
		buildTransitionsFrom: aContextClass start;
		findResets
]

{ #category : 'accessing' }
UnicodeBreakAutomaton >> transitions [

	^ transitions
]
