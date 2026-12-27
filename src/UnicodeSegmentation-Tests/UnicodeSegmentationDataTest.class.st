"
I check that the packed tables say what the files of the Unicode Character Database say, and that the tables of the automata say what the properties say.
"
Class {
	#name : 'UnicodeSegmentationDataTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Conformance',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Conformance'
}

{ #category : 'running' }
UnicodeSegmentationDataTest >> check: aName path: path pattern: aString [

	| property count |
	property := UnicodeSegmentationData propertyNamed: aName.
	count := 0.
	UnicodeDataFiles directory / path readStreamDo: [ :stream |
			stream contents lines do: [ :line |
					| position value |
					position := line indexOfSubCollection: aString.
					(position > 0 and: [ '0123456789ABCDEF' includes: line first ]) ifTrue: [
							count := count + 1.
							value := ((line allButFirst: position + aString size - 1) copyUpTo: $#) trimBoth asSymbol.
							((line copyUpTo: $;) trimBoth splitOn: '..') do: [ :each |
								self assert: line -> (property at: (Integer readFrom: each base: 16)) equals: line -> value ] ] ] ].
	self assert: count > 0
]

{ #category : 'tests' }
UnicodeSegmentationDataTest >> testAutomataGiveEveryCodePointItsClass [
	"The tables in two steps are those of the properties, for each run of each property. An automaton of another class takes something from elsewhere, and has its own test."

	UnicodeBreakContext allSubclasses
		select: [ :each | each isAbstract not and: [ each automaton isMemberOf: UnicodeBreakAutomaton ] ]
		thenDo: [ :contextClass |
				| properties exceptions |
				properties := UnicodeSegmentationData propertiesNamed: contextClass propertyNames.
				exceptions := contextClass classesOfSingleCharacters.
				properties do: [ :property |
						property lastCodePointsDo: [ :last |
								(last to: (last + 1 min: 16r10FFFF)) do: [ :codePoint |
										self assert: codePoint -> (contextClass automaton classAt: codePoint) equals: codePoint
											->
											(exceptions
												 at: codePoint
												 ifAbsent: [ contextClass classForValues: (properties collect: [ :each | each at: codePoint ]) ]) ] ] ] ]
]

{ #category : 'tests' }
UnicodeSegmentationDataTest >> testDefaultValues [
	"What the files do not list has the default they declare."

	| values |
	values := UnicodeSegmentationData allProperties collect: [ :each | each at: 16r50000 ].
	self assert: values equals: #( Other Other Other XX N Cn None No )
]

{ #category : 'tests' }
UnicodeSegmentationDataTest >> testEveryLineOfTheFiles [
	"Read the files in another way than the generator does: the value of each line is the value of the first and of the last code point it names."

	self
		check: #Grapheme_Cluster_Break path: 'auxiliary/GraphemeBreakProperty.txt' pattern: ' ; ';
		check: #Word_Break path: 'auxiliary/WordBreakProperty.txt' pattern: ' ; ';
		check: #Sentence_Break path: 'auxiliary/SentenceBreakProperty.txt' pattern: ' ; ';
		check: #Line_Break path: 'LineBreak.txt' pattern: ' ; ';
		check: #East_Asian_Width path: 'EastAsianWidth.txt' pattern: ' ; ';
		check: #General_Category path: 'extracted/DerivedGeneralCategory.txt' pattern: ' ; ';
		check: #Indic_Conjunct_Break path: 'DerivedCoreProperties.txt' pattern: '; InCB; '
]

{ #category : 'tests' }
UnicodeSegmentationDataTest >> testExtendedPictographic [

	| property |
	property := UnicodeSegmentationData propertyNamed: #Extended_Pictographic.
	self assert: (property at: 16r1F600) equals: #Yes.
	self assert: (property at: 16rA9) equals: #Yes.
	self assert: (property at: $a codePoint) equals: #No
]

{ #category : 'tests' }
UnicodeSegmentationDataTest >> testGeneratorWritesTheTablesOfTheImage [
	"A change of the files or of the generator asks for a new generation. The bytes are compared before gzip, which does not write the same in every version of Pharo."

	| generator |
	generator := UnicodeSegmentationDataGenerator on: UnicodeDataFiles directory.
	self assert: generator unicodeVersion equals: UnicodeSegmentationData unicodeVersion.
	self
		assert: generator bytes = UnicodeSegmentationData unpackedBytes
		description: 'The tables of the image are not those of the files'
]

{ #category : 'tests' }
UnicodeSegmentationDataTest >> testUnknownProperty [

	self should: [ UnicodeSegmentationData propertyNamed: #Script ] raise: NotFound
]
