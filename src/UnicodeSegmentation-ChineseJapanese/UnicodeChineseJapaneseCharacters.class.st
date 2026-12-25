"
I know what `UnicodeChineseJapaneseDictionary` needs to know about characters.

```smalltalk
| characters |
characters := UnicodeChineseJapaneseCharacters default.
characters property at: 16r4EAC. ""#Ideographic""
(characters normalize: 'ｶﾞ' from: 1 to: 2) = { 16r30AC } asOrderedCollection. ""true""
```

`property` gives one of these values to each code point:

- #Ideographic: the characters of the scripts Han and Hiragana;
- #Katakana: those of the script Katakana;
- #LongVowel: the two signs that make a vowel long. They are used in both scripts of Japanese;
- #VoicedMark: the two halfwidth marks that change the sound of the Katakana before them;
- #Hangul: the syllables of Korean;
- #Unhandled: a character that should be cut with a dictionary, and for which ICU has none, such as a Kana repeat mark or a letter of Tai Tham;
- #Common: another character that ICU passes over after an #Unhandled one;
- #Other.

A run of Chinese or Japanese is made of the first four. `kindOf:` gives a byte with a bit for each question about them. It finds it in two steps, as `UnicodeBreakAutomaton` does.

The words of the dictionary are written with the usual characters. So a text is compared with them in the normalization form NFKC, where a halfwidth or a circled character becomes the usual one. `mappings` has the code points of the characters that change, and `compositions` the Kana that a letter and a sound mark make together.

`UnicodeChineseJapaneseGenerator` writes my methods `packed` and `unicodeVersion` from files of the Unicode Character Database. The Unicode License V3 covers this data: see `data/LICENSE.txt` in the repository.
"
Class {
	#name : 'UnicodeChineseJapaneseCharacters',
	#superclass : 'Object',
	#instVars : [
		'property',
		'starts',
		'kinds',
		'mappings',
		'compositions'
	],
	#classInstVars : [
		'default'
	],
	#category : 'UnicodeSegmentation-ChineseJapanese',
	#package : 'UnicodeSegmentation-ChineseJapanese'
}

