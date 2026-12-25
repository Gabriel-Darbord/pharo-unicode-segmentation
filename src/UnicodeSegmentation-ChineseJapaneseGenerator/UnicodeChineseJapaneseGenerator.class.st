"
I read the words of Chinese and Japanese from the file `cjdict.txt` of ICU, and what the dictionary needs to know about characters from the Unicode Character Database. I write the packed tables of `UnicodeChineseJapaneseDictionary` and of `UnicodeChineseJapaneseCharacters`. This makes them again:

```smalltalk
(UnicodeChineseJapaneseGenerator
	on: 'data/icu-79.1' asFileReference
	unicode: 'data/18.0.0' asFileReference) generate
```

From the database I read the scripts, the properties Word_Break and Line_Break, and the decompositions and combining classes in `UnicodeData.txt`.
"
Class {
	#name : 'UnicodeChineseJapaneseGenerator',
	#superclass : 'UnicodeDictionaryGenerator',
	#instVars : [
		'unicodeDirectory'
	],
	#category : 'UnicodeSegmentation-ChineseJapaneseGenerator',
	#package : 'UnicodeSegmentation-ChineseJapaneseGenerator'
}

{ #category : 'instance creation' }
UnicodeChineseJapaneseGenerator class >> on: aFileReference unicode: unicodeDirectory [
	"The first directory has the file of ICU, and the second one the files of one version of Unicode."

	^ (self on: aFileReference) setUnicodeDirectory: unicodeDirectory
]

{ #category : 'accessing' }
UnicodeChineseJapaneseGenerator >> bytesFor: aDictionaryClass [
	"Answer the table before it is compressed. It depends only on the file."

	^ (UnicodeWordCostsBuilder words: (self costsFor: aDictionaryClass)) bytes
]

{ #category : 'accessing' }
UnicodeChineseJapaneseGenerator >> characterBytes [
	"Answer what UnicodeChineseJapaneseCharacters reads. It depends only on the files."

	| property database |
	property := self characterProperty.
	database := self readDatabase.
	^ ByteArray streamContents: [ :stream |
			  property writeOn: stream.
			  database keys asArray sort do: [ :codePoint |
					  (#( Ideographic Katakana LongVowel VoicedMark ) includes: (property at: codePoint)) ifTrue: [
							  | result |
							  result := self composed: (self decomposed: codePoint in: database) in: database.
							  result = { codePoint } ifFalse: [
									  stream nextPut: result size + 1.
									  { codePoint } , result do: [ :each | property writeInteger: each on: stream ] ] ] ].
			  (self compositionsIn: database) do: [ :each |
					  stream nextPut: 128 + 3.
					  each do: [ :codePoint | property writeInteger: codePoint on: stream ] ] ]
]

{ #category : 'reading' }
UnicodeChineseJapaneseGenerator >> characterProperty [
	"Answer the value of UnicodeChineseJapaneseCharacters>>property for each code point."

	| reader properties values |
	reader := UnicodeSegmentationDataGenerator on: unicodeDirectory.
	properties := {
		              (reader readProperty: #Script from: 'Scripts.txt' default: 'Unknown').
		              (reader readProperty: #Word_Break from: 'auxiliary/WordBreakProperty.txt' default: 'Other').
		              (reader readProperty: #Line_Break from: 'LineBreak.txt' default: 'XX') }.
	values := (0 to: 16r10FFFF) collect: [ :codePoint |
			          self
				          kindOf: codePoint
				          script: (properties first at: codePoint)
				          wordBreak: (properties second at: codePoint)
				          lineBreak: (properties third at: codePoint) ].
	^ reader runsNamed: #Chinese_Japanese values: values
]

{ #category : 'reading' }
UnicodeChineseJapaneseGenerator >> codePointsIn: aField [
	"Answer the numbers of a decomposition, without the word in brackets that a compatibility one starts with."

	^ aField substrings reject: [ :each | each beginsWith: '<' ] thenCollect: [ :each | Integer readFrom: each base: 16 ]
]

{ #category : 'normalizing' }
UnicodeChineseJapaneseGenerator >> composed: codePoints in: aDatabase [
	"Put each sound mark back on the letter before it, when the two make one character. The other marks do not come in these decompositions."

	| compositions result |
	compositions := (self compositionsIn: aDatabase) collect: [ :each | each allButLast -> each last ] as: Dictionary.
	result := OrderedCollection new.
	codePoints do: [ :codePoint |
			result addLast: ((result isNotEmpty and: [ self isSoundMark: codePoint ])
					 ifTrue: [
							 compositions at: {
									 result removeLast.
									 codePoint } ]
					 ifFalse: [ codePoint ]) ].
	^ result asArray
]

{ #category : 'normalizing' }
UnicodeChineseJapaneseGenerator >> compositionsIn: aDatabase [
	"Answer an array for each character that is a letter and a sound mark: the letter, the mark, and the character."

	^ Array streamContents: [ :stream |
			  aDatabase keys asArray sort do: [ :codePoint |
					  | decomposition |
					  decomposition := aDatabase at: codePoint.
					  (decomposition size = 2 and: [ self isSoundMark: decomposition last ]) ifTrue: [
							  (#( 16r309B 16r309C ) includes: codePoint) ifFalse: [
									  stream nextPut: {
											  decomposition first.
											  decomposition last.
											  codePoint } ] ] ] ]
]

{ #category : 'reading' }
UnicodeChineseJapaneseGenerator >> costsFor: aDictionaryClass [
	"Answer the cost of each word of the source file, where a line has a word, a tab, and a cost."

	| costs |
	costs := Dictionary new.
	(self wordsFor: aDictionaryClass) do: [ :line |
			| fields |
			fields := line splitOn: Character tab.
			costs at: fields first ifPresent: [ self error: 'Two lines for one word' ].
			costs at: fields first put: fields second asInteger ].
	^ costs
]

{ #category : 'normalizing' }
UnicodeChineseJapaneseGenerator >> decomposed: codePoint in: aDatabase [

	^ aDatabase
		  at: codePoint
		  ifPresent: [ :decomposition | decomposition flatCollect: [ :each | self decomposed: each in: aDatabase ] ]
		  ifAbsent: [ { codePoint } ]
]

{ #category : 'generating' }
UnicodeChineseJapaneseGenerator >> generate [
	"Write the tables into the image."

	self generate: UnicodeChineseJapaneseDictionary.
	self compile: #notices value: self notices in: UnicodeChineseJapaneseDictionary.
	self
		compile: #packed value: (self packed: self characterBytes) in: UnicodeChineseJapaneseCharacters;
		compile: #unicodeVersion
		value: (UnicodeSegmentationDataGenerator on: unicodeDirectory) unicodeVersion
		in: UnicodeChineseJapaneseCharacters.
	UnicodeDictionary reset
]

{ #category : 'private' }
UnicodeChineseJapaneseGenerator >> isSoundMark: codePoint [

	^ codePoint between: 16r3099 and: 16r309A
]

{ #category : 'reading' }
UnicodeChineseJapaneseGenerator >> kindOf: codePoint script: aScript wordBreak: aWordBreak lineBreak: aLineBreak [
	"The scripts at the end have letters that need a dictionary, and ICU has none for them."

	| isKatakana isCommon |
	(#( Han Hiragana ) includes: aScript) ifTrue: [ ^ #Ideographic ].
	aScript = #Katakana ifTrue: [ ^ #Katakana ].
	(#( 16r30FC 16rFF70 ) includes: codePoint) ifTrue: [ ^ #LongVowel ].
	(#( 16rFF9E 16rFF9F ) includes: codePoint) ifTrue: [ ^ #VoicedMark ].
	(codePoint between: 16rAC00 and: 16rD7A3) ifTrue: [ ^ #Hangul ].
	isKatakana := aWordBreak = #Katakana.
	isCommon := #( Common 'Tai_Le' 'New_Tai_Lue' 'Tai_Tham' 'Tai_Viet' Ahom ) includes: aScript.
	(isKatakana or: [ isCommon and: [ aLineBreak = #SA ] ]) ifTrue: [ ^ #Unhandled ].
	^ isCommon
		  ifTrue: [ #Common ]
		  ifFalse: [ #Other ]
]

{ #category : 'reading' }
UnicodeChineseJapaneseGenerator >> notices [
	"Answer the comments at the start of the file: from where the words come, and under which licences."

	^ String cr join: ((directory / UnicodeChineseJapaneseDictionary sourceName readStreamDo: [ :stream |
				    | lines |
				    lines := OrderedCollection new.
				    [ stream peek = $# or: [ stream peek = Character space or: [ stream peek codePoint = 16rFEFF ] ] ] whileTrue: [
					    lines addLast: stream nextLine trimBoth ].
				    lines ]) collect: [ :line | (line copyAfter: $#) trimRight ])
]

{ #category : 'reading' }
UnicodeChineseJapaneseGenerator >> readDatabase [
	"Answer the decomposition of each character that has one, as an array of code points. The sixth field of a line has it."

	| decompositions |
	decompositions := Dictionary new.
	unicodeDirectory / 'UnicodeData.txt' readStreamDo: [ :stream |
			[ stream atEnd ] whileFalse: [
					| fields |
					fields := stream nextLine splitOn: $;.
					(fields at: 6) ifNotEmpty: [ :decomposition |
						decompositions at: (Integer readFrom: fields first base: 16) put: (self codePointsIn: decomposition) ] ] ].
	^ decompositions
]

{ #category : 'initialization' }
UnicodeChineseJapaneseGenerator >> setUnicodeDirectory: aFileReference [

	unicodeDirectory := aFileReference
]
