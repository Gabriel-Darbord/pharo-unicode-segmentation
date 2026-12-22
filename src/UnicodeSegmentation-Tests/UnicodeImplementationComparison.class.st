"
I compare the boundaries of random strings with those another implementation finds. The page `docs/testing.md` says how to run the comparison, and what it has found.

I write the strings to a file. Each line has the letter of a kind (G for graphemes, W for words, S for sentences, L for lines) and the code points in hexadecimal. The characters come from every class of the kind, each class as often as another:

```smalltalk
UnicodeImplementationComparison new writeStrings: 100000 to: 'strings.txt' asFileReference
```

The other program answers a line for each line: the indices of the boundaries after the first, from 1 as in Pharo, and an exclamation mark after a mandatory line break. I answer the lines that differ:

```smalltalk
UnicodeImplementationComparison new differencesBetween: 'strings.txt' asFileReference and: 'answers.txt' asFileReference
```
"
Class {
	#name : 'UnicodeImplementationComparison',
	#superclass : 'Object',
	#instVars : [
		'random'
	],
	#category : 'UnicodeSegmentation-Tests-Comparison',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Comparison'
}

{ #category : 'comparing' }
UnicodeImplementationComparison >> answerFor: aLine [

	| kind string |
	kind := self kinds at: aLine first.
	string := aLine substrings allButFirst collect: [ :each | (Integer readFrom: each base: 16) asCharacter ] as: String.
	^ String streamContents: [ :stream |
			  (kind on: string) boundaries allButFirst
				  do: [ :boundary |
						  stream print: boundary.
						  (kind = UnicodeLines and: [ (kind on: string) isMandatoryBreak: boundary ]) ifTrue: [ stream nextPut: $! ] ]
				  separatedBy: [ stream space ] ]
]

{ #category : 'comparing' }
UnicodeImplementationComparison >> differencesBetween: strings and: answers [
	"Answer a line of text for each string with other boundaries here: its code points, the boundaries here and those of the answers."

	| here there |
	here := (strings readStreamDo: [ :stream | stream contents lines ]) collect: [ :each | each -> (self answerFor: each) ].
	there := answers readStreamDo: [ :stream | stream contents lines ].
	self assert: here size = there size.
	^ (1 to: here size) select: [ :index | (here at: index) value ~= (there at: index) ] thenCollect: [ :index |
			  '{1} | here {2} | there {3}' format: {
					  (here at: index) key.
					  (here at: index) value.
					  (there at: index) } ]
]

{ #category : 'initialization' }
UnicodeImplementationComparison >> initialize [

	super initialize.
	random := Random seed: 18
]

{ #category : 'accessing' }
UnicodeImplementationComparison >> kinds [

	^ Dictionary newFromPairs: {
			  $G.
			  UnicodeGraphemes.
			  $W.
			  UnicodeWords.
			  $S.
			  UnicodeSentences.
			  $L.
			  UnicodeLines }
]

{ #category : 'accessing' }
UnicodeImplementationComparison >> seed: anInteger [

	random := Random seed: anInteger
]

{ #category : 'private' }
UnicodeImplementationComparison >> withoutSurrogates: characters [
	"The other implementations read UTF-8, which has no surrogates."

	^ characters reject: [ :each | each codePoint between: 16rD800 and: 16rDFFF ]
]

{ #category : 'writing' }
UnicodeImplementationComparison >> writeStrings: count to: aFileReference [
	"Write as many strings for each kind, of 1 to 12 characters."

	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :stream |
			self kinds keysAndValuesDo: [ :letter :kind |
					| characters |
					characters := (UnicodeCharacterSamples forContext: kind contextClass) characters collect: [ :each |
						              self withoutSurrogates: each ].
					characters := characters reject: [ :each | each isEmpty ].
					count timesRepeat: [
							stream nextPut: letter.
							(random nextInteger: 12) timesRepeat: [
									stream
										space;
										nextPutAll: (((characters atRandom: random) atRandom: random) codePoint printStringBase: 16) ].
							stream lf ] ] ]
]
