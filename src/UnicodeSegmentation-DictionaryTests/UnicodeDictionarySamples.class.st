"
I make random paragraphs in a language that has a dictionary. The same seed gives the same paragraphs in every version of Pharo, as I have my own random numbers.

```smalltalk
| samples |
samples := UnicodeDictionarySamples for: UnicodeThaiDictionary default.
samples seed: 76.
samples nextParagraph.
```

A paragraph is of one of these kinds:

- words of the dictionary, one after the other;
- words, damaged words and characters of the script in any order;
- the same, with spaces, digits, punctuation, joiners, marks, emoji and other scripts between them;
- the same, with Chinese, Japanese, Korean and Burmese text too. A comparison without these dictionaries can then find what they change.
"
Class {
	#name : 'UnicodeDictionarySamples',
	#superclass : 'Object',
	#instVars : [
		'seed',
		'dictionary',
		'words',
		'characters'
	],
	#category : 'UnicodeSegmentation-DictionaryTests-Support',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
UnicodeDictionarySamples class >> for: aDictionary [

	^ self new setDictionary: aDictionary
]

{ #category : 'paragraphs' }
UnicodeDictionarySamples >> damage: aString [
	"Cut the end, or put another character of the script somewhere."

	| index |
	index := self nextInteger: aString size.
	^ (self nextInteger: 2) = 1
		  ifTrue: [ aString first: index ]
		  ifFalse: [ (aString first: index) , (self oneOf: characters) asString , (aString allButFirst: index) ]
]

{ #category : 'paragraphs' }
UnicodeDictionarySamples >> join: count of: aBlock [

	^ String streamContents: [ :stream | count timesRepeat: [ stream nextPutAll: aBlock value ] ]
]

{ #category : 'random' }
UnicodeDictionarySamples >> nextInteger: limit [
	"Answer a number from 1 to limit. The low bits of such a sequence are not random, so I do not use them."

	seed := seed * 1103515245 + 12345 bitAnd: 16r7FFFFFFF.
	^ (seed bitShift: -8) \\ limit + 1
]

{ #category : 'paragraphs' }
UnicodeDictionarySamples >> nextParagraph [

	| kind |
	kind := self nextInteger: 20.
	kind <= 7 ifTrue: [ ^ self join: 2 + (self nextInteger: 8) of: [ self oneOf: words ] ].
	kind <= 12 ifTrue: [ ^ self join: 1 + (self nextInteger: 6) of: [ self nextPart ] ].
	kind <= 19 ifTrue: [ ^ self join: 2 + (self nextInteger: 12) of: [ self nextPartOr: self otherTexts ] ].
	^ self join: 2 + (self nextInteger: 12) of: [ self nextPartOr: self textsWithOtherDictionaries ]
]

{ #category : 'paragraphs' }
UnicodeDictionarySamples >> nextPart [
	"Answer a word, a damaged word or some characters of the script."

	| kind |
	kind := self nextInteger: 10.
	kind <= 4 ifTrue: [ ^ self oneOf: words ].
	kind <= 7 ifTrue: [ ^ self damage: (self oneOf: words) ].
	^ self join: (self nextInteger: 8) of: [ (self oneOf: characters) asString ]
]

{ #category : 'paragraphs' }
UnicodeDictionarySamples >> nextPartOr: texts [

	^ (self nextInteger: 2) = 1
		  ifTrue: [ self nextPart ]
		  ifFalse: [ self oneOf: texts ]
]

{ #category : 'random' }
UnicodeDictionarySamples >> oneOf: aCollection [

	^ aCollection at: (self nextInteger: aCollection size)
]

{ #category : 'texts' }
UnicodeDictionarySamples >> otherTexts [
	"Answer what can stand between words: signs, spaces, joiners, marks, digits and scripts for which no implementation here has a dictionary."

	^ #( ' ' '  ' ', ' '. ' ' (' ') ' '(' ')' '/' '-' '_' '%' '!' ':' ';' '"' '''' '$' 'word' 'A' 'x.y' '12' '3.5' '1,000' '7' )
	  ,
		  (#( #( 9 ) #( 10 ) #( 13 10 ) #( 16rA0 ) #( 16rAD ) #( 16r201C ) #( 16r201D ) #( 16r2018 ) #( 16r2019 ) #( 16rAB ) #( 16rBB )
		      #( 16r2014 ) #( 16r2026 ) #( 16r200B ) #( 16r200C ) #( 16r200D ) #( 16r2060 ) #( 16r2028 ) #( 16rFFFC ) #( 16r301 )
		      #( 16r20D0 ) #( 16r1F600 ) #( 16r1F468 16r200D 16r1F469 ) #( 16r1F44D 16r1F3FD ) #( 16r1F1EB 16r1F1F7 )
		      #( 16r2764 16rFE0F ) #( 16r10330 16r10331 ) #( 16r1D7D8 ) #( 16r5D0 16r5D1 ) #( 16r5D0 16r22 16r5D1 )
		      #( 16r5D0 16r2D ) #( 16r628 16r64E ) #( 16r915 16r94D 16r937 ) #( 16r3B1 16r3B2 ) #( 16rE3F ) #( 16rE2F ) #( 16rE46 )
		      #( 16rE4F ) #( 16rE51 16rE52 ) #( 16rE5A ) #( 16rE01 16rE32 16rE23 ) #( 16rE44 16rE17 16rE22 ) #( 16rE31 ) #( 16rEC6 )
		      #( 16rED1 16rED2 ) #( 16rEA5 16rEB2 16rEA7 ) #( 16rE9E 16rEB2 16rEAA 16rEB2 ) #( 16rEB1 ) #( 16r17D4 ) #( 16r17D6 )
		      #( 16r17D7 ) #( 16r17D8 ) #( 16r17DB ) #( 16r17DC ) #( 16r17E1 16r17E2 ) #( 16r1781 16r17D2 16r1798 16r17C2 16r179A )
		      #( 16r1784 16r17B6 16r1799 ) #( 16r17B6 ) #( 16r1950 16r1951 ) #( 16r1A20 16r1A55 16r1A21 ) #( 16rA9E0 16rA9E1 ) )
			   collect: [ :each | self textFrom: each ])
]

{ #category : 'accessing' }
UnicodeDictionarySamples >> seed: anInteger [

	seed := anInteger
]

{ #category : 'initialization' }
UnicodeDictionarySamples >> setDictionary: aDictionary [

	dictionary := aDictionary.
	seed := 1.
	words := Array new: aDictionary words size streamContents: [ :stream | aDictionary words do: [ :each | stream nextPut: each ] ].
	characters := (aDictionary firstCodePoint to: aDictionary lastCodePoint)
		              select: [ :each | aDictionary includes: each ]
		              thenCollect: [ :each | each asCharacter ]
]

{ #category : 'texts' }
UnicodeDictionarySamples >> stringsThatAreNoWords: count [
	"Answer as many different strings. Each one is a word that I cut, or with one more character."

	| known strings |
	known := words asSet.
	strings := Set new: count.
	[ strings size < count ] whileTrue: [
			| string |
			string := self damage: (self oneOf: words).
			(known includes: string) ifFalse: [ strings add: string ] ].
	^ strings asArray
]

{ #category : 'texts' }
UnicodeDictionarySamples >> textFrom: codePoints [

	^ codePoints collect: [ :each | each asCharacter ] as: String
]

{ #category : 'texts' }
UnicodeDictionarySamples >> textsWithOtherDictionaries [
	"Answer texts in Chinese, Japanese, Korean and Burmese."

	^ #( ' ' 'word' '12' '_' ) , (#( #( 16r65E5 16r672C 16r8A9E ) #( 16r4E2D 16r56FD ) #( 16r3053 16r3093 16r306B 16r3061 16r306F )
	      #( 16r30AB 16r30BF 16r30AB 16r30CA ) #( 16r30FC ) #( 16rD55C 16rAD6D 16rC5B4 ) #( 16r301 ) #( 16r3001 ) #( 16r1006 16r103C
	         16r1014 16r103A 16r1019 16r102C 16r1005 16r102C ) #( 16r1005 16r102C 16r1021 16r102F 16r1015 16r103A )
	      #( 16r1041 16r1042 ) ) collect: [ :each | self textFrom: each ])
]

{ #category : 'accessing' }
UnicodeDictionarySamples >> words [

	^ words
]
