"
I know what each character becomes when a text is normalized. All the forms share one instance of me, made from `UnicodeNormalizationData` when it is first needed.

```smalltalk
UnicodeNormalizationTables default combiningClassOf: 16r301. ""230""
```

pages: one number for each code point, in pages of 128. Equal pages are one object. The lowest eight bits of a number are the combining class, the next ones are my flags, and the rest is a place in `parts`, or 0.
lastCodePoint: the last code point of the pages. Nothing changes after it.
parts: the decompositions, complete, one after the other. At the place of a character there are the size of its canonical decomposition and its code points, then the same for the compatibility decomposition. A second size of 0 says that the two are the same.
compositions: the character that two others make together. The key has the code points of both.

The syllables of Korean have flags and no place: the Unicode Standard, section 3.12, gives their arithmetic.
"
Class {
	#name : 'UnicodeNormalizationTables',
	#superclass : 'Object',
	#instVars : [
		'pages',
		'lastCodePoint',
		'parts',
		'compositions'
	],
	#classVars : [
		'CanonicalFlag',
		'CompatibleFlag',
		'JoiningFlag',
		'NotCompatibleComposedFlag',
		'NotComposedFlag'
	],
	#classInstVars : [
		'default'
	],
	#category : 'UnicodeSegmentation-Normalization',
	#package : 'UnicodeSegmentation-Normalization'
}

