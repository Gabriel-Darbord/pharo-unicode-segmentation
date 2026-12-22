"
I check on random strings what must hold for any string. I draw the characters from every class of every kind of segmentation, always the same ones, as the seed is fixed.
"
Class {
	#name : 'UnicodeRandomStringsTest',
	#superclass : 'TestCase',
	#instVars : [
		'random'
	],
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeRandomStringsTest >> setUp [

	super setUp.
	random := Random seed: 18
]

{ #category : 'running' }
UnicodeRandomStringsTest >> stringsFor: aSegmentationClass count: count size: size do: aBlock [

	| characters |
	characters := (UnicodeCharacterSamples forContext: aSegmentationClass contextClass) characters.
	count timesRepeat: [
		aBlock value: ((1 to: size) collect: [ :index | (characters atRandom: random) atRandom: random ] as: String) ]
]

{ #category : 'tests' }
UnicodeRandomStringsTest >> testBackwardIsForward [
	"The strings are long enough for a search that starts at the end to stop before the start."

	UnicodeSegmentation subclasses do: [ :kind |
			self
				stringsFor: kind
				count: 30
				size: 800
				do: [ :string |
						| backward segments |
						segments := kind on: string.
						backward := OrderedCollection with: string size + 1.
						[ backward first > 1 ] whileTrue: [ backward addFirst: (segments previousBoundaryBefore: backward first) ].
						self assert: backward asArray equals: (kind on: string) boundaries ] ]
]

{ #category : 'tests' }
UnicodeRandomStringsTest >> testCharactersOfEveryClass [

	UnicodeSegmentation subclasses do: [ :kind |
		(UnicodeCharacterSamples forContext: kind contextClass) characters do: [ :each | self denyEmpty: each ] ]
]

{ #category : 'tests' }
UnicodeRandomStringsTest >> testQuestionsInAnyOrder [
	"An answer does not depend on the questions before it."

	UnicodeSegmentation subclasses do: [ :kind |
			self
				stringsFor: kind
				count: 5
				size: 2000
				do: [ :string |
						| boundaries segments |
						boundaries := (kind on: string) boundaries.
						segments := kind on: string.
						500 timesRepeat: [
								| index |
								index := random nextInteger: string size.
								(random nextInteger: 20) = 1 ifTrue: [ segments := kind on: string ].
								self assert: (segments isBoundary: index) equals: (boundaries includes: index).
								self assert: (segments nextBoundaryAfter: index) equals: (boundaries detect: [ :each | each > index ]).
								self
									assert: (segments previousBoundaryBefore: index + 1)
									equals: (boundaries at: (boundaries findLast: [ :each | each <= index ])) ] ] ]
]

{ #category : 'tests' }
UnicodeRandomStringsTest >> testSegmentsJoinToTheString [

	UnicodeSegmentation subclasses do: [ :kind |
			self
				stringsFor: kind
				count: 500
				size: 12
				do: [ :string |
						| segments |
						segments := (kind on: string) asArray.
						self assert: ('' join: segments) equals: string.
						self deny: (segments includes: '') ] ]
]

{ #category : 'tests' }
UnicodeRandomStringsTest >> testWrapAddsNoBlankLine [
	"A line without anything visible is at the start of the text or after a line end, whatever the width."

	self
		stringsFor: UnicodeLines
		count: 200
		size: 60
		do: [ :string |
				| lines |
				lines := UnicodeLines on: string.
				0 to: 3 do: [ :width |
						(lines wrapIntervalsTo: width measuredBy: [ :text | text size ]) do: [ :each |
								(lines lastVisibleFrom: each last downTo: each first) < each first ifTrue: [
									self assert: (each first = 1 or: [ lines isMandatoryBreak: each first ]) ] ] ] ]
]

{ #category : 'tests' }
UnicodeRandomStringsTest >> testWrapKeepsEveryCharacter [

	self
		stringsFor: UnicodeLines
		count: 200
		size: 60
		do: [ :string |
				| intervals graphemes |
				intervals := (UnicodeLines on: string) wrapIntervalsTo: 8 measuredBy: [ :text | text size ].
				graphemes := UnicodeGraphemes on: string.
				self assert: ('' join: (intervals collect: [ :each | string copyFrom: each first to: each last ])) equals: string.
				intervals do: [ :each | self assert: (graphemes isBoundary: each first) ] ]
]
