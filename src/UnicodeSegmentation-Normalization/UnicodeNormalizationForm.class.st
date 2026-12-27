"
I put strings in one of the four normalization forms of UAX #15. Two strings that mean the same characters are then equal.

```smalltalk
| decomposed |
decomposed := UnicodeNormalizationForm nfd normalize: 'é'.
decomposed size. ""2""
(UnicodeNormalizationForm nfc normalize: decomposed) = 'é'. ""true""
(UnicodeNormalizationForm nfkc normalize: 'ﬁn') = 'fin'. ""true""
```

In `nfd` a letter with an accent is a letter and an accent, and in `nfc` it is one character when there is one. `nfkd` and `nfkc` also replace the characters that are another way to write a usual one, such as a ligature or a wide letter.

A text that is normalized already is answered as it is, and not a copy. Most texts are.

firstChange: the lowest code point that can change, or that can join another one. All the characters below are left as they are.
changes: the flags of `UnicodeNormalizationTables` that say that a character changes, or perhaps.
isCompatible: whether the compatibility decompositions count.
isComposed: whether I compose at the end.
"
Class {
	#name : 'UnicodeNormalizationForm',
	#superclass : 'Object',
	#instVars : [
		'tables',
		'firstChange',
		'changes',
		'isCompatible',
		'isComposed'
	],
	#classInstVars : [
		'nfc',
		'nfd',
		'nfkc',
		'nfkd'
	],
	#category : 'UnicodeSegmentation-Normalization',
	#package : 'UnicodeSegmentation-Normalization'
}

{ #category : 'accessing' }
UnicodeNormalizationForm class >> nfc [
	"Answer the Normalization Form C: canonical decomposition, then composition. Most texts are written in it."

	^ nfc ifNil: [
			  nfc := self new
				         setComposed: true
				         compatible: false
				         firstChange: 16r300
				         changes: UnicodeNormalizationTables notComposedFlag + UnicodeNormalizationTables joiningFlag ]
]

{ #category : 'accessing' }
UnicodeNormalizationForm class >> nfd [
	"Answer the Normalization Form D: canonical decomposition."

	^ nfd ifNil: [
			  nfd := self new
				         setComposed: false
				         compatible: false
				         firstChange: 16rC0
				         changes: UnicodeNormalizationTables canonicalFlag ]
]

{ #category : 'accessing' }
UnicodeNormalizationForm class >> nfkc [
	"Answer the Normalization Form KC: compatibility decomposition, then composition."

	^ nfkc ifNil: [
			  nfkc := self new
				          setComposed: true
				          compatible: true
				          firstChange: 16rA0
				          changes: UnicodeNormalizationTables notCompatibleComposedFlag + UnicodeNormalizationTables joiningFlag ]
]

{ #category : 'accessing' }
UnicodeNormalizationForm class >> nfkd [
	"Answer the Normalization Form KD: compatibility decomposition."

	^ nfkd ifNil: [
			  nfkd := self new
				          setComposed: false
				          compatible: true
				          firstChange: 16rA0
				          changes: UnicodeNormalizationTables compatibleFlag ]
]

{ #category : 'class initialization' }
UnicodeNormalizationForm class >> reset [
	"Forget the forms and their tables. The next text makes them again."

	nfc := nfd := nfkc := nfkd := nil.
	UnicodeNormalizationTables reset
]

{ #category : 'testing' }
UnicodeNormalizationForm >> excludes: codePoint [
	"Answer whether no text in this form has the character."

	| flags |
	flags := (tables propertyOf: codePoint) bitAnd: changes.
	^ flags ~= 0 and: [ flags ~= UnicodeNormalizationTables joiningFlag ]
]

{ #category : 'testing' }
UnicodeNormalizationForm >> isNormalized: aString [

	^ (self quickCheck: aString) ifNil: [ (self transform: aString) contents = aString ]
]

{ #category : 'normalizing' }
UnicodeNormalizationForm >> normalize: aString [
	"Answer aString itself when it is in this form already."

	| normalized |
	(self quickCheck: aString) == true ifTrue: [ ^ aString ].
	normalized := (self transform: aString) contents.
	^ normalized = aString
		  ifTrue: [ aString ]
		  ifFalse: [ normalized ]
]

{ #category : 'normalizing' }
UnicodeNormalizationForm >> normalize: aString originsIn: aBlock [
	"Answer aString in this form, and evaluate aBlock with a collection that has, for each character of the answer, the index in aString of the character that it comes from. A composed character comes from the letter, and not from the mark."

	| buffer |
	buffer := self transform: aString.
	aBlock value: buffer origins.
	^ buffer contents
]

{ #category : 'testing' }
UnicodeNormalizationForm >> quickCheck: aString [
	"UAX #15, section 9. Answer true when aString is in this form, false when it is not, and nil when only the normalization can tell. A character that can join the one before it makes the answer nil, but a later character can still make it false."

	| answer previous |
	(aString isByteString and: [ firstChange > 255 or: [ aString isAsciiString ] ]) ifTrue: [ ^ true ].
	answer := true.
	previous := 0.
	1 to: aString size do: [ :index |
			| codePoint |
			codePoint := aString basicAt: index.
			codePoint < firstChange
				ifTrue: [ previous := 0 ]
				ifFalse: [
						| property class |
						property := tables propertyOf: codePoint.
						(property anyMask: changes) ifTrue: [
								(property bitAnd: changes) = UnicodeNormalizationTables joiningFlag ifFalse: [ ^ false ].
								answer := nil ].
						class := property bitAnd: 255.
						(class < previous and: [ class > 0 ]) ifTrue: [ ^ false ].
						previous := class ] ].
	^ answer
]

{ #category : 'initialization' }
UnicodeNormalizationForm >> setComposed: composedBoolean compatible: compatibleBoolean firstChange: codePoint changes: flags [

	tables := UnicodeNormalizationTables default.
	isComposed := composedBoolean.
	isCompatible := compatibleBoolean.
	firstChange := codePoint.
	changes := flags
]

{ #category : 'private' }
UnicodeNormalizationForm >> transform: aString [

	| buffer flag |
	buffer := UnicodeNormalizationBuffer on: tables size: aString size + 8.
	flag := isCompatible
		        ifTrue: [ UnicodeNormalizationTables compatibleFlag ]
		        ifFalse: [ UnicodeNormalizationTables canonicalFlag ].
	1 to: aString size do: [ :index |
			| codePoint property |
			codePoint := aString basicAt: index.
			property := tables propertyOf: codePoint.
			(property anyMask: flag)
				ifTrue: [ tables decompositionOf: codePoint isCompatible: isCompatible do: [ :each | buffer add: each from: index ] ]
				ifFalse: [ buffer add: codePoint class: (property bitAnd: 255) from: index ] ].
	buffer orderMarks.
	isComposed ifTrue: [ buffer compose ].
	^ buffer
]
