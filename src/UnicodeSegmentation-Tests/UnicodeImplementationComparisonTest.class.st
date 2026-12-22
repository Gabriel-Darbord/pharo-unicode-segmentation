"
I check that the comparison with another implementation finds a difference where there is one, and only there.
"
Class {
	#name : 'UnicodeImplementationComparisonTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Comparison',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Comparison'
}

{ #category : 'tests' }
UnicodeImplementationComparisonTest >> testAnswer [

	| comparison |
	comparison := UnicodeImplementationComparison new.
	self assert: (comparison answerFor: 'G 65 301 61') equals: '3 4'.
	self assert: (comparison answerFor: 'W 61 62 20') equals: '3 4'.
	self assert: (comparison answerFor: 'S 61 2E 20 42') equals: '4 5'.
	self assert: (comparison answerFor: 'L 61 A 62 20 63') equals: '3! 5 6!'
]

{ #category : 'tests' }
UnicodeImplementationComparisonTest >> testDifferences [

	| comparison strings answers lines |
	comparison := UnicodeImplementationComparison new.
	strings := FileSystem memory / 'strings.txt'.
	answers := FileSystem memory / 'answers.txt'.
	comparison writeStrings: 5 to: strings.
	lines := (strings readStreamDo: [ :stream | stream contents lines ]) collect: [ :each | comparison answerFor: each ].
	self assert: lines size equals: 20.
	self write: lines to: answers.
	self assertEmpty: (comparison differencesBetween: strings and: answers).
	lines at: 3 put: '1'.
	self write: lines to: answers.
	self assert: (comparison differencesBetween: strings and: answers) size equals: 1
]

{ #category : 'helpers' }
UnicodeImplementationComparisonTest >> write: lines to: aFileReference [

	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :stream |
			lines do: [ :each |
					stream
						nextPutAll: each;
						lf ] ]
]
