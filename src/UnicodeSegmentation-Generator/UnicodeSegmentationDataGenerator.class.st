"
I read the files of the Unicode Character Database and write the packed tables of `UnicodeSegmentationData`.

`directory` holds the files of one Unicode version, at the paths they have on unicode.org. The directory `data` of the repository has one for the version in use. This makes the tables again:

```smalltalk
(UnicodeSegmentationDataGenerator on: 'data/18.0.0' asFileReference) generate
```

`scripts/fetch-unicode-data.sh` downloads the files of another version.
"
Class {
	#name : 'UnicodeSegmentationDataGenerator',
	#superclass : 'Object',
	#instVars : [
		'directory'
	],
	#category : 'UnicodeSegmentation-Generator',
	#package : 'UnicodeSegmentation-Generator'
}

{ #category : 'instance creation' }
UnicodeSegmentationDataGenerator class >> on: aFileReference [

	^ self new setDirectory: aFileReference
]

{ #category : 'accessing' }
UnicodeSegmentationDataGenerator >> bytes [
	"Answer the properties before they are compressed. They depend only on the files."

	^ ByteArray streamContents: [ :stream | self properties do: [ :each | each writeOn: stream ] ]
]

{ #category : 'generating' }
UnicodeSegmentationDataGenerator >> compile: selector value: aString [

	UnicodeSegmentationData class
		compile: (String streamContents: [ :stream |
					 stream
						 nextPutAll: selector;
						 cr;
						 tab;
						 nextPutAll: '"UnicodeSegmentationDataGenerator writes this method."';
						 cr;
						 cr;
						 tab;
						 nextPutAll: '^ ';
						 print: aString ])
		classified: 'generated data'
]

{ #category : 'generating' }
UnicodeSegmentationDataGenerator >> generate [
	"Write the tables into the image, and have the next segmentation read them."

	self
		compile: #packed value: self packed;
		compile: #unicodeVersion value: self unicodeVersion.
	UnicodeBreakContext resetAutomata
]

{ #category : 'reading' }
UnicodeSegmentationDataGenerator >> linesOf: path [

	^ directory / path readStreamDo: [ :stream | stream contents lines ]
]

{ #category : 'accessing' }
UnicodeSegmentationDataGenerator >> packed [
	"The gzip of another version of Pharo may write the same bytes in another way."

	^ (ByteArray streamContents: [ :stream |
			   (GZipWriteStream on: stream)
				   nextPutAll: self bytes;
				   close ]) base64Encoded
]

{ #category : 'accessing' }
UnicodeSegmentationDataGenerator >> properties [
	"Answer the properties the rules ask for, as UnicodePropertyRuns. A default is the value of the code points a file does not list, as the file itself says."

	^ {
		  (self readProperty: #Grapheme_Cluster_Break from: 'auxiliary/GraphemeBreakProperty.txt' default: 'Other').
		  (self readProperty: #Word_Break from: 'auxiliary/WordBreakProperty.txt' default: 'Other').
		  (self readProperty: #Sentence_Break from: 'auxiliary/SentenceBreakProperty.txt' default: 'Other').
		  (self readProperty: #Line_Break from: 'LineBreak.txt' default: 'XX').
		  (self readProperty: #East_Asian_Width from: 'EastAsianWidth.txt' default: 'N').
		  (self readProperty: #General_Category from: 'extracted/DerivedGeneralCategory.txt' default: 'Cn').
		  (self
			   readProperty: #Indic_Conjunct_Break
			   named: 'InCB'
			   from: 'DerivedCoreProperties.txt'
			   default: 'None').
		  (self
			   readProperty: #Extended_Pictographic
			   named: 'Extended_Pictographic'
			   from: 'emoji/emoji-data.txt'
			   default: 'No') }
]

{ #category : 'reading' }
UnicodeSegmentationDataGenerator >> readProperty: aSymbol from: path default: aString [
	"Read a file with a value for each code point, such as '0041..005A ; AL # comment'."

	^ self
		  runsNamed: aSymbol
		  default: aString
		  from: path
		  valueIn: [ :fields | fields second ]
]

{ #category : 'reading' }
UnicodeSegmentationDataGenerator >> readProperty: aSymbol named: fileName from: path default: aString [
	"Read one of the properties of a file, such as '0915..0939 ; InCB; Consonant # comment'. A property with two values has no third field."

	^ self
		  runsNamed: aSymbol
		  default: aString
		  from: path
		  valueIn: [ :fields | fields second = fileName ifTrue: [ fields at: 3 ifAbsent: [ 'Yes' ] ] ]
]

{ #category : 'reading' }
UnicodeSegmentationDataGenerator >> runsNamed: aSymbol default: defaultValue from: path valueIn: aBlock [
	"aBlock takes the fields of a line and answers the value they give, or nil when the line is about another property."

	| values |
	values := Array new: 16r110000 withAll: defaultValue asSymbol.
	(self linesOf: path) do: [ :line |
			| data fields |
			data := (line copyUpTo: $#) trimBoth.
			data ifNotEmpty: [
					fields := (data splitOn: $;) collect: [ :each | each trimBoth ].
					(aBlock value: fields) ifNotNil: [ :value |
							| codePoints |
							codePoints := (fields first splitOn: '..') collect: [ :each | Integer readFrom: each base: 16 ].
							values from: codePoints first + 1 to: codePoints last + 1 put: value asSymbol ] ] ].
	^ self runsNamed: aSymbol values: values
]

{ #category : 'reading' }
UnicodeSegmentationDataGenerator >> runsNamed: aSymbol values: values [

	| names lastCodePoints indices |
	names := values asSet asArray sort.
	lastCodePoints := (1 to: values size) select: [ :index |
		                  index = values size or: [ (values at: index) ~~ (values at: index + 1) ] ].
	indices := lastCodePoints collect: [ :index | names indexOf: (values at: index) ].
	^ UnicodePropertyRuns
		  name: aSymbol
		  valueNames: names
		  lastCodePoints: (lastCodePoints collect: [ :index | index - 1 ])
		  valueIndices: indices asByteArray
]

{ #category : 'initialization' }
UnicodeSegmentationDataGenerator >> setDirectory: aFileReference [

	directory := aFileReference
]

{ #category : 'accessing' }
UnicodeSegmentationDataGenerator >> unicodeVersion [
	"Answer the version in the first line of a data file, such as '# LineBreak-18.0.0.txt'."

	| line |
	line := (self linesOf: 'LineBreak.txt') first.
	^ (line copyAfter: $-) copyUpToLast: $.
]