{ #category : 'accessing' }
UnicodeChineseJapaneseCharacters class >> default [
	"Answer the instance that every segmentation shares."

	^ default ifNil: [ default := self readFrom: self unpackedBytes ]
]

{ #category : 'generated data' }
UnicodeChineseJapaneseCharacters class >> packed [
	"UnicodeDictionaryGenerator writes this method."

	^ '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'
]

{ #category : 'instance creation' }
UnicodeChineseJapaneseCharacters class >> readFrom: aByteArray [
	"UnicodeChineseJapaneseGenerator>>characterBytes writes the bytes."

	^ self new setBytes: aByteArray
]

{ #category : 'class initialization' }
UnicodeChineseJapaneseCharacters class >> reset [
	"Forget the unpacked tables."

	default := nil
]

{ #category : 'generated data' }
UnicodeChineseJapaneseCharacters class >> unicodeVersion [
	"UnicodeDictionaryGenerator writes this method."

	^ '18.0.0'
]

{ #category : 'accessing' }
UnicodeChineseJapaneseCharacters class >> unpackedBytes [

	^ (GZipReadStream on: self packed base64Decoded) upToEnd asByteArray
]

{ #category : 'normalizing' }
UnicodeChineseJapaneseCharacters >> compose: aCodePoint with: aMark [
	"Answer the character that the two make together, or nil."

	^ compositions at: (aCodePoint bitShift: 16) + aMark ifAbsent: [ nil ]
]

{ #category : 'testing' }
UnicodeChineseJapaneseCharacters >> hasMapping: codePoint [
	"Tell whether the character changes when a text is normalized."

	^ (self kindOf: codePoint) anyMask: 16
]

{ #category : 'accessing' }
UnicodeChineseJapaneseCharacters >> kindOf: codePoint [
	"Answer the sum of: 1 for a character that a run can have; 2 for one that can start a run; 4 for one that is Katakana for the rules; 8 for a sound mark; 16 for one that a normalization changes; 32 for one that belongs to the character before it; 64 for one that starts a gap; 128 for one that goes on with a gap."

	codePoint > 16r10FFFF ifTrue: [ ^ 0 ].
	^ kinds at: (starts at: (codePoint bitShift: -7) + 1) + (codePoint bitAnd: 127) + 1
]

{ #category : 'accessing' }
UnicodeChineseJapaneseCharacters >> mappings [
	"Answer the code points that each character becomes, for those that change."

	^ mappings
]

{ #category : 'normalizing' }
UnicodeChineseJapaneseCharacters >> normalize: aString from: start to: end [
	"Answer the code points of this part in the form NFKC. Only the first character can be one that does not belong to the character before it. Marks come in the order of their combining class: the reading marks of Vietnamese ideographs have 6, and the sound marks have 8. A sound mark that makes no character with the letter stands alone, and so do those after it."

	| codePoint result reading sounds |
	codePoint := (aString at: start) asInteger.
	result := OrderedCollection withAll: (mappings at: codePoint ifAbsent: [ { codePoint } ]).
	reading := OrderedCollection new.
	sounds := OrderedCollection new.
	start + 1 to: end do: [ :index |
			codePoint := (aString at: index) asInteger.
			((self kindOf: codePoint) anyMask: 8)
				ifFalse: [ reading addLast: codePoint ]
				ifTrue: [
						| mark composed |
						mark := (mappings at: codePoint) first.
						composed := sounds isEmpty ifTrue: [ self compose: result last with: mark ].
						composed ifNil: [ sounds addLast: mark ] ifNotNil: [ result at: result size put: composed ] ] ].
	^ result , reading , sounds
]

{ #category : 'accessing' }
UnicodeChineseJapaneseCharacters >> property [
	"Answer the UnicodePropertyRuns with the value of each code point."

	^ property
]

{ #category : 'initialization' }
UnicodeChineseJapaneseCharacters >> setBytes: aByteArray [
	"After the property there are groups of numbers, each group after its size. The first of a group is a character, and the others are what it becomes. A group whose size has 128 more is a composition: a letter, a mark, and what they make."

	| stream |
	stream := aByteArray readStream.
	property := UnicodePropertyRuns readFrom: stream.
	mappings := Dictionary new.
	compositions := Dictionary new.
	[ stream atEnd ] whileFalse: [
			| size codePoints |
			size := stream next.
			codePoints := (1 to: (size bitAnd: 127)) collect: [ :each | UnicodePropertyRuns readIntegerFrom: stream ].
			size > 127
				ifTrue: [ compositions at: (codePoints first bitShift: 16) + codePoints second put: codePoints third ]
				ifFalse: [ mappings at: codePoints first put: codePoints allButFirst ] ].
	self setKinds
]

{ #category : 'initialization' }
UnicodeChineseJapaneseCharacters >> setKinds [

	| all known first |
	all := ByteArray new: 16r110000.
	first := 1.
	property lastCodePointsDo: [ :last |
			all from: first to: last + 1 put: (self valueOfKind: (property at: last)).
			first := last + 2 ].
	mappings keysDo: [ :codePoint | all at: codePoint + 1 put: ((all at: codePoint + 1) bitOr: 16) ].
	#( 16rFF9E 16rFF9F 16r16FF0 16r16FF1 ) do: [ :codePoint | all at: codePoint + 1 put: ((all at: codePoint + 1) bitOr: 32) ].
	known := Dictionary new.
	starts := WordArray new: all size // 128.
	kinds := ByteArray streamContents: [ :stream |
			         1 to: starts size do: [ :index |
					         | block |
					         block := all copyFrom: (index - 1) * 128 + 1 to: index * 128.
					         starts at: index put: (known at: block ifAbsentPut: [
								          stream nextPutAll: block.
								          stream position - 128 ]) ] ]
]

{ #category : 'private' }
UnicodeChineseJapaneseCharacters >> valueOfKind: aSymbol [
	"Answer the byte of kindOf: for a value of the property."

	aSymbol == #Ideographic ifTrue: [ ^ 1 + 2 ].
	aSymbol == #Katakana ifTrue: [ ^ 1 + 2 + 4 ].
	aSymbol == #LongVowel ifTrue: [ ^ 1 + 2 + 4 + 128 ].
	aSymbol == #VoicedMark ifTrue: [ ^ 1 + 8 + 128 ].
	aSymbol == #Unhandled ifTrue: [ ^ 64 + 128 ].
	aSymbol == #Common ifTrue: [ ^ 128 ].
	^ 0
]
