"
I am a class of characters that the rules of one segmentation treat alike.

`name` is a value of the property the segmentation is about, such as #Extend for Grapheme_Cluster_Break or #QU for Line_Break. `traits` holds what else the rules ask about a character, such as #EastAsian or #Consonant.

```smalltalk
| wideBracket |
wideBracket := UnicodeBreakClass named: #OP traits: #( EastAsian ).
wideBracket isAnyOf: #( OP CL ). ""true""
wideBracket has: #EastAsian. ""true""
```
"
Class {
	#name : 'UnicodeBreakClass',
	#superclass : 'Object',
	#instVars : [
		'name',
		'traits'
	],
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'instance creation' }
UnicodeBreakClass class >> named: aSymbol [

	^ self named: aSymbol traits: #(  )
]

{ #category : 'instance creation' }
UnicodeBreakClass class >> named: aSymbol traits: symbols [

	^ self new setName: aSymbol traits: symbols
]

{ #category : 'comparing' }
UnicodeBreakClass >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self species = anObject species ifFalse: [ ^ false ].
	^ name = anObject name and: [ traits = anObject traits ]
]

{ #category : 'testing' }
UnicodeBreakClass >> has: aTrait [

	^ traits includes: aTrait
]

{ #category : 'comparing' }
UnicodeBreakClass >> hash [

	^ name hash bitXor: traits hash
]

{ #category : 'testing' }
UnicodeBreakClass >> is: aSymbol [

	^ name == aSymbol
]

{ #category : 'testing' }
UnicodeBreakClass >> isAnyOf: symbols [

	^ symbols includes: name
]

{ #category : 'accessing' }
UnicodeBreakClass >> name [

	^ name
]

{ #category : 'printing' }
UnicodeBreakClass >> printOn: aStream [

	aStream nextPutAll: name.
	traits do: [ :each |
			aStream
				space;
				nextPutAll: each ]
]

{ #category : 'initialization' }
UnicodeBreakClass >> setName: aSymbol traits: symbols [

	name := aSymbol.
	traits := symbols asArray
]

{ #category : 'accessing' }
UnicodeBreakClass >> traits [

	^ traits
]
