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
	"Answer why the case does not apply, from its locale and its characters only, or nil."

	aCase string ifEmpty: [ ^ 'An empty text has a boundary in ICU' ].
	aCase kind == #line ifTrue: [ (aCase locale = 'ja' or: [ aCase locale includes: $@ ]) ifTrue: [ ^ 'Line rules of the locale' ] ].
	(aCase kind == #word and: [ aCase locale = 'en_US_POSIX' ]) ifTrue: [ ^ 'Word rules of the locale' ].
	UnicodeDictionaryComparison new causes keysAndValuesDo: [ :name :intervals |
			(name beginsWith: 'Burmese') | (aCase kind == #word) ifTrue: [
				(aCase string anySatisfy: [ :each | intervals anySatisfy: [ :interval | interval includes: each asInteger ] ]) ifTrue: [
					^ name ] ] ].
	^ nil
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
	self assert: (reasons occurrencesOf: 'Line rules of the locale') equals: 46.
	self assert: (reasons occurrencesOf: 'Word rules of the locale') equals: 2.
	self assert: (reasons occurrencesOf: 'Burmese dictionary of ICU') equals: 5.
	self
		assert: (reasons occurrencesOf: 'Chinese and Japanese dictionary of ICU, and its rules for these scripts and Korean')
		equals: 34
]

{ #category : 'tests' }
UnicodeIcuCasesTest >> testThaiLaoAndKhmerCases [
	"A case with characters of a dictionary of this project has no reason to differ."

	| dictionaries cases |
	dictionaries := UnicodeDictionarySet loaded.
	cases := self cases select: [ :each |
		         each string anySatisfy: [ :character | (dictionaries dictionaryFor: character asInteger) isNotNil ] ].
	self assert: cases size > 25.
	cases do: [ :each | self assert: each string -> each segmentation boundaries equals: each string -> each boundaries ]
]
