"
I am what the rules of one segmentation need to know about the text before a position. My subclasses hold the rules of UAX #29 and UAX #14, each under the name the annex gives it.

I answer two questions about the next character, given as a `UnicodeBreakClass`:

- `verdictBefore:` says whether there is a boundary before it: #break, #join, or a `UnicodeBreakLookahead` when it depends on the characters after it;
- `after:` is the context after it.

Two contexts that decide the same way must be equal, so I keep nothing the rules do not ask for. There are then few contexts, and `UnicodeBreakAutomaton` asks each one about each class once, and keeps the answers in a table. So the rules can be written for the reader: their speed does not matter.

```smalltalk
| letter |
letter := UnicodeBreakClass named: #ALetter.
(UnicodeWordContext start after: letter) verdictBefore: letter. ""#join""
```

A subclass defines on its class side `propertyNames`, the properties it reads, and `classForValues:`, which makes a `UnicodeBreakClass` from their values.
"
Class {
	#name : 'UnicodeBreakContext',
	#superclass : 'Object',
	#instVars : [
		'previous'
	],
	#classInstVars : [
		'automaton'
	],
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
UnicodeBreakContext class >> automaton [
	"The tables made from my rules. The first segmentation that needs them makes them, and they are kept."

	^ automaton ifNil: [ automaton := UnicodeBreakAutomaton forContext: self ]
]

{ #category : 'classes' }
UnicodeBreakContext class >> classForValues: values [
	"Answer the UnicodeBreakClass of the characters with these values of my propertyNames."

	^ self subclassResponsibility
]

{ #category : 'classes' }
UnicodeBreakContext class >> classesOfSingleCharacters [
	"Answer the classes of the characters that a rule names, by code point. They win over classForValues:."

	^ Dictionary new
]

{ #category : 'classes' }
UnicodeBreakContext class >> propertyNames [
	"Answer the names of the properties that classForValues: takes, in the order of the values."

	^ self subclassResponsibility
]

{ #category : 'class initialization' }
UnicodeBreakContext class >> resetAutomata [
	"Forget the tables of every kind of segmentation: the next one that needs them makes them again. Send this after a change of the rules or of the data."

	<script>
	self allSubclassesDo: [ :each | each resetAutomaton ]
]

{ #category : 'class initialization' }
UnicodeBreakContext class >> resetAutomaton [

	automaton := nil
]

{ #category : 'instance creation' }
UnicodeBreakContext class >> start [
	"Answer the context at the start of a text."

	^ self new
]

{ #category : 'comparing' }
UnicodeBreakContext >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self species = anObject species and: [ self state = anObject state ]
]

{ #category : 'rules' }
UnicodeBreakContext >> after: aClass [
	"Answer the context after a character of this class."

	^ self subclassResponsibility
]

{ #category : 'comparing' }
UnicodeBreakContext >> hash [

	^ self state hash
]

{ #category : 'printing' }
UnicodeBreakContext >> printOn: aStream [

	super printOn: aStream.
	self state printElementsOn: aStream
]

{ #category : 'comparing' }
UnicodeBreakContext >> state [
	"Answer an array of all that I know. Contexts with equal states are equal."

	^ self subclassResponsibility
]

{ #category : 'rules' }
UnicodeBreakContext >> verdictBefore: aClass [
	"Answer #break when there is a boundary before a character of this class, #join when there is none, or a UnicodeBreakLookahead that decides."

	^ self subclassResponsibility
]
