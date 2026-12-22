"
I am one property of the Unicode Character Database, such as Line_Break, for every code point.

I keep runs: neighbouring code points with the same value. `lastCodePoints` holds the last code point of each run, in ascending order, and `valueIndices` the position in `valueNames` of the value of each run.

`UnicodeSegmentationData` reads me from the packed tables:

```smalltalk
(UnicodeSegmentationData propertyNamed: #'Line_Break') at: $- codePoint. ""#HY""
```
"
Class {
	#name : 'UnicodePropertyRuns',
	#superclass : 'Object',
	#instVars : [
		'name',
		'valueNames',
		'lastCodePoints',
		'valueIndices'
	],
	#category : 'UnicodeSegmentation-Data',
	#package : 'UnicodeSegmentation',
	#tag : 'Data'
}

{ #category : 'instance creation' }
UnicodePropertyRuns class >> name: aSymbol valueNames: anArray lastCodePoints: integers valueIndices: bytes [

	^ self new
		  setName: aSymbol
		  valueNames: anArray
		  lastCodePoints: integers
		  valueIndices: bytes
]

{ #category : 'instance creation' }
UnicodePropertyRuns class >> readFrom: aStream [
	"Read one property from the unpacked bytes: its name, its values, the number of runs, the length of each run and the index of the value of each run."

	| propertyName valueNames lastCodePoints next |
	propertyName := (self readTextFrom: aStream) asSymbol.
	valueNames := (self readTextFrom: aStream) substrings collect: [ :each | each asSymbol ].
	lastCodePoints := Array new: (self readIntegerFrom: aStream).
	next := 0.
	1 to: lastCodePoints size do: [ :index |
			next := next + (self readIntegerFrom: aStream).
			lastCodePoints at: index put: next - 1 ].
	^ self
		  name: propertyName
		  valueNames: valueNames
		  lastCodePoints: lastCodePoints
		  valueIndices: (aStream next: lastCodePoints size)
]

{ #category : 'reading' }
UnicodePropertyRuns class >> readIntegerFrom: aStream [
	"Seven bits in each byte, the lowest first. The high bit says that more follow."

	| value shift byte |
	value := 0.
	shift := 0.
	[
		byte := aStream next.
		value := value + ((byte bitAnd: 127) bitShift: shift).
		shift := shift + 7.
		byte > 127 ] whileTrue.
	^ value
]

{ #category : 'reading' }
UnicodePropertyRuns class >> readTextFrom: aStream [

	^ (aStream next: (self readIntegerFrom: aStream)) asString
]

{ #category : 'accessing' }
UnicodePropertyRuns >> at: codePoint [
	"Answer the value of the property for this code point."

	| low high middle |
	low := 1.
	high := lastCodePoints size.
	[ low < high ] whileTrue: [
			middle := low + high // 2.
			(lastCodePoints at: middle) < codePoint
				ifTrue: [ low := middle + 1 ]
				ifFalse: [ high := middle ] ].
	^ self valueOfRun: low
]

{ #category : 'accessing' }
UnicodePropertyRuns >> lastCodePointOfRun: index [

	^ lastCodePoints at: index
]

{ #category : 'accessing' }
UnicodePropertyRuns >> lastCodePointsDo: aBlock [

	lastCodePoints do: aBlock
]

{ #category : 'accessing' }
UnicodePropertyRuns >> name [

	^ name
]

{ #category : 'printing' }
UnicodePropertyRuns >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: name;
		nextPut: $)
]

{ #category : 'initialization' }
UnicodePropertyRuns >> setName: aSymbol valueNames: anArray lastCodePoints: integers valueIndices: bytes [

	name := aSymbol.
	valueNames := anArray.
	lastCodePoints := integers.
	valueIndices := bytes
]

{ #category : 'accessing' }
UnicodePropertyRuns >> valueNames [
	"Answer the values that the property has for some code point."

	^ valueNames
]

{ #category : 'accessing' }
UnicodePropertyRuns >> valueOfRun: index [

	^ valueNames at: (valueIndices at: index)
]
