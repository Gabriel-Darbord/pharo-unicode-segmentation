"
I run the examples in the class comments of the packages for dictionaries. My superclass runs those of the pages in `docs`.
"
Class {
	#name : 'UnicodeDictionaryExamplesTest',
	#superclass : 'UnicodeExamplesTest',
	#category : 'UnicodeSegmentation-DictionaryTests-Tests',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Tests'
}

{ #category : 'testing' }
UnicodeDictionaryExamplesTest class >> shouldInheritSelectors [

	^ false
]

{ #category : 'tests' }
UnicodeDictionaryExamplesTest >> testClassComments [

	| classes count |
	classes := {
		           UnicodeDictionaryWords.
		           UnicodeThaiDictionary.
		           UnicodeLaoDictionary.
		           UnicodeKhmerDictionary.
		           UnicodeBurmeseDictionary.
		           UnicodeChineseJapaneseDictionary.
		           UnicodeChineseJapaneseGenerator.
		           UnicodeDictionaryGenerator.
		           self class } flatCollect: [ :each | each package definedClasses ].
	count := classes inject: 0 into: [ :sum :class | sum + (self runExamplesIn: class comment from: class name) ].
	self assert: count > 20
]

{ #category : 'tests' }
UnicodeDictionaryExamplesTest >> testEverySegmentationHasAnExample [

	{
		UnicodeDictionaryWords.
		UnicodeDictionaryLines.
		UnicodeThaiDictionary.
		UnicodeLaoDictionary.
		UnicodeKhmerDictionary.
		UnicodeBurmeseDictionary.
		UnicodeChineseJapaneseDictionary } do: [ :class | self assert: (self runExamplesIn: class comment from: class name) > 0 ]
]
