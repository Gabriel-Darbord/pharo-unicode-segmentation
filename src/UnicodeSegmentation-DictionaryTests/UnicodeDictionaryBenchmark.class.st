"
I measure the segmentations with dictionaries on long texts, as my superclass does for the others: words of each language, and two texts that are made to be hard. One has a word that other words begin, again and again without a space, and the other has no known word.

```smalltalk
UnicodeDictionaryBenchmark new report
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
		  UnicodeKhmerDictionary }
]

{ #category : 'accessing' }
UnicodeDictionaryBenchmark >> kinds [

	^ {
		  UnicodeDictionaryWords.
		  UnicodeDictionaryLines }
]

{ #category : 'private' }
UnicodeDictionaryBenchmark >> nanosecondsToLookIn: aWordList [

	| words |
	words := OrderedCollection new.
	aWordList do: [ :each | words add: each ].
	^ (self millisecondsOf: [ words do: [ :each | aWordList sizesIn: each from: 1 to: each size ] ]) * 1000000 // words size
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
										   each default words entries sizeInMemory.
										   (self millisecondsOf: [ each new words ]).
										   (self nanosecondsToLookIn: each default words) });
						  cr ] ]
]

{ #category : 'accessing' }
UnicodeDictionaryBenchmark >> texts [

	^ (self dictionaries collect: [ :each | 'Words of ' , each sourceName -> (self wordsOf: each default) ]) , {
		  ('One ambiguous run' -> (self repeat: 'ตากลม')).
		  ('One unknown run' -> (self repeat: 'ฟฟฝฝ')).
		  ('ASCII' -> (self repeat: 'The quick brown fox jumps over the lazy dog. ')) }
]

{ #category : 'private' }
UnicodeDictionaryBenchmark >> wordsOf: aDictionary [
	"Answer a text of random words, with a space after some of them."

	| words samples |
	words := OrderedCollection new.
	aDictionary words do: [ :each | words add: each ].
	samples := UnicodeDictionarySamples for: aDictionary.
	^ (String new: length + 50 streamContents: [ :stream |
			   [ stream position < length ] whileTrue: [
					   stream nextPutAll: (samples oneOf: words).
					   (samples nextInteger: 8) = 1 ifTrue: [ stream space ] ] ]) first: length
]
