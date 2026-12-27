"
I test the normalization forms on short strings: what each form does, where each character of the answer comes from, and that a long run of marks is not slow.
"
Class {
	#name : 'UnicodeNormalizationTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeNormalizationTest >> assert: codePoints in: aForm are: expected [

	self assert: (aForm normalize: (self string: codePoints)) equals: (self string: expected)
]

{ #category : 'running' }
UnicodeNormalizationTest >> string: codePoints [

	^ codePoints collect: [ :each | Character value: each ] as: String
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testAMarkCanStandInTheWay [
	"A mark of the same class, or a letter, stops the composition. A mark of a lower class does not."

	self assert: #( 16r65 16r30E 16r301 ) in: UnicodeNormalizationForm nfc are: #( 16r65 16r30E 16r301 ).
	self assert: #( 16r65 16r62 16r301 ) in: UnicodeNormalizationForm nfc are: #( 16r65 16r62 16r301 ).
	self assert: #( 16r65 16r316 16r301 ) in: UnicodeNormalizationForm nfc are: #( 16rE9 16r316 )
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testANormalizedStringIsNotCopied [
	"This is the case of most texts. The strings are an empty one, English, French, Vietnamese, Japanese and Korean, then Bengali and a q with an accent. The last two have a character that can join another one, so the quick check does not know them."

	| ascii french vietnamese japanese korean bengali accented |
	ascii := 'hello'.
	french := self string: #( 16rE9 16r74 16rE9 ).
	vietnamese := self string: #( 16r56 16r69 16r1EC7 16r74 ).
	japanese := self string: #( 16r65E5 16r672C 16r8A9E ).
	korean := self string: #( 16rD55C 16rAD6D 16rC5B4 ).
	bengali := self string: #( 16r9AC 16r9BE 16r982 16r9B2 16r9BE ).
	accented := self string: #( 16r71 16r301 ).
	{
		''.
		ascii.
		french.
		vietnamese.
		japanese.
		korean.
		bengali.
		accented } do: [ :string | self assert: (UnicodeNormalizationForm nfc normalize: string) identicalTo: string ].
	{
		''.
		ascii.
		japanese.
		bengali.
		accented } do: [ :string | self assert: (UnicodeNormalizationForm nfd normalize: string) identicalTo: string ]
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testByteStringWhenItIsEnough [

	self assert: (UnicodeNormalizationForm nfc normalize: (self string: #( 16r65 16r301 ))) class equals: ByteString.
	self assert: (UnicodeNormalizationForm nfd normalize: (self string: #( 16rE9 ))) class equals: WideString
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testCombiningClass [

	| tables |
	tables := UnicodeNormalizationTables default.
	self assert: (tables combiningClassOf: 16r301) equals: 230.
	self assert: (tables combiningClassOf: 16r94D) equals: 9.
	self assert: (tables combiningClassOf: $a codePoint) equals: 0.
	self assert: (tables combiningClassOf: 16r10FFFF) equals: 0
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testExcludedCompositionStaysApart [
	"A letter of Devanagari that Unicode excludes from composition, and the sign of the angstrom, which is a letter with a ring."

	self assert: #( 16r958 ) in: UnicodeNormalizationForm nfc are: #( 16r915 16r93C ).
	self assert: #( 16r212B ) in: UnicodeNormalizationForm nfc are: #( 16rC5 )
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testFourForms [
	"A ligature, then a letter with two marks in one character."

	| source |
	source := #( 16rFB01 16r1E69 ).
	self assert: source in: UnicodeNormalizationForm nfc are: source.
	self assert: source in: UnicodeNormalizationForm nfd are: #( 16rFB01 16r73 16r323 16r307 ).
	self assert: source in: UnicodeNormalizationForm nfkc are: #( 16r66 16r69 16r1E69 ).
	self assert: source in: UnicodeNormalizationForm nfkd are: #( 16r66 16r69 16r73 16r323 16r307 )
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testKorean [
	"U+11A7 comes just before the last consonants, and is none of them."

	self assert: #( 16rD55C ) in: UnicodeNormalizationForm nfd are: #( 16r1112 16r1161 16r11AB ).
	self assert: #( 16r1112 16r1161 16r11AB ) in: UnicodeNormalizationForm nfc are: #( 16rD55C ).
	self assert: #( 16rD558 16r11AB ) in: UnicodeNormalizationForm nfc are: #( 16rD55C ).
	self assert: #( 16rD558 16r11A7 ) in: UnicodeNormalizationForm nfc are: #( 16rD558 16r11A7 )
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testManyMarksAreNotSlow [
	"A sort that puts each mark in its place one by one takes a time that grows with the square of their number. The time limit of the test stops it on this string."

	| marks |
	marks := String
		         new: 400000
		         streamContents: [ :stream | 200000 timesRepeat: [ stream nextPutAll: (self string: #( 16r301 16r323 )) ] ].
	self
		assert: (UnicodeNormalizationForm nfd normalize: marks)
		equals:
		(WideString new: 200000 withAll: (Character value: 16r323)) , (WideString new: 200000 withAll: (Character value: 16r301))
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testMarksAreOrdered [
	"The dot below, of class 220, comes before the dot above, of class 230. Two marks of one class keep their order."

	self assert: #( 16r71 16r307 16r323 ) in: UnicodeNormalizationForm nfd are: #( 16r71 16r323 16r307 ).
	self assert: #( 16r71 16r307 16r301 ) in: UnicodeNormalizationForm nfd are: #( 16r71 16r307 16r301 ).
	self assert: #( 16r307 16r323 ) in: UnicodeNormalizationForm nfd are: #( 16r323 16r307 )
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testOrigins [
	"The first e and its mark become one character, and the marks after the q change places."

	| string origins |
	string := self string: #( 16r65 16r301 16r71 16r307 16r323 16rE9 ).
	self
		assert: (UnicodeNormalizationForm nfd normalize: string originsIn: [ :indices | origins := indices asArray ])
		equals: (self string: #( 16r65 16r301 16r71 16r323 16r307 16r65 16r301 )).
	self assert: origins equals: #( 1 2 3 5 4 6 6 ).
	UnicodeNormalizationForm nfc normalize: string originsIn: [ :indices | origins := indices asArray ].
	self assert: origins equals: #( 1 3 5 4 6 )
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testOriginsOfANormalizedString [

	UnicodeNormalizationForm nfc normalize: 'abc' originsIn: [ :indices | self assert: indices asArray equals: #( 1 2 3 ) ]
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testQuickCheck [
	"The answer is nil when the string must be normalized to know."

	self assert: (UnicodeNormalizationForm nfc quickCheck: (self string: #( 16rE9 ))).
	self deny: (UnicodeNormalizationForm nfd quickCheck: (self string: #( 16rE9 ))).
	self assert: (UnicodeNormalizationForm nfc quickCheck: (self string: #( 16r71 16r301 ))) isNil.
	self assert: (UnicodeNormalizationForm nfc isNormalized: (self string: #( 16r71 16r301 ))).
	self deny: (UnicodeNormalizationForm nfc isNormalized: (self string: #( 16r65 16r301 )))
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testQuickCheckReadsAfterACharacterThatCanJoin [
	"The accent on the q can join, so the answer is not true. But what comes later can still make it false: the sign of the angstrom, which NFC never has, or a mark of a lower class."

	| nfc |
	nfc := UnicodeNormalizationForm nfc.
	self assert: (nfc quickCheck: (self string: #( 16r71 16r301 16r212B ))) equals: false.
	self assert: (nfc quickCheck: (self string: #( 16r71 16r301 16r316 ))) equals: false.
	self assert: (nfc quickCheck: (self string: #( 16r71 16r301 16r71 ))) isNil
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testResetMakesTheTablesAgain [

	| form tables |
	form := UnicodeNormalizationForm nfc.
	tables := UnicodeNormalizationTables default.
	UnicodeNormalizationForm reset.
	self deny: UnicodeNormalizationForm nfc identicalTo: form.
	self deny: UnicodeNormalizationTables default identicalTo: tables
]

{ #category : 'tests' }
UnicodeNormalizationTest >> testTheArgumentDoesNotChange [

	| string |
	string := self string: #( 16r65 16r301 ).
	self assert: (UnicodeNormalizationForm nfc normalize: string) equals: (self string: #( 16rE9 )).
	self assert: string equals: (self string: #( 16r65 16r301 ))
]
