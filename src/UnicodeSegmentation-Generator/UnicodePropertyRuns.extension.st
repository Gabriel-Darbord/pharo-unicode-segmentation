Extension { #name : 'UnicodePropertyRuns' }

{ #category : '*UnicodeSegmentation-Generator' }
UnicodePropertyRuns >> runsDo: aBlock [
	"Evaluate aBlock with the last code point and the value of each run, in ascending order."

	lastCodePoints with: valueIndices do: [ :last :index | aBlock value: last value: (valueNames at: index) ]
]

{ #category : '*UnicodeSegmentation-Generator' }
UnicodePropertyRuns >> writeInteger: anInteger on: aStream [

	| rest |
	rest := anInteger.
	[ rest > 127 ] whileTrue: [
			aStream nextPut: (rest bitAnd: 127) + 128.
			rest := rest bitShift: -7 ].
	aStream nextPut: rest
]

{ #category : '*UnicodeSegmentation-Generator' }
UnicodePropertyRuns >> writeOn: aStream [
	"Write me as readFrom: reads me. The lengths of the runs come before their values, which compresses better than pairs."

	| first |
	self
		writeText: name on: aStream;
		writeText: (String space join: valueNames) on: aStream;
		writeInteger: lastCodePoints size on: aStream.
	first := 0.
	lastCodePoints do: [ :last |
			self writeInteger: last + 1 - first on: aStream.
			first := last + 1 ].
	aStream nextPutAll: valueIndices
]

{ #category : '*UnicodeSegmentation-Generator' }
UnicodePropertyRuns >> writeText: aString on: aStream [

	self writeInteger: aString size on: aStream.
	aStream nextPutAll: aString asByteArray
]
