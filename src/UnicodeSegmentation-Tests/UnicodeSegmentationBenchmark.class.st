"
I measure the time of each kind of segmentation on long texts: ordinary ones, and two that are made to be hard, of combining marks only and of regional indicators only.

This answers a table in Markdown, with the times in milliseconds:

```smalltalk
UnicodeSegmentationBenchmark new report
```

- `forward` finds every boundary from the start to the end;
- `backward` finds every boundary from the end to the start;
- `each index` asks for the previous boundary at each index, from the end to the start.

`lineRulesReport` answers the same times for each set of line rules.

`normalizationReport` answers the times to normalize the texts.

`wrappingReport` counts the characters that a wrap reads, and those that it gives to its block, when the text doubles. These numbers are the same on every computer.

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

{ #category : 'reporting' }
UnicodeSegmentationBenchmark >> lineRulesReport [
	"Answer a table with the times of each set of line rules on Chinese and Japanese text. The rules of UAX #14 come first."

	| text |
	text := self repeat: '統一碼文字分割。「やっぱり、コーヒー……」100％！'.
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: '| Rules | Forward | Backward | Each index |';
				  cr;
				  nextPutAll: '|---|--:|--:|--:|';
				  cr.
			  #( 'root' #default 'root' #normal 'root' #loose 'ja' #strict 'ja' #normal 'ja' #loose ) pairsDo: [ :locale :style |
					  | rules |
					  rules := UnicodeLineRules locale: locale style: style.
					  rules automaton.
					  stream
						  nextPutAll: '| `';
						  nextPutAll: rules name;
						  nextPut: $`.
					  self reportTimesOf: [ UnicodeLines on: text rules: rules ] to: stream ] ]
]

{ #category : 'private' }
UnicodeSegmentationBenchmark >> millisecondsOf: aBlock [
	"Answer the best of some runs, as the others also measure the garbage collector."

	^ ((1 to: 7) collect: [ :run | aBlock timeToRun asMilliSeconds ]) min
]

{ #category : 'reporting' }
UnicodeSegmentationBenchmark >> normalizationReport [
	"Answer a table with the times to normalize each text: when it is in the form already, from NFC to NFD, and back. The texts in Bengali and Tamil have a vowel sign that can join another one, so the quick check does not know them."

	| nfc nfd others |
	nfc := UnicodeNormalizationForm nfc.
	nfd := UnicodeNormalizationForm nfd.
	others := {
		          ('Bengali' -> #( 16r9AC 16r9BE 16r982 16r9B2 16r9BE 32 16r9AD 16r9BE 16r9B7 16r9BE 32 )).
		          ('Tamil' -> #( 16rBA4 16rBAE 16rBBF 16rBB4 16rBCD 32 16rBAA 16rBBE 16rB9F 16rBAE 16rBCD 32 )).
		          ('Korean' -> #( 16rD55C 16rAE00 32 )) } collect: [ :each |
		          each key -> (self repeat: (each value collect: [ :codePoint | codePoint asCharacter ] as: String)) ].
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: '| Text | NFC again | NFC to NFD | NFD to NFC |';
				  cr;
				  nextPutAll: '|---|--:|--:|--:|';
				  cr.
			  self texts , others do: [ :text |
					  | composed decomposed |
					  composed := nfc normalize: text value.
					  decomposed := nfd normalize: composed.
					  stream nextPutAll: ('| {1} | {2} | {3} | {4} |' format: {
								   text key.
								   (self millisecondsOf: [ nfc normalize: composed ]).
								   (self millisecondsOf: [ nfd normalize: composed ]).
								   (self millisecondsOf: [ nfc normalize: decomposed ]) }).
					  stream cr ] ]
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
	self reportTimesOf: [ aSegmentationClass on: aText value ] to: aStream
]

{ #category : 'private' }
UnicodeSegmentationBenchmark >> reportTimesOf: aBlock to: aStream [
	"aBlock answers new segments, which know nothing yet."

	#( forward: backward: eachIndex: ) do: [ :selector |
			aStream
				nextPutAll: ' | ';
				print: (self millisecondsOf: [ self perform: selector with: aBlock value ]) ].
	aStream
		nextPutAll: ' |';
		cr
]

{ #category : 'reporting' }
UnicodeSegmentationBenchmark >> reportWrapOf: aString size: aSize width: aWidth to: aStream [

	| work |
	work := self workToWrap: aString size: aSize width: aWidth.
	aStream nextPutAll: ('| {1} | {2} | {3} | {4} | {5} |' format: {
				 aString.
				 aWidth.
				 aSize.
				 (work first / aSize printShowingDecimalPlaces: 2).
				 (work second / aSize printShowingDecimalPlaces: 2) }).
	aStream cr
]

{ #category : 'reporting' }
UnicodeSegmentationBenchmark >> sizes [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'Packed data: ';
				  print: UnicodeSegmentationData packed sizeInMemory;
				  cr.
			  UnicodeBreakContext allSubclasses reject: [ :each | each isAbstract ] thenDo: [ :each |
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

{ #category : 'measuring' }
UnicodeSegmentationBenchmark >> workToWrap: aString size: aSize width: aWidth [
	"Repeat the string up to this size, and wrap the text in the style that has the most breaks. Answer how many characters the wrapper reads, and how many it gives to the block. The width is a number of characters."

	| counter measured |
	counter := UnicodeReadCounter on: ((self class new
			             length: aSize;
			             yourself) repeat: aString).
	measured := 0.
	(UnicodeLines on: counter locale: 'ja' style: #loose) wrapIntervalsTo: aWidth measuredBy: [ :part |
			measured := measured + part size.
			part size ].
	^ {
		  counter reads.
		  measured }
]

{ #category : 'reporting' }
UnicodeSegmentationBenchmark >> wrappingReport [
	"Answer a table with the characters that a wrap reads and gives to its block, for each character of a text that doubles. The style loose has the most breaks."

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: '| Text | Width | Characters | Read | Measured |';
				  cr;
				  nextPutAll: '|---|--:|--:|--:|--:|';
				  cr.
			  { 'やっぱり、コーヒー。'. 'a'. '…' } do: [ :each |
					  #( 0 40 1000000 ) do: [ :width |
							  #( 12500 25000 50000 100000 ) do: [ :size |
									  self
										  reportWrapOf: each
										  size: size
										  width: width
										  to: stream ] ] ] ]
]
