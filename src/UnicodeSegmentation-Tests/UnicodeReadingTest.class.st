"
I check how much of a string is read, by counting the characters and not by a clock. A string of my tests is long, so that reading it once for each question shows.
"
Class {
	#name : 'UnicodeReadingTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeReadingTest >> forEachTextAndKindDo: aBlock [

	self texts do: [ :text | UnicodeSegmentation subclasses do: [ :kind | aBlock value: (UnicodeReadCounter on: text) value: kind ] ]
]

{ #category : 'running' }
UnicodeReadingTest >> repeat: aString [

	^ String new: 5000 streamContents: [ :stream | 5000 // aString size timesRepeat: [ stream nextPutAll: aString ] ]
]

{ #category : 'tests' }
UnicodeReadingTest >> testForward [
	"A lookahead reads some characters twice."

	self forEachTextAndKindDo: [ :text :kind |
			(kind on: text) do: [ :each |  ].
			self assert: text reads <= (text size * 3) ]
]

{ #category : 'tests' }
UnicodeReadingTest >> testIterationStopsEarly [

	UnicodeSegmentation subclasses do: [ :kind |
			| text |
			text := UnicodeReadCounter on: (self repeat: 'The quick brown fox jumps. ').
			(kind on: text) first: 2.
			self assert: text reads < 100 ]
]

{ #category : 'tests' }
UnicodeReadingTest >> testNextBoundaryAtEachIndex [

	self forEachTextAndKindDo: [ :text :kind |
			| segments |
			segments := kind on: text.
			1 to: text size do: [ :index | segments nextBoundaryAfter: index ].
			self assert: text reads <= (text size * 5) ]
]

{ #category : 'tests' }
UnicodeReadingTest >> testOneQuestionFarInOrdinaryText [
	"The answer needs only the characters around the index."

	UnicodeSegmentation subclasses do: [ :kind |
			| text |
			text := UnicodeReadCounter on: (self repeat: 'The quick brown fox jumps. ').
			(kind on: text) isBoundary: 4000.
			self assert: text reads < 100 ]
]

{ #category : 'tests' }
UnicodeReadingTest >> testPreviousBoundaryAtEachIndex [

	self forEachTextAndKindDo: [ :text :kind |
			| segments |
			segments := kind on: text.
			text size to: 2 by: -1 do: [ :index | segments previousBoundaryBefore: index ].
			self assert: text reads <= (text size * 5) ]
]

{ #category : 'tests' }
UnicodeReadingTest >> testTruncateReadsOnlyTheStart [

	| text |
	text := UnicodeReadCounter on: (self repeat: 'word ').
	self assert: ((UnicodeGraphemes on: text) truncateTo: 8 ellipsis: '...') equals: 'word ...'.
	self assert: text reads < 100
]

{ #category : 'running' }
UnicodeReadingTest >> texts [
	"Ordinary texts, and texts where a boundary depends on characters that are very far before it."

	^ {
		  (self repeat: 'The quick brown fox jumps. ').
		  (self repeat: 'word').
		  (self repeat: '... ').
		  (self repeat: '1,').
		  (self repeat: ' ').
		  (self repeat: (String with: 16r301 asCharacter)).
		  (self repeat: (String with: 16r1F1EB asCharacter)).
		  (self repeat: (String with: 16r1F468 asCharacter with: 16r200D asCharacter)).
		  (self repeat: (String with: 16r915 asCharacter with: 16r94D asCharacter)).
		  (self repeat: (String with: 16r4E2D asCharacter with: 16r201C asCharacter)).
		  ('a. ' , (self repeat: ',;')) }
]
