"
I check the table of each language against the file of ICU that it was made from: the number of words, each word, and each word that begins another one. A table that lacks words must fail, so I also check tables that I damage.
"
Class {
	#name : 'UnicodeDictionaryDataTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-DictionaryTests-Tests',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeDictionaryDataTest >> countsOfWords [
	"Answer the number of words that each file of ICU 79.1 has. I write them here, so that a file that is cut short fails too."

	^ {
		  (UnicodeThaiDictionary -> 26383).
		  (UnicodeLaoDictionary -> 30550).
		  (UnicodeKhmerDictionary -> 81028).
		  (UnicodeBurmeseDictionary -> 41120) }
]

{ #category : 'running' }
UnicodeDictionaryDataTest >> differenceBetween: aWordList and: words [
	"Answer the first thing that is wrong with the table, or nil."

	| set found |
	set := words asSet.
	set size = aWordList size ifFalse: [
			^ 'The table says {1} words, and not {2}' format: {
					  aWordList size.
					  set size } ].
	found := Set new: set size.
	aWordList do: [ :each | found add: each ].
	found = set ifFalse: [ ^ 'The words of the table are not those of the file' ].
	words do: [ :each |
			(aWordList sizesIn: each from: 1 to: each size) = (self sizesOfPrefixesOf: each in: set) ifFalse: [
				^ 'The words at the start of {1} are not found' format: { each } ] ].
	^ nil
]

{ #category : 'running' }
UnicodeDictionaryDataTest >> forEachDictionaryDo: aBlock [
	"Evaluate aBlock with the class of each dictionary and the words of its file."

	self countsOfWords do: [ :each | aBlock value: each key value: (self generator wordsFor: each key) ]
]

{ #category : 'running' }
UnicodeDictionaryDataTest >> generator [

	^ UnicodeDictionaryGenerator on: UnicodeDictionaryFiles icu
]

{ #category : 'running' }
UnicodeDictionaryDataTest >> packagesOf: aName [
	"Answer the names of the packages that the baseline loads for this group or package."

	| spec needed |
	spec := BaselineOfUnicodeSegmentation project version packageNamed: aName.
	needed := spec requires asArray , spec includes asArray flatCollect: [ :each | self packagesOf: each ].
	^ (aName beginsWith: 'UnicodeSegmentation')
		  ifTrue: [ needed copyWith: aName ]
		  ifFalse: [ needed ]
]

{ #category : 'running' }
UnicodeDictionaryDataTest >> sizesOfPrefixesOf: aString in: aSet [
	"Answer the size of each part at the start of the string that is itself a word."

	^ (1 to: aString size) select: [ :size | aSet includes: (aString first: size) ]
]

{ #category : 'tests' }
UnicodeDictionaryDataTest >> testChecksums [

	self forEachDictionaryDo: [ :class :words | self assert: class sourceChecksum equals: (self generator checksumFor: class) ]
]

{ #category : 'tests' }
UnicodeDictionaryDataTest >> testCountsOfWords [

	self countsOfWords do: [ :each |
			| words |
			words := self generator wordsFor: each key.
			self assert: each key -> words size equals: each.
			self assert: words asSet size equals: words size.
			self assert: each key wordCount equals: words size.
			self assert: each key default words size equals: words size ]
]

{ #category : 'tests' }
UnicodeDictionaryDataTest >> testEveryWordAndEveryPrefix [

	self forEachDictionaryDo: [ :class :words |
		self assert: class -> (self differenceBetween: class default words and: words) equals: class -> nil ]
]

{ #category : 'tests' }
UnicodeDictionaryDataTest >> testGeneratorWritesTheSameTables [

	self forEachDictionaryDo: [ :class :words |
		self assert: class -> (self generator bytesFor: class) equals: class -> class unpackedBytes ]
]

{ #category : 'tests' }
UnicodeDictionaryDataTest >> testLanguagesAreSeparate [
	"No package of a language needs the one of another, and the default group has none of them. Only Chinese and Japanese need the normalization."

	self
		assertCollection: (self packagesOf: 'default') asSet
		hasSameElements: #( 'UnicodeSegmentation' 'UnicodeSegmentation-Extensions' ).
	self assertCollection: (self packagesOf: 'Normalization') asSet hasSameElements: #( 'UnicodeSegmentation-Normalization' ).
	self
		assertCollection: (self packagesOf: 'Dictionaries') asSet
		hasSameElements:
			#( 'UnicodeSegmentation' 'UnicodeSegmentation-Dictionaries' 'UnicodeSegmentation-Thai' 'UnicodeSegmentation-Lao'
			   'UnicodeSegmentation-Khmer' ).
	#( 'Thai' 'Lao' 'Khmer' 'Burmese' ) do: [ :language |
			self assertCollection: (self packagesOf: language) asSet hasSameElements: {
					'UnicodeSegmentation'.
					'UnicodeSegmentation-Dictionaries'.
					('UnicodeSegmentation-' , language) } ].
	self
		assertCollection: (self packagesOf: 'ChineseJapanese') asSet
		hasSameElements: #( 'UnicodeSegmentation' 'UnicodeSegmentation-Dictionaries' 'UnicodeSegmentation-Normalization'
			   'UnicodeSegmentation-ChineseJapanese' )
]

{ #category : 'tests' }
UnicodeDictionaryDataTest >> testOtherStringsAreNotFound [

	self forEachDictionaryDo: [ :class :words |
			| set |
			set := words asSet.
			((UnicodeDictionarySamples for: class default) stringsThatAreNoWords: 100000) do: [ :each |
					self deny: (set includes: each).
					self deny: ((class default words sizesIn: each from: 1 to: each size) includes: each size) ] ]
]

{ #category : 'tests' }
UnicodeDictionaryDataTest >> testTableWithoutItsEndFails [
	"At any place where the bytes stop."

	self forEachDictionaryDo: [ :class :words |
			| bytes |
			bytes := class unpackedBytes.
			{
				0.
				10.
				16.
				(bytes size // 2).
				(bytes size - 4).
				(bytes size - 1) } do: [ :size |
					self
						should: [ UnicodeWordList firstCodePoint: class firstCodePoint bytes: (bytes first: size) ]
						raise: Error
						whoseDescriptionIncludes: 'not complete'
						description: 'A table that is cut short' ] ]
]

{ #category : 'tests' }
UnicodeDictionaryDataTest >> testTableWithoutOneWordFails [
	"The last word, or a word that begins another one."

	self forEachDictionaryDo: [ :class :words |
			| set prefix |
			set := words asSet.
			prefix := words detect: [ :each | (self sizesOfPrefixesOf: each in: set) size > 1 ].
			prefix := prefix first: (self sizesOfPrefixesOf: prefix in: set) first.
			{
				words last.
				prefix } do: [ :missing |
					| bytes list |
					bytes := (UnicodeWordListBuilder firstCodePoint: class firstCodePoint words: (words copyWithout: missing)) bytes.
					list := UnicodeWordList firstCodePoint: class firstCodePoint bytes: bytes.
					self assert: (self differenceBetween: list and: words) isNotNil.
					bytes unsignedLongAt: 9 put: words size bigEndian: false.
					list := UnicodeWordList firstCodePoint: class firstCodePoint bytes: bytes.
					self assert: list size equals: words size.
					self assert: (self differenceBetween: list and: words) isNotNil ] ]
]
