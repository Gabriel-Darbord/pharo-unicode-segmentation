"
I give characters of each class of a segmentation, to make random strings.

I take the last code point of each run of each property, all code points of the first blocks, one code point in 31 of the others, and the characters that the rules name. So every combination of property values that a class stands for has a character.

```smalltalk
(UnicodeCharacterSamples forContext: UnicodeGraphemeContext) characters.
```
"
Class {
	#name : 'UnicodeCharacterSamples',
	#superclass : 'Object',
	#instVars : [
		'automaton',
		'singles'
	],
	#category : 'UnicodeSegmentation-Tests-Support',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
UnicodeCharacterSamples class >> forContext: aContextClass [

	^ self new setContext: aContextClass
]

{ #category : 'accessing' }
UnicodeCharacterSamples >> characters [
	"Answer a collection of characters for each class, in the order of the classes."

	| characters |
	characters := automaton classes collect: [ :each | OrderedCollection new ].
	self codePointsDo: [ :codePoint | (characters at: (automaton classNumberAt: codePoint)) add: codePoint asCharacter ].
	^ characters
]

{ #category : 'private' }
UnicodeCharacterSamples >> codePointsDo: aBlock [

	0 to: 16r3FFF do: aBlock.
	16r4000 to: 16r10FFFF by: 31 do: aBlock.
	UnicodeSegmentationData allProperties do: [ :each | each lastCodePointsDo: aBlock ].
	singles do: aBlock
]

{ #category : 'initialization' }
UnicodeCharacterSamples >> setContext: aContextClass [

	automaton := aContextClass automaton.
	singles := aContextClass classesOfSingleCharacters keys asArray sort
]
