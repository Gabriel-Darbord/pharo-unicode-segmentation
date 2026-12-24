"
I measure the time of each kind of segmentation on long texts: ordinary ones, and two that are made to be hard, of combining marks only and of regional indicators only.

This answers a table in Markdown, with the times in milliseconds:

```smalltalk
UnicodeSegmentationBenchmark new report
```

- `forward` finds every boundary from the start to the end;
- `backward` finds every boundary from the end to the start;
- `each index` asks for the previous boundary at each index, from the end to the start.

This answers the memory that the tables take, in bytes:

```smalltalk
UnicodeSegmentationBenchmark new sizes
```
"
Class {
	#name : 'UnicodeSegmentationBenchmark',
	#superclass : 'Object',
	#instVars : [
		'length'
	],
	#category : 'UnicodeSegmentation-Tests-Benchmarks',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Benchmarks'
}

{ #category : 'measuring' }
UnicodeSegmentationBenchmark >> backward: segments [

	segments reverseStartsAndEndsDo: [ :start :end |  ]
]

{ #category : 'measuring' }
UnicodeSegmentationBenchmark >> eachIndex: segments [

	segments string size + 1 to: 2 by: -1 do: [ :index | segments previousBoundaryBefore: index ]
]

{ #category : 'measuring' }
UnicodeSegmentationBenchmark >> forward: segments [

	segments boundariesDo: [ :boundary |  ]
]

{ #category : 'initialization' }
UnicodeSegmentationBenchmark >> initialize [

	super initialize.
	length := 1000000
]

{ #category : 'accessing' }
UnicodeSegmentationBenchmark >> kinds [

	^ UnicodeSegmentation subclasses
]

{ #category : 'accessing' }
UnicodeSegmentationBenchmark >> length: aNumber [
	"The number of characters of each text."

	length := aNumber
]

{ #category : 'private' }
UnicodeSegmentationBenchmark >> millisecondsOf: aBlock [
	"Answer the best of some runs, as the others also measure the garbage collector."

	^ ((1 to: 7) collect: [ :run | aBlock timeToRun asMilliSeconds ]) min
]

{ #category : 'private' }
UnicodeSegmentationBenchmark >> repeat: aString [

	^ String new: length streamContents: [ :stream | length // aString size timesRepeat: [ stream nextPutAll: aString ] ]
]

{ #category : 'reporting' }
UnicodeSegmentationBenchmark >> report [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: '| Text | Kind | Forward | Backward | Each index |';
				  cr;
				  nextPutAll: '|---|---|--:|--:|--:|';
				  cr.
			  self texts do: [ :text | self kinds do: [ :kind | self reportOn: text with: kind to: stream ] ] ]
]

{ #category : 'reporting' }
UnicodeSegmentationBenchmark >> reportOn: aText with: aSegmentationClass to: aStream [

	aSegmentationClass contextClass automaton.
	aStream
		nextPutAll: '| ';
		nextPutAll: aText key;
		nextPutAll: ' | ';
		nextPutAll: aSegmentationClass name.
	#( forward: backward: eachIndex: ) do: [ :selector |
			aStream
				nextPutAll: ' | ';
				print: (self millisecondsOf: [ self perform: selector with: (aSegmentationClass on: aText value) ]) ].
	aStream
		nextPutAll: ' |';
		cr
]

{ #category : 'reporting' }
UnicodeSegmentationBenchmark >> sizes [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'Packed data: ';
				  print: UnicodeSegmentationData packed sizeInMemory;
				  cr.
			  UnicodeBreakContext subclasses do: [ :each |
					  stream
						  nextPutAll: each name;
						  nextPutAll: ': ';
						  print: each automaton sizeOfTables;
						  cr ] ]
]

{ #category : 'accessing' }
UnicodeSegmentationBenchmark >> texts [

	^ {
		  ('ASCII' -> 'The quick brown fox jumps over the lazy dog. ').
		  ('Accented Latin' -> 'Déjà vu, où êtes-vous ? Ça va très bien, merci. ').
		  ('CJK' -> '統一碼文字分割。日本語のテキスト、').
		  ('Emoji' -> (#( 16r1F468 16r200D 16r1F469 16r200D 16r1F467 16r1F44D 16r1F3FD 16r1F1EB 16r1F1F7 16r1F600 )
			    collect: [ :each | each asCharacter ]
			    as: String)).
		  ('Devanagari' -> 'क्षत्रिय हिन्दी में लिखा हुआ है। ').
		  ('Combining marks' -> (String with: 16r301 asCharacter)).
		  ('Regional indicators' -> (String with: 16r1F1EB asCharacter)) } collect: [ :each | each key -> (self repeat: each value) ]
]
