"
I read the words of Chinese and Japanese from the file `cjdict.txt` of ICU, and what the dictionary needs to know about characters from the Unicode Character Database. I write the packed tables of `UnicodeChineseJapaneseDictionary` and of `UnicodeChineseJapaneseCharacters`. This makes them again:

```smalltalk
(UnicodeChineseJapaneseGenerator
	on: 'data/icu-79.1' asFileReference
	unicode: 'data/18.0.0' asFileReference) generate
```

From the database I read the scripts, and the properties Word_Break and Line_Break.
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

	^ ByteArray streamContents: [ :stream | self characterProperty writeOn: stream ]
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

{ #category : 'initialization' }
UnicodeChineseJapaneseGenerator >> setUnicodeDirectory: aFileReference [

	unicodeDirectory := aFileReference
]
