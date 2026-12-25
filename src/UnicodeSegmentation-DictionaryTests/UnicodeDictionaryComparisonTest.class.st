"
I compare a fixed set of texts with the answers of ICU4J 79.1 in `data/icu4j-79.1/answers.txt`, so that any version of Pharo can do it without Java. `scripts/compare/icu4j/with-pharo.sh` checks this file, and compares many more texts.

I also check the comparison itself: it must find a difference that I put in the answers.
"
Class {
	#name : 'UnicodeDictionaryComparisonTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-DictionaryTests-Conformance',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Conformance'
}

{ #category : 'running' }
UnicodeDictionaryComparisonTest >> answers [

	^ (UnicodeDictionaryFiles comparison / 'answers.txt') contents
]

{ #category : 'running' }
UnicodeDictionaryComparisonTest >> compare: codePoints answers: lines [
	"lines has the answers of ICU4J for words and for lines, and after each of them the answer without the dictionaries for other scripts."

	| comparison questions |
	comparison := UnicodeDictionaryComparison new.
	questions := String streamContents: [ :stream |
		             comparison write: (codePoints collect: [ :each | each asCharacter ] as: String) locale: 'root' on: stream ].
	^ comparison compareStream: questions readStream with: (String lf join: lines) readStream
]

{ #category : 'running' }
UnicodeDictionaryComparisonTest >> questions [
	"Answer the fixed texts, as the comparison writes them for ICU4J."

	| comparison |
	comparison := UnicodeDictionaryComparison new.
	^ String streamContents: [ :stream | comparison write: comparison fixedTexts on: stream ]
]

{ #category : 'tests' }
UnicodeDictionaryComparisonTest >> testBurmeseDictionary [
	"This comparison leaves the dictionary of Burmese out. Without it, a Burmese run is one part."

	| comparison |
	comparison := self
		              compare: #( 16r1006 16r103C 16r1014 16r103A 16r1019 16r102C 16r1005 16r102C )
		              answers: #( '3 5 7 9' '9' '3 5 7 9' '9' ).
	self assertEmpty: comparison unexplained.
	self assert: (comparison explained occurrencesOf: #words -> 'Burmese dictionary of ICU') equals: 3.
	self assert: (comparison explained occurrencesOf: #lines -> 'Burmese dictionary of ICU') equals: 3
]

{ #category : 'tests' }
UnicodeDictionaryComparisonTest >> testChineseAndJapaneseDictionary [
	"This comparison leaves the dictionary of Chinese and Japanese out. ICU cuts Katakana with it too. UAX #29 puts a boundary at each side of an ideograph (WB999), and none between two Katakana (WB13)."

	| comparison |
	comparison := self compare: #( 16r65E5 16r672C 16r8A9E ) answers: #( '4' '2 3 4' '2 3 4' '2 3 4' ).
	self assertEmpty: comparison unexplained.
	self assert: comparison explained size equals: 2.
	comparison := self compare: #( 16r3053 16r3093 ) answers: #( '3' '2 3' '2 3' '2 3' ).
	self assertEmpty: comparison unexplained.
	self assert: comparison explained size equals: 1
]

{ #category : 'tests' }
UnicodeDictionaryComparisonTest >> testComparisonFindsADifference [
	"In a Thai run, a difference has no explanation, also when both answers of ICU4J have it."

	| thai |
	thai := 'ภาษาไทย' collect: [ :each | each codePoint ] as: Array.
	self assertEmpty: (self compare: thai answers: #( '5 8' '5 8' '5 8' '5 8' )) unexplained.
	self assert: (self compare: thai answers: #( '6 8' '6 8' '5 8' '5 8' )) unexplained size equals: 2.
	self assert: (self compare: thai answers: #( '6 8' '5 8' '5 8' '5 8' )) unexplained size equals: 2.
	self assert: (self compare: thai answers: #( '5 8' '5 8' '8' '8' )) unexplained size equals: 1
]

{ #category : 'tests' }
UnicodeDictionaryComparisonTest >> testDifferenceSignalsAnError [

	self
		should: [ (self compare: #( 16rE44 16rE17 16rE22 16rE44 16rE17 16rE22 ) answers: #( '7' '7' '4 7' '4 7' )) check ]
		raise: Error
		whoseDescriptionIncludes: 'words at 4, only here'
		description: 'A difference in a Thai run'.
	self
		should: [ UnicodeDictionaryComparison new check ]
		raise: Error
		whoseDescriptionIncludes: 'Nothing was compared'
		description: 'A comparison without texts'
]

{ #category : 'tests' }
UnicodeDictionaryComparisonTest >> testExplanationNeedsBothAnswers [
	"A difference beside an ideograph is explained only when ICU4J without its dictionary agrees with this project."

	self assert: (self compare: #( 16r65E5 16r672C 16r8A9E ) answers: #( '4' '4' '2 3 4' '2 3 4' )) unexplained size equals: 2
]

{ #category : 'tests' }
UnicodeDictionaryComparisonTest >> testFixedTexts [
	"The checksum is that of the texts for which ICU4J gave the answers."

	| questions comparison |
	questions := self questions.
	self assert: (SHA256 new hashMessage: questions) hex equals: '732b441b7d5123e575c07018141f84058304d3b578f97c98cb8b2fbac523652a'.
	comparison := UnicodeDictionaryComparison new.
	comparison compareStream: questions readStream with: self answers readStream.
	self assertEmpty: comparison unexplained.
	self assert: (comparison scores at: #words -> #inside) equals: #( 5402 0 0 ).
	self assert: (comparison scores at: #words -> #edge) equals: #( 888 6 0 ).
	self assert: (comparison scores at: #lines -> #inside) equals: #( 5377 0 0 ).
	self assert: (comparison scores at: #lines -> #edge) equals: #( 368 0 0 )
]

{ #category : 'tests' }
UnicodeDictionaryComparisonTest >> testKoreanRules [
	"ICU does not count Korean syllables among the letters, so it cuts between them and other letters, Thai ones too. UAX #29 has them in ALetter (WB5)."

	| comparison |
	comparison := self compare: #( 16rD55C 16rE01 16rE32 ) answers: #( '2 4' '4' '2 4' '2 4' ).
	self assertEmpty: comparison unexplained.
	self assert: comparison explained size equals: 1.
	comparison := self compare: #( 16r41 16rD55C ) answers: #( '2 3' '3' '2 3' '2 3' ).
	self assertEmpty: comparison unexplained
]

{ #category : 'tests' }
UnicodeDictionaryComparisonTest >> testMissingAnswersFail [

	| lines |
	lines := self answers lines.
	self
		should: [
			UnicodeDictionaryComparison new
				compareStream: self questions readStream
				with: (String lf join: (lines allButLast: 1)) readStream ]
		raise: Error
		whoseDescriptionIncludes: 'fewer answers'
		description: 'A file of answers that is cut short'
]
