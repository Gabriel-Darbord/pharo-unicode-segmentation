"
I hold the characters of one text while a `UnicodeNormalizationForm` changes it. The form gives me decomposed characters. I put the marks in order and compose.

```smalltalk
| buffer |
buffer := UnicodeNormalizationBuffer on: UnicodeNormalizationTables default size: 2.
buffer
	add: $e asInteger from: 1;
	add: 16r301 from: 2;
	compose.
buffer contents = 'é'. ""true""
```

codePoints and origins: the characters, and for each one the index in the text of the character that it comes from. `size` is the number of them.
lastClass: the combining class of the last character.
isOrdered: false when a mark comes after a mark of a greater class.
"
Class {
	#name : 'UnicodeNormalizationBuffer',
	#superclass : 'Object',
	#instVars : [
		'tables',
		'codePoints',
		'origins',
		'size',
		'lastClass',
		'isOrdered'
	],
	#category : 'UnicodeSegmentation-Normalization',
	#package : 'UnicodeSegmentation-Normalization'
}

{ #category : 'instance creation' }
UnicodeNormalizationBuffer class >> on: someTables size: anInteger [
	"The size is a first guess: I grow when I have to."

	^ self new setTables: someTables size: anInteger
]

{ #category : 'adding' }
UnicodeNormalizationBuffer >> add: codePoint class: class from: index [
	"index is the place in the text of the character that this one comes from."

	(class < lastClass and: [ class > 0 ]) ifTrue: [ isOrdered := false ].
	lastClass := class.
	size = codePoints size ifTrue: [ self grow ].
	size := size + 1.
	codePoints basicAt: size put: codePoint.
	origins at: size put: index
]

{ #category : 'adding' }
UnicodeNormalizationBuffer >> add: codePoint from: index [

	self add: codePoint class: (tables combiningClassOf: codePoint) from: index
]

{ #category : 'normalizing' }
UnicodeNormalizationBuffer >> compose [
	"The Unicode Standard, section 3.11: a character joins the last one of class 0, unless a character of the same class or of a greater one stands between them."

	| starter kept class flag |
	flag := UnicodeNormalizationTables joiningFlag.
	starter := 0.
	kept := 0.
	lastClass := 0.
	1 to: size do: [ :index |
			| codePoint property composite |
			codePoint := codePoints basicAt: index.
			property := tables propertyOf: codePoint.
			class := property bitAnd: 255.
			composite := ((property anyMask: flag) and: [ starter > 0 and: [ starter = kept or: [ lastClass < class ] ] ]) ifTrue: [
				             tables compositionOf: (codePoints basicAt: starter) with: codePoint ].
			composite ifNotNil: [ codePoints basicAt: starter put: composite ] ifNil: [
					kept := kept + 1.
					codePoints basicAt: kept put: codePoint.
					origins at: kept put: (origins at: index).
					class = 0 ifTrue: [ starter := kept ].
					lastClass := class ] ].
	size := kept
]

{ #category : 'accessing' }
UnicodeNormalizationBuffer >> contents [
	"Answer the characters, in the smallest class of string that can hold them."

	| string |
	1 to: size do: [ :index | (codePoints basicAt: index) > 255 ifTrue: [ ^ codePoints copyFrom: 1 to: size ] ].
	string := ByteString new: size.
	1 to: size do: [ :index | string basicAt: index put: (codePoints basicAt: index) ].
	^ string
]

{ #category : 'private' }
UnicodeNormalizationBuffer >> grow [

	codePoints := codePoints grownBy: size + 16.
	origins := origins grownBy: size + 16
]

{ #category : 'private' }
UnicodeNormalizationBuffer >> orderFrom: first to: last [

	| marks |
	marks := (first to: last) collect: [ :index |
			         {
				         (tables combiningClassOf: (codePoints basicAt: index)).
				         (codePoints basicAt: index).
				         (origins at: index) } ].
	marks sort: [ :one :other | one first <= other first ].
	marks withIndexDo: [ :mark :index |
			codePoints basicAt: first + index - 1 put: mark second.
			origins at: first + index - 1 put: mark third ]
]

{ #category : 'normalizing' }
UnicodeNormalizationBuffer >> orderMarks [
	"Sort each run of marks by their combining class. Marks of the same class keep their order: a merge sort leaves them so, and takes little time for a very long run."

	| first last |
	isOrdered ifTrue: [ ^ self ].
	last := 0.
	[ last < size ] whileTrue: [
			first := last + 1.
			last := first.
			[ last <= size and: [ (tables combiningClassOf: (codePoints basicAt: last)) > 0 ] ] whileTrue: [ last := last + 1 ].
			last - first > 1 ifTrue: [ self orderFrom: first to: last - 1 ] ].
	isOrdered := true
]

{ #category : 'accessing' }
UnicodeNormalizationBuffer >> origins [
	"Answer for each character the index in the text of the one that it comes from."

	^ origins copyFrom: 1 to: size
]

{ #category : 'initialization' }
UnicodeNormalizationBuffer >> setTables: someTables size: anInteger [

	tables := someTables.
	codePoints := WideString new: anInteger.
	origins := WordArray new: anInteger.
	size := 0.
	lastClass := 0.
	isOrdered := true
]
