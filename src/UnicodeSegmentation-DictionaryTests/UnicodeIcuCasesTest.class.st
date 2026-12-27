"
I run the cases for words and lines of the test file of ICU 79.1, `rbbitst.txt`. A case that asks for something else than this project gives must have a named reason, and I count the cases for each reason. `UnicodeDictionaryComparisonTest` compares the same strings with the answers that ICU4J gives without these reasons, so no case is left out.
"
Class {
	#name : 'UnicodeIcuCasesTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-DictionaryTests-Conformance',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Conformance'
}

{ #category : 'running' }
UnicodeIcuCasesTest >> cases [

	^ UnicodeDictionaryComparison new icuCases
]

{ #category : 'running' }
UnicodeIcuCasesTest >> reasonFor: aCase [
	"Answer why the case does not apply, from its locale only, or nil."

	aCase string ifEmpty: [ ^ 'An empty text has a boundary in ICU' ].
	aCase kind == #line ifTrue: [ ^ (aCase locale endsWith: '@lw=phrase') ifTrue: [ 'Lines end between phrases' ] ].
	^ aCase locale = 'en_US_POSIX' ifTrue: [ 'Word rules of the locale' ]
]

{ #category : 'tests' }
UnicodeIcuCasesTest >> testCasesWithAStyle [
	"Each case for Japanese that asks for a style, the three for English, and those for Japanese and Korean without a style. None has a reason to differ."

	| cases |
	cases := self cases select: [ :each | each kind == #line ].
	{
		('ja@lb=strict' -> 1).
		('ja@lb=normal' -> 3).
		('ja@lb=loose' -> 14).
		('en@lb=strict' -> 1).
		('en@lb=normal' -> 1).
		('en@lb=loose' -> 1).
		('ja' -> 5).
		('ko' -> 10) } do: [ :expected |
			| chosen |
			chosen := cases select: [ :each | each locale = expected key ].
			self assert: expected key -> chosen size equals: expected.
			chosen do: [ :each | self assert: each string -> each segmentation boundaries equals: each string -> each boundaries ] ]
]

{ #category : 'tests' }
UnicodeIcuCasesTest >> testCasesWithDictionaries [
	"A case with a character of a dictionary has no reason to differ."

	| dictionaries words others |
	dictionaries := UnicodeDictionarySet loaded.
	words := self cases select: [ :each |
		         each kind == #word and: [
			         each string anySatisfy: [ :character | (dictionaries dictionaryFor: character asInteger) isNotNil ] ] ].
	dictionaries := dictionaries forLines.
	others := self cases select: [ :each |
		          each kind == #line and: [
			          each string anySatisfy: [ :character | (dictionaries dictionaryFor: character asInteger) isNotNil ] ] ].
	self assert: words size equals: 70.
	self assert: others size equals: 28.
	words , others do: [ :each | self assert: each string -> each segmentation boundaries equals: each string -> each boundaries ]
]

{ #category : 'tests' }
UnicodeIcuCasesTest >> testEveryCase [

	| cases reasons |
	cases := self cases.
	self assert: cases size equals: 372.
	self assert: (cases count: [ :each | each kind == #word ]) equals: 133.
	reasons := Bag new.
	cases do: [ :each |
			each segmentation boundaries = each boundaries ifFalse: [
					| reason |
					reason := self reasonFor: each.
					self assert: reason isNotNil description: [ each string printString ].
					reasons add: reason ] ].
	self assert: (reasons occurrencesOf: 'An empty text has a boundary in ICU') equals: 1.
	self assert: (reasons occurrencesOf: 'Lines end between phrases') equals: 39.
	self assert: (reasons occurrencesOf: 'Word rules of the locale') equals: 1
]
