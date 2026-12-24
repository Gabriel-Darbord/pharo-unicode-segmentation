"
I check how `UnicodeTreebankComparison` reads a treebank and counts the words that are right. The sentences are written for me: the real treebanks are not in the repository, and `scripts/compare/corpora/with-pharo.sh` compares them.
"
Class {
	#name : 'UnicodeTreebankComparisonTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-DictionaryTests-Conformance',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Conformance'
}

{ #category : 'running' }
UnicodeTreebankComparisonTest >> comparisonOf: aText forms: forms [
	"Answer a comparison that has read one sentence. Each form is the first two fields of a line."

	| comparison |
	comparison := UnicodeTreebankComparison new.
	comparison readFrom: (String streamContents: [ :stream |
				 stream
					 nextPutAll: '# text = ';
					 nextPutAll: aText;
					 lf.
				 forms do: [ :each |
						 stream
							 nextPutAll: each first;
							 tab;
							 nextPutAll: each second;
							 tab;
							 nextPut: $_;
							 lf ].
				 stream lf ]).
	^ comparison
]

{ #category : 'tests' }
UnicodeTreebankComparisonTest >> testPrecisionAndRecall [
	"This project finds four words, and two are right. The answer of ICU4J is not a true one here: it has three words, and one is right. The space is no word."

	| comparison questions |
	comparison := self comparisonOf: '京都に行く 京都' forms: #( #( '1' '京都に' ) #( '2' '行く' ) #( '3' '京都' ) ).
	questions := String streamContents: [ :stream | comparison write: '京都に行く 京都' locale: 'root' on: stream ].
	comparison compareStream: questions readStream with: (String lf join: #( '3 6 7 9' '9' )) readStream.
	self assert: (comparison precisionOf: #here) equals: 1 / 2.
	self assert: (comparison recallOf: #here) equals: 2 / 3.
	self assert: (comparison precisionOf: #there) equals: 1 / 3.
	self assert: (comparison recallOf: #there) equals: 1 / 3.
	self
		should: [ comparison check ]
		raise: Error
		whoseDescriptionIncludes: 'words at 4, only here'
		description: 'A difference'
]

{ #category : 'tests' }
UnicodeTreebankComparisonTest >> testSentences [
	"The word of a range is in the text, and its parts are not. A number with a point is for a word that is not in the text either."

	| comparison |
	comparison := self comparisonOf: '京都に 行く' forms: #( #( '1-2' '京都に' ) #( '1' '京都' ) #( '2' 'に' ) #( '2.1' '私' ) #( '3' '行く' ) ).
	self assert: comparison sentences size equals: 1.
	self assert: comparison sentences first key equals: '京都に 行く'.
	self assertCollection: comparison sentences first value hasSameElements: {
			(1 to: 3).
			(5 to: 6) }
]

{ #category : 'tests' }
UnicodeTreebankComparisonTest >> testTextWithoutTheWordFails [

	self
		should: [ self comparisonOf: '京都に行く' forms: #( #( '1' '東京' ) ) ]
		raise: Error
		whoseDescriptionIncludes: 'does not have the word'
		description: 'A word of another text'
]
