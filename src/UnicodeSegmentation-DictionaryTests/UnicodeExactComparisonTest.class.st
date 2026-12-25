"
I compare a fixed set of texts, with all the dictionaries, with the answers of ICU4J 79.1 in `data/icu4j-79.1/all-dictionaries.txt`. No Java is needed for that. `scripts/compare/icu4j/with-pharo.sh` checks this file, and compares many more texts.

I also check that the comparison finds what is wrong: an index that counts a character outside of the Basic Multilingual Plane twice, a wrong cost, and a word that is lost.
"
Class {
	#name : 'UnicodeExactComparisonTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-DictionaryTests-Conformance',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Conformance'
}

{ #category : 'running' }
UnicodeExactComparisonTest >> answers [

	^ (UnicodeDictionaryFiles comparison / 'all-dictionaries.txt') contents
]

{ #category : 'running' }
UnicodeExactComparisonTest >> compareWithCosts: costs [
	"Compare the fixed texts with a dictionary that has these words."

	| comparison dictionary |
	dictionary := UnicodeChineseJapaneseDictionary new.
	dictionary instVarNamed: #words put: (UnicodeWordCosts readFrom: (UnicodeWordCostsBuilder words: costs) bytes).
	comparison := UnicodeExactComparison new.
	comparison replaceDictionary: dictionary.
	^ comparison compareStream: self questions readStream with: self answers readStream
]

{ #category : 'running' }
UnicodeExactComparisonTest >> costs [

	| costs |
	costs := Dictionary new.
	UnicodeChineseJapaneseDictionary default words keysAndValuesDo: [ :word :cost | costs at: word put: cost ].
	^ costs
]

{ #category : 'running' }
UnicodeExactComparisonTest >> defaultTimeLimit [
	"The tables are large, and a machine that runs the tests can be slow."

	^ 2 minutes
]

{ #category : 'running' }
UnicodeExactComparisonTest >> questions [
	"Answer the fixed texts, as the comparison writes them for ICU4J."

	| comparison |
	comparison := UnicodeExactComparison new.
	^ String streamContents: [ :stream | comparison write: comparison fixedTexts on: stream ]
]

{ #category : 'tests' }
UnicodeExactComparisonTest >> testFixedTexts [
	"The checksum is that of the texts for which ICU4J gave the answers."

	| questions comparison |
	questions := self questions.
	self assert: (SHA256 new hashMessage: questions) hex equals: '391837159723f289e6dbb1ade8073b4af34839ee46fedbc3c8fcc5765c07626a'.
	comparison := UnicodeExactComparison new.
	comparison compareStream: questions readStream with: self answers readStream.
	self assertEmpty: comparison unexplained.
	self assertEmpty: comparison explained.
	self assert: (comparison scores at: #words -> #inside) equals: #( 6845 0 0 ).
	self assert: (comparison scores at: #words -> #edge) equals: #( 2191 0 0 ).
	self assert: (comparison scores at: #lines -> #inside) equals: #( 11096 0 0 ).
	self assert: (comparison scores at: #lines -> #edge) equals: #( 1352 0 0 )
]

{ #category : 'tests' }
UnicodeExactComparisonTest >> testIndexAfterACharacterOutsideOfTheBasicPlane [
	"ICU4J counts in units of UTF-16, and its answers are written in characters. An answer that was not converted must fail."

	| text compare |
	text := (String with: 16r20BB7 asCharacter) , '京都に'.
	compare := [ :words |
		           | comparison questions |
		           comparison := UnicodeExactComparison new.
		           questions := String streamContents: [ :stream | comparison write: text locale: 'root' on: stream ].
		           comparison compareStream: questions readStream with: (String lf join: {
					            words.
					            '2 3 4 5' }) readStream ].
	self assertEmpty: (compare value: '2 4 5') unexplained.
	self assert: (compare value: '3 5 6') unexplained size equals: 3
]

{ #category : 'tests' }
UnicodeExactComparisonTest >> testLostWordIsFound [

	| costs |
	costs := self costs.
	self assertEmpty: (self compareWithCosts: costs) unexplained.
	costs removeKey: '日本'.
	self
		should: [ (self compareWithCosts: costs) check ]
		raise: Error
		whoseDescriptionIncludes: 'are not explained'
		description: 'A word that is lost'
]

{ #category : 'tests' }
UnicodeExactComparisonTest >> testWrongCostIsFound [
	"The word is a frequent one, with a cost that is too high."

	| costs |
	costs := self costs.
	costs at: 'の' put: 255.
	self
		should: [ (self compareWithCosts: costs) check ]
		raise: Error
		whoseDescriptionIncludes: 'are not explained'
		description: 'A wrong cost'
]
