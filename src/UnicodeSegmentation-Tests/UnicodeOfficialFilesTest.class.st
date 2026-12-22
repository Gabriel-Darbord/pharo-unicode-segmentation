"
I run the test files that Unicode publishes for UAX #29 and UAX #14. Every case is run and none is skipped: each test asserts how many cases the file has.

Each case is checked at every index of its string, for a boundary and for its absence, forward and backward.
"
Class {
	#name : 'UnicodeOfficialFilesTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Conformance',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Conformance'
}

{ #category : 'running' }
UnicodeOfficialFilesTest >> backwardBoundariesOf: aSegmentation [
	"Ask for the previous boundary, from the end of the string to its start."

	| boundaries |
	boundaries := OrderedCollection with: aSegmentation string size + 1.
	[ (aSegmentation previousBoundaryBefore: boundaries first) ifNotNil: [ :each | boundaries addFirst: each ] ] doWhileTrue: [
		boundaries first > 1 ].
	^ boundaries asArray
]

{ #category : 'running' }
UnicodeOfficialFilesTest >> check: aCase with: aSegmentationClass [

	| expected |
	expected := aCase boundaries asArray.
	self for: aCase assert: (aSegmentationClass on: aCase string) boundaries equals: expected.
	self for: aCase assert: (self backwardBoundariesOf: (aSegmentationClass on: aCase string)) equals: expected.
	self for: aCase assert: (self marksOf: (aSegmentationClass on: aCase string)) equals: aCase marks
]

{ #category : 'running' }
UnicodeOfficialFilesTest >> for: aCase assert: actual equals: expected [
	"Compare with the case beside each value, so that a failure tells the line of the file."

	self assert: aCase -> actual equals: aCase -> expected
]

{ #category : 'running' }
UnicodeOfficialFilesTest >> marksOf: aSegmentation [

	^ (1 to: aSegmentation string size + 1) collect: [ :index | aSegmentation isBoundary: index ]
]

{ #category : 'running' }
UnicodeOfficialFilesTest >> runFile: aString count: aNumber with: aSegmentationClass [

	| cases |
	cases := UnicodeBreakTestCase allIn: UnicodeDataFiles directory / 'auxiliary' / aString.
	self assert: cases size equals: aNumber.
	cases do: [ :each | self check: each with: aSegmentationClass ]
]

{ #category : 'tests' }
UnicodeOfficialFilesTest >> testGraphemes [

	self runFile: 'GraphemeBreakTest.txt' count: 853 with: UnicodeGraphemes
]

{ #category : 'tests' }
UnicodeOfficialFilesTest >> testSentences [

	self runFile: 'SentenceBreakTest.txt' count: 512 with: UnicodeSentences
]

{ #category : 'tests' }
UnicodeOfficialFilesTest >> testWords [

	self runFile: 'WordBreakTest.txt' count: 1944 with: UnicodeWords
]
