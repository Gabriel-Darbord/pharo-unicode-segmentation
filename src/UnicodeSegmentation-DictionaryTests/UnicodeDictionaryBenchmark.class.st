"
I measure the segmentations with dictionaries on long texts, as my superclass does for the others: words of each language, and texts that are made to be hard. One has a word that other words begin, again and again without a space, and another has no known word. In a third one, two Japanese words go over each other everywhere, so no place in it is a certain cut.

```smalltalk
UnicodeDictionaryBenchmark new report
```

This answers the milliseconds for one question about the middle of each text, by an object that knows nothing yet, and for all its boundaries. Each text comes with a length, and then with twice this length:

```smalltalk
UnicodeDictionaryBenchmark new growth
```

This answers a table in Markdown with what the dictionaries cost: the bytes of the packed table and of the table that is made from it, the milliseconds to make it, and the nanoseconds to look up a word, for an average over all the words.

```smalltalk
UnicodeDictionaryBenchmark new sizes
```
"
Class {
	#name : 'UnicodeDictionaryBenchmark',
	#superclass : 'UnicodeSegmentationBenchmark',
	#category : 'UnicodeSegmentation-DictionaryTests-Benchmarks',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Benchmarks'
}

{ #category : 'accessing' }
UnicodeDictionaryBenchmark >> dictionaries [

	^ {
		  UnicodeThaiDictionary.
		  UnicodeLaoDictionary.
		  UnicodeKhmerDictionary.
		  UnicodeBurmeseDictionary.
		  UnicodeChineseJapaneseDictionary }
]

{ #category : 'reporting' }
UnicodeDictionaryBenchmark >> growth [

	| sizes |
	sizes := {
		         length.
		         (length * 2) }.
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: '| Text | Characters | One question | Forward | Backward |';
				  cr;
				  nextPutAll: '|---|--:|--:|--:|--:|';
				  cr.
			  self hardTexts
				  with: (self class new
						   length: sizes last;
						   hardTexts)
				  do: [ :text :longText |
						  {
							  text.
							  longText } do: [ :each | self reportGrowthOf: each to: stream ] ] ]
]

{ #category : 'accessing' }
UnicodeDictionaryBenchmark >> hardTexts [
	"Each one is a run without a space."

	^ {
		  ('One ambiguous run' -> (self repeat: 'ตากลม')).
		  ('One unknown run' -> (self repeat: 'ฟฟฝฝ')).
		  ('One Japanese sentence' -> (self repeat: '東京都に行く')).
		  ('One Japanese run without a certain cut' -> (self repeat: 'つま')).
		  ('Katakana' -> (self repeat: 'ア')) }
]

{ #category : 'accessing' }
UnicodeDictionaryBenchmark >> kinds [

	^ {
		  UnicodeDictionaryWords.
		  UnicodeDictionaryLines }
]

{ #category : 'private' }
UnicodeDictionaryBenchmark >> nanosecondsToLookIn: aDictionary [

	| list words |
	list := aDictionary words.
	words := (self samplesOf: aDictionary) words.
	^ (self millisecondsOf: (aDictionary class hasCosts
			    ifTrue: [ [ words do: [ :each | list costOf: each ] ] ]
			    ifFalse: [ [ words do: [ :each | list sizesIn: each from: 1 to: each size ] ] ])) * 1000000 // words size
]

{ #category : 'reporting' }
UnicodeDictionaryBenchmark >> reportGrowthOf: aText to: aStream [

	| string |
	string := aText value.
	aStream
		nextPutAll: ('| {1} | {2} | {3} | {4} | {5} |' format: {
						 aText key.
						 string size.
						 (self millisecondsOf: [ (UnicodeDictionaryWords on: string) intervalAt: string size // 2 ]).
						 (self millisecondsOf: [ self forward: (UnicodeDictionaryWords on: string) ]).
						 (self millisecondsOf: [ self backward: (UnicodeDictionaryWords on: string) ]) });
		cr
]

{ #category : 'private' }
UnicodeDictionaryBenchmark >> samplesOf: aDictionary [

	^ (aDictionary class hasCosts
		   ifTrue: [ UnicodeChineseJapaneseSamples ]
		   ifFalse: [ UnicodeDictionarySamples ]) for: aDictionary
]

{ #category : 'reporting' }
UnicodeDictionaryBenchmark >> sizes [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: '| File | Words | Packed | Table | Making it | One look |';
				  cr;
				  nextPutAll: '|---|--:|--:|--:|--:|--:|';
				  cr.
			  self dictionaries do: [ :each |
					  stream
						  nextPutAll: ('| {1} | {2} | {3} | {4} | {5} | {6} |' format: {
										   each sourceName.
										   each wordCount.
										   each packed sizeInMemory.
										   each default words sizeOfTables.
										   (self millisecondsOf: [ each new words ]).
										   (self nanosecondsToLookIn: each default) });
						  cr ] ]
]

{ #category : 'accessing' }
UnicodeDictionaryBenchmark >> texts [

	^ (self dictionaries allButLast collect: [ :each |
		   'Words of ' , each sourceName -> (self wordsOf: (self samplesOf: each default)) ]) , {
		  ('Chinese words' -> (self wordsOf: UnicodeChineseJapaneseSamples chinese)).
		  ('Japanese words' -> (self wordsOf: UnicodeChineseJapaneseSamples japanese)) } , self hardTexts
	  , { ('ASCII' -> (self repeat: 'The quick brown fox jumps over the lazy dog. ')) }
]

{ #category : 'private' }
UnicodeDictionaryBenchmark >> wordsOf: samples [
	"Answer a text of random words, with a space after some of them."

	^ (String new: length + 50 streamContents: [ :stream |
			   [ stream position < length ] whileTrue: [
					   stream nextPutAll: (samples oneOf: samples words).
					   (samples nextInteger: 8) = 1 ifTrue: [ stream space ] ] ]) first: length
]
