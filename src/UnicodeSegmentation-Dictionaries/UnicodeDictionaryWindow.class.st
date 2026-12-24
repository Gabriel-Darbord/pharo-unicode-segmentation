"
I answer questions about the boundaries near any index of a string that is cut with dictionaries.

A cut in a run of dictionary characters depends on all the cuts before it in this run. So I never start in the middle of a run: I go back to its start, once, and keep what I learn as my superclass does.

```smalltalk
| window |
window := UnicodeDictionaryWindow on: 'ภาษาไทยง่าย ok' automaton: UnicodeDictionaryWordContext automaton dictionaries: UnicodeDictionarySet loaded.
window boundaryBefore: 7. ""5""
window boundaryAfter: 5. ""8""
```
"
Class {
	#name : 'UnicodeDictionaryWindow',
	#superclass : 'UnicodeBoundaryWindow',
	#instVars : [
		'dictionaries'
	],
	#category : 'UnicodeSegmentation-Dictionaries-Boundaries',
	#package : 'UnicodeSegmentation-Dictionaries',
	#tag : 'Boundaries'
}

{ #category : 'instance creation' }
UnicodeDictionaryWindow class >> on: aString automaton: anAutomaton dictionaries: aDictionarySet [

	^ self new setString: aString automaton: anAutomaton dictionaries: aDictionarySet
]

{ #category : 'private' }
UnicodeDictionaryWindow >> newScanner [

	^ UnicodeDictionaryScanner on: string automaton: automaton dictionaries: dictionaries
]

{ #category : 'private' }
UnicodeDictionaryWindow >> resetAt: codePoint [
	"A run of dictionary characters must be read from its start."

	^ (dictionaries dictionaryFor: codePoint) ifNil: [ super resetAt: codePoint ] ifNotNil: [ 0 ]
]

{ #category : 'initialization' }
UnicodeDictionaryWindow >> setString: aString automaton: anAutomaton dictionaries: aDictionarySet [

	dictionaries := aDictionarySet.
	self setString: aString automaton: anAutomaton
]
