"
I check the tables of the dictionary of Chinese and Japanese against the files that they were made from: each word with its cost, words that are not there, and what the dictionary knows about characters. A table that lacks a word or has a wrong cost must fail, so I also check tables that I damage.

`costs` has the cost of each word, as I read it from the file of ICU.
"
Class {
	#name : 'UnicodeChineseJapaneseDataTest',
	#superclass : 'TestCase',
	#instVars : [
		'costs'
	],
	#category : 'UnicodeSegmentation-DictionaryTests-Tests',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeChineseJapaneseDataTest >> defaultTimeLimit [
	"The tables are large, and a machine that runs the tests can be slow."

	^ 2 minutes
]

{ #category : 'running' }
UnicodeChineseJapaneseDataTest >> differenceIn: aWordCosts [
	"Answer the first thing that is wrong with the table, or nil."

	| found |
	found := 0.
	aWordCosts keysAndValuesDo: [ :word :cost |
			found := found + 1.
			cost = (costs at: word ifAbsent: [ nil ]) ifFalse: [
					^ 'The table says {1} for {2}' format: {
							  cost.
							  word } ] ].
	found = costs size ifFalse: [ ^ 'The table has {1} words' format: { found } ].
	costs keysAndValuesDo: [ :word :cost |
		(aWordCosts costOf: word) = cost ifFalse: [ ^ '{1} is not found with its cost' format: { word } ] ].
	^ nil
]

{ #category : 'running' }
UnicodeChineseJapaneseDataTest >> generator [

	^ UnicodeChineseJapaneseGenerator
		  on: UnicodeDictionaryFiles icu
		  unicode: UnicodeDataFiles repositoryDirectory / 'data' / UnicodeSegmentationData unicodeVersion
]

{ #category : 'running' }
UnicodeChineseJapaneseDataTest >> setUp [

	super setUp.
	costs := self generator costsFor: UnicodeChineseJapaneseDictionary
]

{ #category : 'running' }
UnicodeChineseJapaneseDataTest >> tableWith: aDictionary [

	^ UnicodeWordCosts readFrom: (UnicodeWordCostsBuilder words: aDictionary) bytes
]

{ #category : 'tests' }
UnicodeChineseJapaneseDataTest >> testEveryWordHasItsCost [
	"The number of words is written here, so that a file that is cut short fails too."

	self assert: costs size equals: 315964.
	self assert: UnicodeChineseJapaneseDictionary wordCount equals: costs size.
	self assert: UnicodeChineseJapaneseDictionary default words size equals: costs size.
	self assert: (self differenceIn: UnicodeChineseJapaneseDictionary default words) isNil
]

{ #category : 'tests' }
UnicodeChineseJapaneseDataTest >> testGeneratorWritesTheSameTables [

	| generator |
	generator := self generator.
	self assert: (generator checksumFor: UnicodeChineseJapaneseDictionary) equals: UnicodeChineseJapaneseDictionary sourceChecksum.
	self assert: (generator bytesFor: UnicodeChineseJapaneseDictionary) equals: UnicodeChineseJapaneseDictionary unpackedBytes.
	self assert: generator characterBytes equals: UnicodeChineseJapaneseCharacters unpackedBytes.
	self assert: UnicodeChineseJapaneseCharacters unicodeVersion equals: UnicodeSegmentationData unicodeVersion
]

{ #category : 'tests' }
UnicodeChineseJapaneseDataTest >> testNoticesAreThoseOfTheFile [

	self assert: UnicodeChineseJapaneseDictionary notices equals: self generator notices.
	#( 'TaBE Project' 'Academia Sinica' 'Chih-Hao Tsai' 'Nara Institute of Science' 'ICOT' 'Google' ) do: [ :each |
		self assert: (UnicodeChineseJapaneseDictionary notices includesSubstring: each) ]
]

{ #category : 'tests' }
UnicodeChineseJapaneseDataTest >> testOtherStringsAreNotFound [

	| words strings |
	words := UnicodeChineseJapaneseDictionary default words.
	strings := (UnicodeChineseJapaneseSamples for: UnicodeChineseJapaneseDictionary default) stringsThatAreNoWords: 100000.
	strings do: [ :each |
			self deny: (costs includesKey: each).
			self assert: each -> (words costOf: each) equals: each -> nil ].
	self assert: (words costOf: '') isNil.
	self assert: (words costOf: (String with: 16r20BB7 asCharacter)) isNil.
	self assert: (words costOf: '京都' , (String with: 16r20BB7 asCharacter)) isNil
]

{ #category : 'tests' }
UnicodeChineseJapaneseDataTest >> testTableWithAWrongCostFails [

	| others |
	others := costs copy.
	others at: '京都' put: (costs at: '京都') + 1.
	self assert: (self differenceIn: (self tableWith: others)) equals: 'The table says 69 for 京都'
]

{ #category : 'tests' }
UnicodeChineseJapaneseDataTest >> testTableWithoutItsEndFails [
	"At any place where the bytes stop."

	| bytes |
	bytes := UnicodeChineseJapaneseDictionary unpackedBytes.
	{
		0.
		11.
		12.
		(bytes size // 4).
		(bytes size // 2).
		(bytes size - 1000).
		(bytes size - 1) } do: [ :size |
			self
				should: [ UnicodeWordCosts readFrom: (bytes first: size) ]
				raise: Error
				whoseDescriptionIncludes: 'not complete'
				description: 'A table that is cut short' ]
]

{ #category : 'tests' }
UnicodeChineseJapaneseDataTest >> testTableWithoutOneWordFails [
	"A word that begins others, and the longest one."

	| longest |
	longest := costs keys detectMax: [ :each | each size ].
	self assert: longest size equals: UnicodeChineseJapaneseDictionary default words longest.
	{
		'京都'.
		longest } do: [ :missing |
			| others |
			others := costs copy.
			others removeKey: missing.
			self assert: (self differenceIn: (self tableWith: others)) equals: 'The table has 315963 words' ]
]
