"
I check where a line of Thai, Lao, Khmer and Burmese text can end, one rule at a time, and how such a text is wrapped. A test gives the parts that a text must have, and ICU4J 79.1 answers the same parts.
"
Class {
	#name : 'UnicodeDictionaryLinesTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-DictionaryTests-Tests',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeDictionaryLinesTest >> assertParts: strings [
	"The strings, joined together, must be cut into the same strings."

	self assert: (UnicodeDictionaryLines on: (strings inject: '' into: [ :text :each | text , each ])) asArray equals: strings
]

{ #category : 'running' }
UnicodeDictionaryLinesTest >> string: codePoints [

	^ codePoints collect: [ :each | each asCharacter ] as: String
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testBreaksBetweenWords [

	self
		assertParts: #( 'ภาษา' 'ไทย' 'ง่าย ' 'ok' );
		assertParts: #( 'ພາສາ' 'ລາວ' 'ງ່າຍ' );
		assertParts: #( 'ភាសាខ្មែរ' 'ងាយ' )
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testBurmese [

	self
		assertParts: #( 'မြန်မာ' 'စာ ' 'ok' );
		assertParts: #( 'မြန်မာ' 'စာ။ ' 'မြန်မာ' );
		assertParts: #( 'မြန်မာ' 'စာabcမြန်မာ' 'စာ' ).
	self assert: (self wrap: 'မြန်မာစာ ok' to: 7) equals: #( 'မြန်မာ' 'စာ ok' )
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testDefaultLinesAreUnchanged [
	"Without a dictionary the text is one word, which is cut anywhere when it is too wide."

	self assert: (UnicodeLines on: 'ภาษาไทย ok') asArray equals: #( 'ภาษาไทย ' 'ok' ).
	self assert: ((UnicodeLines on: 'ภาษาไทยง่าย') wrapTo: 9 measuredBy: [ :text | text size ]) equals: #( 'ภาษาไทยง่' 'าย' )
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testEmoji [

	self
		assertParts: {
				'ภาษา'.
				'ไทย'.
				(self string: #( 16r1F600 )).
				'ภาษา'.
				'ไทย' };
		assertParts: {
				'ภาษา'.
				'ไทย'.
				(self string: #( 16r1F468 16r200D 16r1F469 )).
				'ไทย' }
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testEveryQuestionWithLineRules [
	"One index at a time, in both directions, and at once."

	| lines text |
	text := '「やっぱり……」ภาษาไทย
100％'.
	#( strict normal loose ) do: [ :style |
			| breaks |
			lines := UnicodeDictionaryLines on: text locale: 'ja' style: style.
			breaks := lines boundaries allButFirst.
			self
				assertCollection: lines allowedBreaks , lines mandatoryBreaks hasSameElements: breaks;
				assert: lines mandatoryBreaks size equals: 2;
				assert: ((2 to: text size + 1) select: [ :index | lines isBreak: index ]) equals: breaks;
				assert: ((1 to: text size) collect: [ :index | lines nextBoundaryAfter: index ] as: Set) equals: breaks asSet;
				assert: ((2 to: text size + 1) collect: [ :index | lines previousBoundaryBefore: index ] as: Set)
				equals: lines boundaries allButLast asSet ]
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testHardBreaks [
	"A line end is a mandatory break, and the break of a dictionary is an allowed one."

	| lines |
	self assertParts: {
			'ภาษา'.
			('ไทย' , String lf).
			'ภาษา'.
			'ไทย' }.
	lines := UnicodeDictionaryLines on: 'ภาษาไทย' , String crlf , 'ไทยง่าย'.
	self assert: lines boundaries equals: #( 1 5 10 13 17 ).
	self assert: lines allowedBreaks equals: #( 5 13 ).
	self assert: lines mandatoryBreaks equals: #( 10 17 ).
	self assert: (lines isAllowedBreak: 5).
	self assert: (lines isMandatoryBreak: 10).
	self deny: (lines isBreak: 8)
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testLineRules [
	"The dictionary and the rules of a locale work together, and do not change each other."

	| text |
	text := 'やっ……ภาษาไทย'.
	self
		assert: (UnicodeDictionaryLines on: text locale: 'ja' style: #strict) asArray equals: #( 'やっ……' 'ภาษา' 'ไทย' );
		assert: (UnicodeDictionaryLines on: text locale: 'ja' style: #normal) asArray equals: #( 'や' 'っ……' 'ภาษา' 'ไทย' );
		assert: (UnicodeDictionaryLines on: text locale: 'ja' style: #loose) asArray equals: #( 'や' 'っ…' '…' 'ภาษา' 'ไทย' );
		assert: (UnicodeLines on: text locale: 'ja' style: #loose) asArray equals: #( 'や' 'っ…' '…' 'ภาษาไทย' );
		assert: (UnicodeDictionaryLines on: text) asArray equals: #( 'やっ……' 'ภาษา' 'ไทย' )
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testLineRulesWithChosenDictionaries [

	| lines rules |
	rules := UnicodeLineRules locale: 'ja' style: #loose.
	lines := UnicodeDictionaryLines on: 'やっ' , 'ภาษาไทย' , 'ພາສາລາວ' dictionaries: { UnicodeLaoDictionary default } rules: rules.
	self assert: lines asArray equals: #( 'や' 'っ' 'ภาษาไทยພາສາ' 'ລາວ' ).
	self assert: lines rules identicalTo: rules.
	self assert: (lines wrapTo: 6 measuredBy: [ :text | text size ]) equals: #( 'やっ' 'ภาษาไท' 'ยພາສາ' 'ລາວ' )
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testMarksAtTheStart [
	"No boundary of the rules stands after the first mark here, as in the words."

	self assertParts: {
			((self string: #( 16rE31 )) , 'ไทย').
			'ไทย' }
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testMixedScripts [
	"A word end is not enough for a break: the rules allow none next to a letter or a digit."

	self
		assertParts: #( 'ภาษา' 'ไทยabcภาษา' 'ไทย' );
		assertParts: #( 'ภาษา' 'ไทย12ภาษา' 'ไทย' );
		assertParts: #( 'ภาษา' 'ไทยພາສາ' 'ລາວភាសាខ្មែរ' 'ងាយ' )
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testNoBreakCharacters [
	"A no-break space, a word joiner and a joiner between two words."

	#( 16rA0 16r2060 16r200D ) do: [ :each | self assertParts: { ('ภาษา' , (self string: { each }) , 'ไทย') } ]
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testPunctuation [

	self
		assertParts: #( 'ไทย(ไทย) ' 'ไทย' );
		assertParts: #( 'ภาษา' 'ไทย!' 'ภาษา' 'ไทย' );
		assertParts: #( 'ภาษา' 'ไทย,ภาษา' 'ไทย' );
		assertParts: #( 'ภาษา' 'ไทย฿ภาษา' 'ไทย' );
		assertParts: #( 'ภาษา' 'ไทย-' 'ภาษา' 'ไทย' );
		assertParts: #( 'ภาษา' 'ไทย“ภาษา' 'ไทย”ภาษา' 'ไทย' );
		assertParts: #( 'ភាសាខ្មែរ។' 'ភាសាខ្មែរ' )
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testWrap [

	self assert: (self wrap: 'ภาษาไทยง่าย ok' to: 8) equals: #( 'ภาษาไทย' 'ง่าย ok' ).
	self assert: (self wrap: 'ພາສາລາວງ່າຍ' to: 8) equals: #( 'ພາສາລາວ' 'ງ່າຍ' ).
	self assert: (self wrap: 'ភាសាខ្មែរងាយ' to: 10) equals: #( 'ភាសាខ្មែរ' 'ងាយ' ).
	self assert: (self wrap: 'ภาษาไทย' , String lf , 'ง่าย' to: 20) equals: #( 'ภาษาไทย' 'ง่าย' )
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testWrapNeverCutsAGrapheme [
	"SARA AM starts no word, and it is one grapheme with the consonant before it. A break of a dictionary inside of a grapheme is not used."

	| text lines graphemes |
	text := 'น้ำไทยน้ำดำน้ำ'.
	graphemes := (UnicodeGraphemes on: text) boundaries.
	1 to: text size do: [ :width |
			| index |
			lines := self wrap: text to: width.
			self assert: (lines inject: '' into: [ :all :each | all , each ]) equals: text.
			index := 1.
			lines do: [ :each |
					self assert: (graphemes includes: index).
					index := index + each size ] ]
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testWrapOverwideWord [
	"The word that is wider than a line is cut between graphemes, and the others stay whole."

	self assert: (self wrap: 'ไทยภาษาไทย' to: 3) equals: #( 'ไทย' 'ภาษ' 'า' 'ไทย' ).
	self assert: (self wrap: 'ดีประเทศดี' to: 4) equals: #( 'ดี' 'ประเ' 'ทศดี' )
]

{ #category : 'tests' }
UnicodeDictionaryLinesTest >> testZeroWidthSpace [
	"A writer can put it between two words, where no dictionary finds the end."

	self assertParts: {
			('ภาษา' , (self string: #( 16r200B ))).
			'ไทย' }
]

{ #category : 'running' }
UnicodeDictionaryLinesTest >> wrap: aString to: aWidth [

	^ (UnicodeDictionaryLines on: aString) wrapTo: aWidth measuredBy: [ :text | text size ]
]
