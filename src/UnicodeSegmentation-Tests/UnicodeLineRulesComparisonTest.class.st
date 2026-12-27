"
I compare fixed texts with the answers of ICU4J 79.1 in `data/icu4j-79.1`, for every set of line rules, and fixed paragraphs with the lines that a simple program finds. No Java is needed for that. `scripts/compare/icu4j/lines-with-pharo.sh` checks these files, and compares many more texts.

I also check that the comparison finds what is wrong: a wrong rule for a small Kana, a mandatory break that is missing, and an index that counts an emoji twice.
"
Class {
	#name : 'UnicodeLineRulesComparisonTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeLineRulesComparisonTest >> answersIn: aName [

	^ (UnicodeDataFiles repositoryDirectory / 'data' / 'icu4j-79.1' / aName) contents
]

{ #category : 'running' }
UnicodeLineRulesComparisonTest >> defaultTimeLimit [

	^ 1 minute
]

{ #category : 'running' }
UnicodeLineRulesComparisonTest >> differencesIn: aString answers: lines with: someRules [
	"Answer the differences for one text in the style normal of Japanese, when someRules takes the place of its rules."

	| comparison |
	comparison := UnicodeLineRulesComparison new.
	comparison replaceSettings: { ('ja@lb=normal' -> someRules) }.
	comparison compareStream: (self questionsOf: comparison for: { aString }) readStream with: lines readStream.
	^ comparison differences size
]

{ #category : 'running' }
UnicodeLineRulesComparisonTest >> normalRules [

	^ UnicodeLineRules locale: 'ja' style: #normal
]

{ #category : 'running' }
UnicodeLineRulesComparisonTest >> questionsOf: aComparison for: texts [
	"Answer the questions as they are written for the program."

	^ String streamContents: [ :stream | aComparison write: texts on: stream ]
]

{ #category : 'tests' }
UnicodeLineRulesComparisonTest >> testFixedParagraphs [

	| comparison questions |
	comparison := UnicodeLineWrapComparison new.
	questions := self questionsOf: comparison for: (comparison questions: 60).
	self assert: (SHA256 new hashMessage: questions) hex equals: 'a11781f2274cdc2e06fa980a3afb35241c28ad84039e8f9f4dc6b559d9b13012'.
	comparison compareStream: questions readStream with: (self answersIn: 'line-wraps.txt') readStream.
	self assertEmpty: comparison differences.
	self assert: comparison answers equals: 480
]

{ #category : 'tests' }
UnicodeLineRulesComparisonTest >> testFixedTexts [
	"The checksum is that of the texts for which ICU4J gave the answers."

	| comparison questions |
	comparison := UnicodeLineRulesComparison forEachRules.
	self assert: (comparison settings collect: [ :each | each value name ] as: Set) size equals: 6.
	questions := self questionsOf: comparison for: comparison fixedTexts.
	self assert: (SHA256 new hashMessage: questions) hex equals: '43f4dc4f89e0a33b432bdc2b8dcaa42516d5660631ccc05158ad3915255eb189'.
	comparison compareStream: questions readStream with: (self answersIn: 'line-rules.txt') readStream.
	self assertEmpty: comparison differences.
	self assert: comparison answers equals: 17022
]

{ #category : 'tests' }
UnicodeLineRulesComparisonTest >> testIndexShiftedAfterAnEmojiIsFound [
	"An emoji has two units in UTF-16, and one character here. Answers that were not converted must fail, for the breaks and for the lines."

	| text wraps |
	text := (String with: 16r1F600 asCharacter) , 'やっ'.
	self assert: (self differencesIn: text answers: '2 3 4!' with: self normalRules) equals: 0.
	self assert: (self differencesIn: text answers: '3 4 5!' with: self normalRules) equals: 1.
	wraps := [ :starts |
		         | comparison |
		         comparison := UnicodeLineWrapComparison new.
		         comparison compareStream: 'ja@lb=normal 4 1F600 3084 3063' readStream with: starts readStream.
		         comparison differences size ].
	self assert: (wraps value: '3 4') equals: 0.
	self assert: (wraps value: '4 5') equals: 1
]

{ #category : 'tests' }
UnicodeLineRulesComparisonTest >> testMissingMandatoryBreakIsFound [
	"Give the line feed the class of a space: there is still a break after it, but an allowed one."

	| wrong rules text |
	wrong := UnicodeChineseJapaneseNormalLineContext newAnonymousSubclass.
	wrong class compile: 'classesOfSingleCharacters
	^ super classesOfSingleCharacters
		at: 16rA put: (UnicodeBreakClass named: #SP);
		yourself'.
	rules := self normalRules.
	rules instVarNamed: #contextClass put: wrong.
	text := '中' , String lf , '中'.
	self assert: (self differencesIn: text answers: '3! 4!' with: self normalRules) equals: 0.
	self assert: (UnicodeLines on: text rules: rules) allowedBreaks equals: #( 3 ).
	self assert: (self differencesIn: text answers: '3! 4!' with: rules) equals: 1
]

{ #category : 'tests' }
UnicodeLineRulesComparisonTest >> testNothingCompared [

	self
		should: [ UnicodeLineRulesComparison new check ]
		raise: Error
		whoseDescriptionIncludes: 'Nothing was compared'
		description: 'A comparison without texts'
]

{ #category : 'tests' }
UnicodeLineRulesComparisonTest >> testPageHasTheTable [
	"The page about these rules shows the shortest texts, as the rules cut them now."

	| page |
	page := (UnicodeDataFiles repositoryDirectory / 'docs' / 'line-rules.md') contents.
	UnicodeLineRulesComparison forEachRules tableOfWitnesses linesDo: [ :line |
		self assert: (page includesSubstring: line) description: line ]
]

{ #category : 'tests' }
UnicodeLineRulesComparisonTest >> testWrongSmallKanaIsFound [
	"Give U+3063 the class that it has in the style strict. The answers of ICU4J in the repository find it."

	| wrong rules comparison |
	wrong := UnicodeChineseJapaneseNormalLineContext newAnonymousSubclass.
	wrong class compile: 'classesOfSingleCharacters
	^ super classesOfSingleCharacters
		at: 16r3063 put: (UnicodeBreakClass named: #NS traits: #( EastAsian ));
		yourself'.
	rules := self normalRules.
	rules instVarNamed: #contextClass put: wrong.
	self assert: (self differencesIn: 'やっ' answers: '2 3!' with: self normalRules) equals: 0.
	self assert: (self differencesIn: 'やっ' answers: '2 3!' with: rules) equals: 1.
	comparison := UnicodeLineRulesComparison forEachRules.
	comparison replaceSettings: (comparison settings collect: [ :each |
				 each key = 'ja@lb=normal'
					 ifTrue: [ each key -> rules ]
					 ifFalse: [ each ] ]).
	comparison
		compareStream: (self questionsOf: comparison for: comparison fixedTexts) readStream
		with: (self answersIn: 'line-rules.txt') readStream.
	self denyEmpty: comparison differences.
	comparison differences do: [ :each | self assert: (each beginsWith: 'ja@lb=normal') ].
	self
		should: [ comparison check ]
		raise: Error
		whoseDescriptionIncludes: 'are not the same'
		description: 'A wrong rule for a small Kana'
]