{ #category : 'constants' }
UnicodeNormalizationTables class >> canonicalFlag [
	"The character has a canonical decomposition, so no text in NFD has it."

	^ CanonicalFlag
]

{ #category : 'constants' }
UnicodeNormalizationTables class >> compatibleFlag [
	"No text in NFKD has the character."

	^ CompatibleFlag
]

{ #category : 'accessing' }
UnicodeNormalizationTables class >> default [
	"Answer the instance that all the forms share."

	^ default ifNil: [ default := self new readFrom: UnicodeNormalizationData integers ]
]

{ #category : 'class initialization' }
UnicodeNormalizationTables class >> initialize [

	CanonicalFlag := 16r100.
	CompatibleFlag := 16r200.
	NotComposedFlag := 16r400.
	NotCompatibleComposedFlag := 16r800.
	JoiningFlag := 16r1000
]

{ #category : 'constants' }
UnicodeNormalizationTables class >> joiningFlag [
	"The character can make one character with another before it."

	^ JoiningFlag
]

{ #category : 'constants' }
UnicodeNormalizationTables class >> notCompatibleComposedFlag [
	"No text in NFKC has the character."

	^ NotCompatibleComposedFlag
]

{ #category : 'constants' }
UnicodeNormalizationTables class >> notComposedFlag [
	"No text in NFC has the character."

	^ NotComposedFlag
]

{ #category : 'class initialization' }
UnicodeNormalizationTables class >> reset [
	"Forget the tables. The next text makes them again."

	default := nil
]

{ #category : 'accessing' }
UnicodeNormalizationTables >> combiningClassOf: codePoint [
	"Answer the property Canonical_Combining_Class: 0 for a letter, more for a mark that moves among other marks."

	^ (self propertyOf: codePoint) bitAnd: 255
]

{ #category : 'initialization' }
UnicodeNormalizationTables >> complete: codePoint from: steps [

	^ steps
		  at: codePoint
		  ifPresent: [ :step | step flatCollect: [ :each | self complete: each from: steps ] ]
		  ifAbsent: [ { codePoint } ]
]

{ #category : 'initialization' }
UnicodeNormalizationTables >> compose: codePoint with: another into: composite [

	compositions at: (self keyOf: codePoint with: another) put: composite.
	self propertyOf: another add: JoiningFlag
]

{ #category : 'accessing' }
UnicodeNormalizationTables >> compositionOf: codePoint with: another [
	"Answer the one character for both, or nil."

	((codePoint between: 16r1100 and: 16r1112) and: [ another between: 16r1161 and: 16r1175 ]) ifTrue: [
		^ 16rAC00 + (codePoint - 16r1100 * 588) + (another - 16r1161 * 28) ].
	((codePoint between: 16rAC00 and: 16rD7A3) and: [ codePoint - 16rAC00 \\ 28 = 0 and: [ another between: 16r11A8 and: 16r11C2 ] ])
		ifTrue: [ ^ codePoint + another - 16r11A7 ].
	^ compositions at: (self keyOf: codePoint with: another) ifAbsent: [ nil ]
]

{ #category : 'accessing' }
UnicodeNormalizationTables >> decompositionOf: codePoint isCompatible: aBoolean do: aBlock [
	"Evaluate aBlock with each code point of the complete decomposition. The character must have the flag for it."

	| place |
	place := (self propertyOf: codePoint) bitShift: -13.
	place = 0 ifTrue: [ ^ self syllable: codePoint - 16rAC00 do: aBlock ].
	aBoolean ifTrue: [
			| other |
			other := place + (parts at: place) + 1.
			(parts at: other) = 0 ifFalse: [ place := other ] ].
	place + 1 to: place + (parts at: place) do: [ :index | aBlock value: (parts at: index) ]
]

{ #category : 'initialization' }
UnicodeNormalizationTables >> flagsFor: canonical compatible: compatible of: codePoint isComposite: aBoolean [
	"Answer the flags of a character with a decomposition. `compatible` is empty when it is the same as `canonical`. A composite joins the character before it when its first part does. Unicode has one such character, in the script Kirat Rai."

	| flags |
	flags := CompatibleFlag.
	canonical first = codePoint ifFalse: [
			flags := flags + CanonicalFlag + (aBoolean
				          ifTrue: [ (self propertyOf: canonical first) bitAnd: JoiningFlag ]
				          ifFalse: [ NotComposedFlag ]) ].
	^ (aBoolean and: [ compatible isEmpty ])
		  ifTrue: [ flags ]
		  ifFalse: [ flags + NotCompatibleComposedFlag ]
]

{ #category : 'private' }
UnicodeNormalizationTables >> keyOf: codePoint with: another [

	^ (codePoint bitShift: 21) + another
]

{ #category : 'accessing' }
UnicodeNormalizationTables >> propertyOf: codePoint [
	"Answer the combining class, the flags and the place of the decomposition, in one number."

	^ codePoint > lastCodePoint
		  ifTrue: [ 0 ]
		  ifFalse: [ (pages at: (codePoint bitShift: -7) + 1) at: (codePoint bitAnd: 127) + 1 ]
]

{ #category : 'initialization' }
UnicodeNormalizationTables >> propertyOf: codePoint add: aNumber [

	| index page |
	index := (codePoint bitShift: -7) + 1.
	page := pages at: index.
	page == pages last ifTrue: [ pages at: index put: (page := WordArray new: 128) ].
	page at: (codePoint bitAnd: 127) + 1 put: ((self propertyOf: codePoint) bitOr: aNumber)
]

{ #category : 'initialization' }
UnicodeNormalizationTables >> readClassesFrom: integers [

	| last |
	last := 0.
	integers next timesRepeat: [
			| first class |
			first := last + integers next.
			last := first + integers next.
			class := integers next.
			first to: last do: [ :codePoint | self propertyOf: codePoint add: class ] ]
]

{ #category : 'initialization' }
UnicodeNormalizationTables >> readDecompositionsFrom: integers [
	"The two dictionaries have the decompositions of one step."

	| canonical compatible codePoint |
	canonical := Dictionary new.
	compatible := Dictionary new.
	codePoint := 0.
	[ integers atEnd ] whileFalse: [
			| header step |
			codePoint := codePoint + integers next.
			header := integers next.
			step := integers next: header // 4.
			compatible at: codePoint put: step.
			(header anyMask: 2) ifFalse: [ canonical at: codePoint put: step ].
			(header anyMask: 3) ifFalse: [ self compose: step first with: step last into: codePoint ] ].
	self setCanonical: canonical compatible: compatible
]

{ #category : 'initialization' }
UnicodeNormalizationTables >> readFrom: integers [
	"The stream has what the comment of UnicodeNormalizationData describes. The last page stays empty, and every page is that one until a character has something to say."

	pages := Array new: 16r600 withAll: (WordArray new: 128).
	lastCodePoint := pages size * 128 - 1.
	compositions := Dictionary new.
	self
		readClassesFrom: integers;
		readDecompositionsFrom: integers;
		setSyllables;
		sharePages
]

{ #category : 'initialization' }
UnicodeNormalizationTables >> setCanonical: canonical compatible: compatible [

	| composites |
	composites := compositions values asSet.
	parts := WordArray streamContents: [ :stream |
			         compatible keysDo: [ :codePoint |
					         | full fullCompatible flags |
					         full := self complete: codePoint from: canonical.
					         fullCompatible := self complete: codePoint from: compatible.
					         full = fullCompatible ifTrue: [ fullCompatible := #(  ) ].
					         flags := self
						                  flagsFor: full
						                  compatible: fullCompatible
						                  of: codePoint
						                  isComposite: (composites includes: codePoint).
					         self propertyOf: codePoint add: (stream position + 1 bitShift: 13) + flags.
					         stream
						         nextPut: full size;
						         nextPutAll: full;
						         nextPut: fullCompatible size;
						         nextPutAll: fullCompatible ] ]
]

{ #category : 'initialization' }
UnicodeNormalizationTables >> setSyllables [

	16rAC00 to: 16rD7A3 do: [ :codePoint | self propertyOf: codePoint add: CanonicalFlag + CompatibleFlag ].
	16r1161 to: 16r1175 do: [ :codePoint | self propertyOf: codePoint add: JoiningFlag ].
	16r11A8 to: 16r11C2 do: [ :codePoint | self propertyOf: codePoint add: JoiningFlag ]
]

{ #category : 'initialization' }
UnicodeNormalizationTables >> sharePages [

	| known |
	known := Dictionary new.
	pages := pages collect: [ :page | known at: page ifAbsentPut: [ page ] ]
]

{ #category : 'private' }
UnicodeNormalizationTables >> syllable: index do: aBlock [

	aBlock
		value: 16r1100 + (index // 588);
		value: 16r1161 + (index \\ 588 // 28).
	index \\ 28 = 0 ifFalse: [ aBlock value: 16r11A7 + (index \\ 28) ]
]
