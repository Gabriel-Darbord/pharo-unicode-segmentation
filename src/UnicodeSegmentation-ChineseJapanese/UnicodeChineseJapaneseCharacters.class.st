"
I know what `UnicodeChineseJapaneseDictionary` needs to know about characters.

```smalltalk
| characters |
characters := UnicodeChineseJapaneseCharacters default.
characters property at: 16r4EAC. ""#Ideographic""
characters hasMapping: 16rFF76. ""true""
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

The words of the dictionary are written with the usual characters. So a text is compared with them in the normalization form NFKC, where a halfwidth or a circled character becomes the usual one. `UnicodeNormalizationForm` makes it, and `hasMapping:` tells which characters of a run change.

`UnicodeChineseJapaneseGenerator` writes my methods `packed` and `unicodeVersion` from files of the Unicode Character Database. The Unicode License V3 covers this data: see `data/LICENSE.txt` in the repository.
"
Class {
	#name : 'UnicodeChineseJapaneseCharacters',
	#superclass : 'Object',
	#instVars : [
		'property',
		'starts',
		'kinds'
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

	^ 'H4sIAAAAAAAAAL2SS0hUURjH+X/nO/c9D/OVo443w0fkIOSi6GGjBvYwMkGtFtXFmWZMnRGbaNGiKRShRQQVgUWKKESbEoK21aJFErSoqHAR4do2ErSQOjOKkNCiFvE7nP+9H+d89/+/5wTbkv2p+IX4mcPesJd7aG9LDw2lU+5BL5W4OOgeisXTiRFvONnf5x7xMt6Al/LcjnQq0ZO+FB90j2WS8RG3O5X0UrHBeMztSff3xWNHvZGBV6IlpIUaEYAsRRVeiDopqSgDExqAFVbih4CL+8Ao4yrok4k7gqcJ32zRTvMg4DWFSdoNHNJsQdH9qCRbszT/LMMHPddCEMY0h3phCxvBYM2eWlXSUI6CbYInZIldPKVnaZnpOrJ8mrgihJPOB4SKlYcyU4MkZvQwCZwCxE0E3VpTTdGq44048RDPm6LZGWT91efELKxlYAp4grbN8jL8dBszvQutS0TnF5newirZikLwLdXZVcltCxGK6tAteY0ER4TZ6WuKLKJ8tL6cAmyRMO7NgRz9xxWGngs7qVxIE5Uqk18+K+GF8ArEU6GVQhhbujJ7v8Oqo2ZRYJAe5q5Om2qai5wip9csG0c32kGkBjEc5UBHC5gMpRVgSJVNx3vCDNGOrFb5rvpAx76XsoFjToAC6ohqrMfYGQL5GtjUya9N4LNOBcInFsAOV/Auw9LqjTA5TH6z7iMZfvKJdtV1E3zCkSpzYsz48obcyWrciNDc7sASTxc+4K/2fK181Dp+dzvCZ7M/bXVi/4i+BtYVa/PfIfKoi6fQ1O8RuZIu1GWSvLokL6zIr/jNQE5ptcFGWLLxB9vqK3p+E68iFOvv+D+If90pNpCr/QL0CKMjNAQAAA=='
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

{ #category : 'testing' }
UnicodeChineseJapaneseCharacters >> hasMapping: codePoint [
	"Tell whether this is a character of a run that the form NFKC changes."

	^ (self kindOf: codePoint) anyMask: 16
]

{ #category : 'accessing' }
UnicodeChineseJapaneseCharacters >> kindOf: codePoint [
	"Answer the sum of: 1 for a character that a run can have; 2 for one that can start a run; 4 for one that is Katakana for the rules; 8 for a sound mark; 16 for one of a run that the form NFKC changes; 32 for one that belongs to the character before it; 64 for one that starts a gap; 128 for one that goes on with a gap."

	codePoint > 16r10FFFF ifTrue: [ ^ 0 ].
	^ kinds at: (starts at: (codePoint bitShift: -7) + 1) + (codePoint bitAnd: 127) + 1
]

{ #category : 'accessing' }
UnicodeChineseJapaneseCharacters >> property [
	"Answer the UnicodePropertyRuns with the value of each code point."

	^ property
]

{ #category : 'initialization' }
UnicodeChineseJapaneseCharacters >> setBytes: aByteArray [

	property := UnicodePropertyRuns readFrom: aByteArray readStream.
	self setKinds
]

{ #category : 'initialization' }
UnicodeChineseJapaneseCharacters >> setKinds [

	| all known first form |
	all := ByteArray new: 16r110000.
	first := 1.
	form := UnicodeNormalizationForm nfkc.
	property lastCodePointsDo: [ :last |
			| kind |
			kind := self valueOfKind: (property at: last).
			all from: first to: last + 1 put: kind.
			(kind anyMask: 1) ifTrue: [
				first to: last + 1 do: [ :index | (form excludes: index - 1) ifTrue: [ all at: index put: kind + 16 ] ] ].
			first := last + 2 ].
	#( 16rFF9E 16rFF9F 16r16FF0 16r16FF1 ) do: [ :codePoint | all at: codePoint + 1 put: ((all at: codePoint + 1) bitOr: 32) ].
	known := Dictionary new.
	starts := WordArray new: all size // 128.
	kinds := ByteArray streamContents: [ :stream |
			         1 to: starts size do: [ :index |
					         | block |
					         block := all copyFrom: index - 1 * 128 + 1 to: index * 128.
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
