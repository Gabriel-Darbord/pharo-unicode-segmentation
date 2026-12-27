"
I run the official file `NormalizationTest.txt` for the four normalization forms, with its rule for the characters that it does not name. I also check that the packed tables are those of the files.

cases: for each line of the file its five strings: the source, then the source in NFC, NFD, NFKC and NFKD.
"
Class {
	#name : 'UnicodeNormalizationFileTest',
	#superclass : 'TestCase',
	#instVars : [
		'cases'
	],
	#category : 'UnicodeSegmentation-Tests-Conformance',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Conformance'
}

{ #category : 'running' }
UnicodeNormalizationFileTest >> assertAll: strings have: anArray [
	"anArray has what each string must be in the four forms, in the order of the message `forms`."

	self forms with: anArray do: [ :form :expected | strings do: [ :each | self assert: (form normalize: each) equals: expected ] ]
]

{ #category : 'running' }
UnicodeNormalizationFileTest >> dataLinesOf: aFileName [
	"Answer the lines that are not empty and not only a comment."

	^ UnicodeDataFiles directory / aFileName readStreamDo: [ :stream |
		  stream contents lines reject: [ :line | line isEmpty or: [ line first = $# ] ] ]
]

{ #category : 'accessing' }
UnicodeNormalizationFileTest >> defaultTimeLimit [
	"The tests go through all the characters of Unicode, and a machine that runs them can be slow."

	^ 2 minutes
]

{ #category : 'running' }
UnicodeNormalizationFileTest >> forms [

	^ {
		  UnicodeNormalizationForm nfc.
		  UnicodeNormalizationForm nfd.
		  UnicodeNormalizationForm nfkc.
		  UnicodeNormalizationForm nfkd }
]

{ #category : 'running' }
UnicodeNormalizationFileTest >> setUp [

	super setUp.
	cases := (self dataLinesOf: 'NormalizationTest.txt')
		         reject: [ :line | line first = $@ ]
		         thenCollect: [ :line | ((line splitOn: $;) first: 5) collect: [ :field | self stringFrom: field ] ]
]

{ #category : 'running' }
UnicodeNormalizationFileTest >> stringFrom: aField [
	"The code points are in hexadecimal, with spaces between them."

	^ aField substrings collect: [ :each | Character value: (Integer readFrom: each base: 16) ] as: String
]

{ #category : 'tests' }
UnicodeNormalizationFileTest >> testEveryLine [
	"The five strings of a line are the source, NFC, NFD, NFKC and NFKD. The head of the file says which must be equal. The number of lines is written here, so that a file that is cut short fails."

	self assert: cases size equals: 20171.
	cases do: [ :case |
			self assertAll: (case first: 3) have: case allButFirst.
			self assertAll: (case last: 2) have: {
					case fourth.
					case fifth.
					case fourth.
					case fifth } ]
]

{ #category : 'tests' }
UnicodeNormalizationFileTest >> testExcludedCharactersAreInNoNormalizedString [

	self forms do: [ :form |
			0 to: 16r10FFFF do: [ :codePoint |
					| string |
					string := (Character value: codePoint) asString.
					self assert: (form excludes: codePoint) = ((form normalize: string) ~= string) description: [ codePoint printStringHex ] ] ]
]

{ #category : 'tests' }
UnicodeNormalizationFileTest >> testGeneratorWritesTheTablesOfTheImage [
	"The bytes are compared before gzip, which does not write the same in every version of Pharo."

	| generator |
	generator := UnicodeNormalizationDataGenerator on: UnicodeDataFiles directory.
	self assert: generator unicodeVersion equals: UnicodeNormalizationData unicodeVersion.
	self assert: UnicodeNormalizationData unicodeVersion equals: UnicodeSegmentationData unicodeVersion.
	self
		assert: generator bytes = UnicodeNormalizationData unpackedBytes
		description: 'The tables of the image are not those of the files'
]

{ #category : 'tests' }
UnicodeNormalizationFileTest >> testOtherCharactersDoNotChange [
	"The second part of the file has all the characters that a form changes, and no other one."

	| lines named |
	lines := self dataLinesOf: 'NormalizationTest.txt'.
	lines := lines copyAfter: (lines detect: [ :line | line beginsWith: '@Part1' ]).
	named := (lines first: (lines findFirst: [ :line | line first = $@ ]) - 1)
		         collect: [ :line | Integer readFrom: (line copyUpTo: $;) base: 16 ]
		         as: Set.
	0 to: 16r10FFFF do: [ :codePoint |
			(named includes: codePoint) ifFalse: [
					| string |
					string := (Character value: codePoint) asString.
					self forms do: [ :form |
						self assert: (form normalize: string originsIn: [ :origins |  ]) = string description: [ codePoint printStringHex ] ] ] ]
]

{ #category : 'tests' }
UnicodeNormalizationFileTest >> testQuickCheckAgreesWithTheForms [
	"A quick answer is right, and a form never rejects its own strings. A string with a character that the form excludes is always rejected, wherever this character is."

	cases do: [ :case |
			self forms with: case allButFirst do: [ :form :normalized |
					self assert: ((form quickCheck: normalized) ifNil: [ true ]).
					self assert: (form isNormalized: normalized).
					self assert: (form normalize: normalized) identicalTo: normalized.
					self assert: (form isNormalized: case first) equals: case first = normalized.
					(case first anySatisfy: [ :each | form excludes: each codePoint ]) ifTrue: [
						self assert: (form quickCheck: case first) equals: false ] ] ]
]
