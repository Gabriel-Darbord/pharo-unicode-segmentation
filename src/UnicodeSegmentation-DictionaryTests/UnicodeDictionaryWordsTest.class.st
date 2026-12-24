"
I check words that are found in a dictionary, one rule at a time. A test gives the parts that a text must have, and ICU4J 79.1 answers the same parts.
"
Class {
	#name : 'UnicodeDictionaryWordsTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-DictionaryTests-Tests',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeDictionaryWordsTest >> assertParts: strings [
	"The strings, joined together, must be cut into the same strings."

	self assert: (UnicodeDictionaryWords on: (strings inject: '' into: [ :text :each | text , each ])) asArray equals: strings
]

{ #category : 'running' }
UnicodeDictionaryWordsTest >> string: codePoints [

	^ codePoints collect: [ :each | each asCharacter ] as: String
]

{ #category : 'tests' }
UnicodeDictionaryWordsTest >> testCombinationsOfShortWords [
	"The first word has shorter words at its start, and each of them has other words after it."

	self
		assertParts: #( 'ตากลม' );
		assertParts: #( 'ตากลม' 'แรง' );
		assertParts: #( 'มากกว่า' );
		assertParts: #( 'มา' 'ดี' );
		assertParts: #( 'មាន' 'ឯកសារ' )
]

{ #category : 'tests' }
UnicodeDictionaryWordsTest >> testDefaultWordsAreUnchanged [
	"The default rules put a boundary between two letters of these scripts."

	self assert: (UnicodeWords on: 'ไทย') asArray equals: #( 'ไ' 'ท' 'ย' ).
	self assert: (UnicodeWords on: 'ลาว ok') asArray equals: #( 'ล' 'า' 'ว' ' ' 'ok' )
]

{ #category : 'tests' }
UnicodeDictionaryWordsTest >> testDictionariesToUse [
	"A run in a script without a dictionary is one part."

	| text |
	text := 'ภาษาไทย ພາສາລາວ'.
	self
		assert: (UnicodeDictionaryWords on: text dictionaries: { UnicodeThaiDictionary default }) asArray
		equals: #( 'ภาษา' 'ไทย' ' ' 'ພາສາລາວ' ).
	self
		assert: (UnicodeDictionaryWords on: text dictionaries: { UnicodeLaoDictionary default }) asArray
		equals: #( 'ภาษาไทย' ' ' 'ພາສາ' 'ລາວ' ).
	self assert: (UnicodeDictionaryWords on: text dictionaries: #(  )) asArray equals: #( 'ภาษาไทย' ' ' 'ພາສາລາວ' )
]

{ #category : 'tests' }
UnicodeDictionaryWordsTest >> testDigitsAndOtherLettersJoin [
	"The dictionary sees only the characters of its script. The Unicode rules put no boundary between letters and digits."

	self
		assertParts: #( '12ภาษา' 'ไทย' );
		assertParts: #( 'ภาษา' 'ไทย12ภาษา' 'ไทย' );
		assertParts: #( 'ภาษา' 'ไทยabcภาษา' 'ไทย' );
		assertParts: #( 'ภาษา๑๒ไทย' );
		assertParts: #( 'ພາສາ໑໒ລາວ' );
		assertParts: #( 'ខ្មែរ១២ខ្មែរ' );
		assertParts: #( 'ภาษา' 'ไทยພາສາ' 'ລາວភាសាខ្មែរ' 'ងាយ' )
]

{ #category : 'tests' }
UnicodeDictionaryWordsTest >> testEmpty [

	self assertEmpty: (UnicodeDictionaryWords on: '') asArray.
	self assertEmpty: (UnicodeDictionaryWords on: '') boundaries
]

{ #category : 'tests' }
UnicodeDictionaryWordsTest >> testExtentUnderTheCursor [
	"In the middle of a word, at its start and at its end."

	| words |
	words := UnicodeDictionaryWords on: 'ภาษาไทยง่าย'.
	self assert: (words intervalAt: 6) equals: (5 to: 7).
	self assert: (words intervalAt: 5) equals: (5 to: 7).
	self assert: (words intervalAt: 7) equals: (5 to: 7).
	self assert: (words intervalAt: 8) equals: (8 to: 11).
	self assert: (words segmentAt: 11) equals: 'ง่าย'
]

{ #category : 'tests' }
UnicodeDictionaryWordsTest >> testJoinersAndMarks [
	"A joiner or a mark of another script ends the run for the dictionary, and the rules put no boundary there."

	#( 16r2060 16r200D 16r301 ) do: [ :each | self assertParts: { ('ภาษา' , (self string: { each }) , 'ไทย') } ]
]

{ #category : 'tests' }
UnicodeDictionaryWordsTest >> testMarksAtTheStart [
	"The rules put a boundary after marks that have no base. The run for the dictionary starts again there."

	self
		assertParts: {
				(self string: #( 16rE31 )).
				'ไทย'.
				'ไทย' };
		assertParts: {
				(self string: #( 16rE48 16rE48 )).
				'ไทย'.
				'ไทย' }
]

{ #category : 'tests' }
UnicodeDictionaryWordsTest >> testMarksStayWithTheWord [

	self
		assertParts: {
				('ไทย' , (self string: #( 16rE48 16rE48 ))).
				'ไทย' };
		assertParts: {
				'ភា'.
				'សា'.
				('ខ្មែរ' , (self string: #( 16r17D2 ))).
				'ងាយ' }
]

{ #category : 'tests' }
UnicodeDictionaryWordsTest >> testOriginalIndices [
	"A character outside of the Basic Multilingual Plane counts as one."

	| gothic text words |
	gothic := self string: #( 16r10330 ).
	text := gothic , 'ภาษาไทย' , gothic.
	words := UnicodeDictionaryWords on: text.
	self assert: words boundaries equals: #( 1 6 10 ).
	self assert: words asArray equals: {
			(gothic , 'ภาษา').
			('ไทย' , gothic) }
]

{ #category : 'tests' }
UnicodeDictionaryWordsTest >> testPunctuationAndSpaces [

	self
		assertParts: #( 'ไทย' '(' 'ไทย' ')' ' ' 'ไทย' );
		assertParts: #( 'ภาษา' 'ไทย' '!' 'ภาษา' 'ไทย' );
		assertParts: #( 'ภาษา' 'ไทย' '฿' 'ภาษา' 'ไทย' );
		assertParts: #( 'ភាសាខ្មែរ' '។' 'ភាសាខ្មែរ' );
		assertParts: {
				'ภาษา'.
				(self string: #( 16rA0 )).
				'ไทย' };
		assertParts: {
				'ภาษา'.
				(self string: #( 16r200B )).
				'ไทย' };
		assertParts: {
				'ภาษา'.
				'ไทย'.
				(self string: #( 16r1F600 )).
				'ภาษา'.
				'ไทย' }
]

{ #category : 'tests' }
UnicodeDictionaryWordsTest >> testSuffixes [
	"Thai keeps MAIYAMOK and PAIYANNOI with the word before them, and each only once. The sign of Lao and that of Khmer are words."

	self
		assertParts: #( 'ไทยๆ' 'ไทย' );
		assertParts: #( 'ไทยฯ' 'ไทย' );
		assertParts: #( 'ไทยฯๆ' 'ไทย' );
		assertParts: #( 'ไทยๆ' 'ๆ' 'ไทย' );
		assertParts: #( 'ไทยๆ' 'ฯ' 'ไทย' );
		assertParts: #( 'เร็วๆ' 'นี้' );
		assertParts: #( 'ພາ' 'ສາ' 'ລາວ' 'ໆ' );
		assertParts: #( 'ភា' 'សា' 'ខ្មែរ' 'ៗ' 'ភាសាខ្មែរ' )
]

{ #category : 'tests' }
UnicodeDictionaryWordsTest >> testUnknownWords [
	"Characters that begin no word stay together, up to the next word."

	self
		assertParts: #( 'ไทย' 'ฟฟฟฟ' 'ไทย' );
		assertParts: #( 'กขฃค' );
		assertParts: #( 'ກ' 'ຂ' 'ຄງ' );
		assertParts: #( 'ក' 'ខ' 'គ' 'ឃង' )
]

{ #category : 'tests' }
UnicodeDictionaryWordsTest >> testWords [

	self assert: (UnicodeDictionaryWords on: 'ภาษาไทย ง่าย!') words equals: #( 'ภาษา' 'ไทย' 'ง่าย' ).
	self assert: (UnicodeDictionaryWords on: 'ພາສາລາວງ່າຍ') words equals: #( 'ພາສາ' 'ລາວ' 'ງ່າຍ' ).
	self assert: (UnicodeDictionaryWords on: 'ភាសាខ្មែរងាយ។') words equals: #( 'ភាសាខ្មែរ' 'ងាយ' )
]
