"
I read the combining classes and the decompositions of `UnicodeData.txt`, with the exceptions of `CompositionExclusions.txt`, and write the packed tables of `UnicodeNormalizationData`. This makes them again:

```smalltalk
(UnicodeNormalizationDataGenerator on: 'data/18.0.0' asFileReference) generate
```

`directory` holds the files of one Unicode version, as `scripts/fetch-unicode-data.sh` downloads them.
"
Class {
	#name : 'UnicodeNormalizationDataGenerator',
	#superclass : 'Object',
	#instVars : [
		'directory'
	],
	#category : 'UnicodeSegmentation-NormalizationGenerator',
	#package : 'UnicodeSegmentation-NormalizationGenerator'
}

{ #category : 'instance creation' }
UnicodeNormalizationDataGenerator class >> on: aFileReference [

	^ self new setDirectory: aFileReference
]

{ #category : 'accessing' }
UnicodeNormalizationDataGenerator >> bytes [
	"Answer the integers that the comment of UnicodeNormalizationData describes, before they are compressed. They depend only on the files."

	| characters |
	characters := (self linesOf: 'UnicodeData.txt') collect: [ :fields |
			              {
				              (Integer readFrom: fields first base: 16).
				              fields fourth asInteger.
				              fields sixth } ].
	^ ByteArray streamContents: [ :stream |
		  (self classesOf: characters) , (self decompositionsOf: characters) do: [ :each | self integer: each on: stream ] ]
]

{ #category : 'accessing' }
UnicodeNormalizationDataGenerator >> classesOf: characters [
	"Answer the number of runs of characters with the same combining class, and then the three numbers of each run."

	| runs last |
	runs := OrderedCollection new.
	characters do: [ :each |
			each second = 0 ifFalse: [
					(runs isNotEmpty and: [ runs last second + 1 = each first and: [ runs last third = each second ] ])
						ifTrue: [ runs last at: 2 put: each first ]
						ifFalse: [
								runs add: {
										each first.
										each first.
										each second } ] ] ].
	last := 0.
	^ { runs size } , (runs flatCollect: [ :run |
			   | numbers |
			   numbers := {
				              (run first - last).
				              (run second - run first).
				              run third }.
			   last := run second.
			   numbers ]) asArray
]

{ #category : 'reading' }
UnicodeNormalizationDataGenerator >> codePointsIn: aString [
	"Answer the numbers of a field, without the word in brackets that a compatibility decomposition starts with."

	^ aString substrings reject: [ :each | each beginsWith: '<' ] thenCollect: [ :each | Integer readFrom: each base: 16 ]
]

{ #category : 'generating' }
UnicodeNormalizationDataGenerator >> compile: selector value: aString [

	UnicodeNormalizationData class
		compile: (String streamContents: [ :stream |
					 stream
						 nextPutAll: selector;
						 cr;
						 tab;
						 nextPutAll: '"UnicodeNormalizationDataGenerator writes this method."';
						 cr;
						 cr;
						 tab;
						 nextPutAll: '^ ';
						 print: aString ])
		classified: 'generated data'
]

{ #category : 'accessing' }
UnicodeNormalizationDataGenerator >> decompositionsOf: characters [

	| lonely last |
	lonely := self lonelyCharactersOf: characters.
	last := 0.
	^ Array streamContents: [ :stream |
			  characters do: [ :each |
					  each third ifNotEmpty: [ :field |
							  | step compatibleBit lonelyBit |
							  step := self codePointsIn: field.
							  compatibleBit := (field beginsWith: '<') asBit * 2.
							  lonelyBit := (lonely includes: each first) asBit.
							  stream
								  nextPut: each first - last;
								  nextPut: step size * 4 + compatibleBit + lonelyBit;
								  nextPutAll: step.
							  last := each first ] ] ]
]

{ #category : 'generating' }
UnicodeNormalizationDataGenerator >> generate [
	"Write the tables into the image, and have the next text read them."

	self
		compile: #packed value: self packed;
		compile: #unicodeVersion value: self unicodeVersion.
	UnicodeNormalizationForm reset
]

{ #category : 'accessing' }
UnicodeNormalizationDataGenerator >> integer: anInteger on: aStream [

	| rest |
	rest := anInteger.
	[ rest > 127 ] whileTrue: [
			aStream nextPut: (rest bitAnd: 127) + 128.
			rest := rest bitShift: -7 ].
	aStream nextPut: rest
]

{ #category : 'reading' }
UnicodeNormalizationDataGenerator >> linesOf: path [
	"Answer the fields of each line that is not only a comment."

	^ (directory / path readStreamDo: [ :stream | stream contents lines ])
		  collect: [ :line | ((line copyUpTo: $#) splitOn: $;) collect: [ :each | each trimBoth ] ]
		  thenReject: [ :fields | fields first isEmpty ]
]

{ #category : 'private' }
UnicodeNormalizationDataGenerator >> lonelyCharactersOf: characters [
	"Answer the code points that have a canonical decomposition and that no composition gives, as UAX #15 says in its section 5: the ones that the file names, the ones that become one character, and the ones that are a mark or that start with a mark."

	| excluded classes |
	excluded := (self linesOf: 'CompositionExclusions.txt') collect: [ :fields | Integer readFrom: fields first base: 16 ] as: Set.
	classes := characters collect: [ :each | each first -> each second ] as: Dictionary.
	^ (characters select: [ :each |
			   (each third isEmpty or: [ each third beginsWith: '<' ]) not and: [
					   | step |
					   step := self codePointsIn: each third.
					   step size = 1 or: [ (excluded includes: each first) or: [ each second > 0 or: [ (classes at: step first) > 0 ] ] ] ] ])
		  collect: [ :each | each first ]
		  as: Set
]

{ #category : 'accessing' }
UnicodeNormalizationDataGenerator >> packed [
	"The gzip of another version of Pharo may write the same bytes in another way."

	^ (ByteArray streamContents: [ :stream |
			   (GZipWriteStream on: stream)
				   nextPutAll: self bytes;
				   close ]) base64Encoded
]

{ #category : 'initialization' }
UnicodeNormalizationDataGenerator >> setDirectory: aFileReference [

	directory := aFileReference
]

{ #category : 'accessing' }
UnicodeNormalizationDataGenerator >> unicodeVersion [
	"Answer the version in the first line of a data file: '# CompositionExclusions-18.0.0.txt'."

	^ directory / 'CompositionExclusions.txt' readStreamDo: [ :stream | (stream nextLine copyAfter: $-) copyUpToLast: $. ]
]
