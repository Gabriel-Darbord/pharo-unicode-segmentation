"
I make random paragraphs of Chinese or of Japanese. Both languages have one dictionary. For Japanese I take its words that have a Kana, and for Chinese the others.

```smalltalk
| samples |
samples := UnicodeChineseJapaneseSamples japanese.
samples seed: 96.
samples nextParagraph.
```

Beside words and damaged words, my parts are characters of the groups that ICU treats in their own ways: ideographs of any plane, Hiragana, Katakana, halfwidth Katakana with their marks, characters that a normalization changes, and marks. `groups` has the characters of each group.
"
Class {
	#name : 'UnicodeChineseJapaneseSamples',
	#superclass : 'UnicodeDictionarySamples',
	#instVars : [
		'groups'
	],
	#category : 'UnicodeSegmentation-DictionaryTests-Support',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
UnicodeChineseJapaneseSamples class >> chinese [

	^ (self for: UnicodeChineseJapaneseDictionary default) selectWords: [ :word | (self hasKana: word) not ]
]

{ #category : 'private' }
UnicodeChineseJapaneseSamples class >> hasKana: aString [

	^ aString anySatisfy: [ :each | each asInteger between: 16r3041 and: 16r30FF ]
]

{ #category : 'instance creation' }
UnicodeChineseJapaneseSamples class >> japanese [

	^ (self for: UnicodeChineseJapaneseDictionary default) selectWords: [ :word | self hasKana: word ]
]

{ #category : 'initialization' }
UnicodeChineseJapaneseSamples >> intervals: intervals [

	^ (intervals flatCollect: [ :each | each asArray ])
		  select: [ :each | dictionary includes: each ]
		  thenCollect: [ :each | each asCharacter ]
]

{ #category : 'paragraphs' }
UnicodeChineseJapaneseSamples >> nextPart [
	"Answer a word, a damaged word, or some characters of one group. A group of Katakana can be longer than the ones that ICU takes as a word."

	| kind group |
	kind := self nextInteger: 10.
	kind <= 4 ifTrue: [ ^ self oneOf: words ].
	kind <= 6 ifTrue: [ ^ self damage: (self oneOf: words) ].
	kind = 7 ifTrue: [ ^ self join: (self nextInteger: 8) of: [ (self oneOf: characters) asString ] ].
	group := self oneOf: groups.
	^ self
		  join: (self nextInteger: ((self nextInteger: 8) = 1
					    ifTrue: [ 25 ]
					    ifFalse: [ 6 ]))
		  of: [ (self oneOf: group) asString ]
]

{ #category : 'texts' }
UnicodeChineseJapaneseSamples >> otherTexts [
	"The dictionaries of the other languages are there too."

	^ super otherTexts , self textsWithOtherDictionaries
	  , (#( #( 16r3000 ) #( 16r3001 ) #( 16r3002 ) #( 16r300C ) #( 16r300D ) #( 16r30FB ) #( 16r30FC ) #( 16rFF70 ) #( 16r3031 )
		      #( 16r3033 16r3035 ) #( 16r309B ) #( 16r309C 16r30FC ) #( 16r30A0 ) #( 16r3099 ) #( 16r309A ) #( 16r1A20 16r5F 16r30FC )
		      #( 16r3031 16r5F 16r35 16r5F 16r30FC ) #( 16rFF11 16rFF12 ) #( 16rFF21 16rFF22 ) #( 16rFF3F ) #( 16rFE00 ) #( 16r16FF0 )
		      #( 16r1F200 ) #( 16r200D 16r1F200 ) #( 16r110BD 16r30AB ) ) collect: [ :each | self textFrom: each ])
]

{ #category : 'initialization' }
UnicodeChineseJapaneseSamples >> selectWords: aBlock [

	words := words select: aBlock
]

{ #category : 'initialization' }
UnicodeChineseJapaneseSamples >> setDictionary: aDictionary [

	dictionary := aDictionary.
	seed := 1.
	words := Array
		         new: aDictionary words size
		         streamContents: [ :stream | aDictionary words keysAndValuesDo: [ :word :cost | stream nextPut: word ] ].
	characters := self intervals: { (16r2E80 to: aDictionary lastCodePoint) }.
	groups := {
		          (self intervals: { (16r4E00 to: 16r5FFF) }).
		          (self intervals: { (16r3041 to: 16r309F) }).
		          (self intervals: {
				           (16r30A1 to: 16r30FF).
				           (16r31F0 to: 16r31FF) }).
		          (self textFrom:
			           (16rFF66 to: 16rFF9F) , #( 16rFF9E 16rFF9F 16rFF9E 16rFF9F 16rFF9E 16rFF9F 16rFF9E 16rFF9F 16r30CF 16r30AB 16r304B )).
		          ((0 to: 16r10FFFF)
			           select: [ :each | aDictionary characters hasMapping: each ]
			           thenCollect: [ :each | each asCharacter ]).
		          (self textFrom: #( 16rFF9E 16rFF9F 16r16FF0 16r16FF1 16r4E00 16r30CF 16rFF8A 16r306F )) }
]
