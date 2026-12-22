"
I cut a string where a line can end. My rules are those of UAX #14, in `UnicodeLineContext`.

My segments are what must stay on one line. Each keeps the spaces and the line end that follow it:

```smalltalk
(UnicodeLines on: 'A well-known fact') asArray. ""#('A ' 'well-' 'known ' 'fact')""
```

A break is a boundary where a line ends. It is mandatory after a line end and at the end of the text, and allowed at the others. There is no break at the start of the text.

```smalltalk
| lines |
lines := UnicodeLines on: 'One two' , String lf , 'three'.
lines mandatoryBreaks. ""#(9 14)""
lines allowedBreaks. ""#(5)""
```

I have no dictionary and no rule for one language. Thai, Lao, Khmer and other scripts of the class SA need a dictionary to break between words. As UAX #14 asks without one, I treat their characters as letters, so a line breaks there only at spaces and at characters such as ZERO WIDTH SPACE.
"
Class {
	#name : 'UnicodeLines',
	#superclass : 'UnicodeSegmentation',
	#category : 'UnicodeSegmentation-Segments',
	#package : 'UnicodeSegmentation',
	#tag : 'Segments'
}

{ #category : 'accessing' }
UnicodeLines class >> contextClass [

	^ UnicodeLineContext
]

{ #category : 'breaks' }
UnicodeLines >> allowedBreaks [

	^ Array streamContents: [ :stream | self breaksDo: [ :index :isMandatory | isMandatory ifFalse: [ stream nextPut: index ] ] ]
]

{ #category : 'breaks' }
UnicodeLines >> breaksDo: aBlock [
	"Evaluate aBlock with the index of each break, in ascending order, and with true when it is mandatory."

	self boundariesDo: [ :index | index > 1 ifTrue: [ aBlock value: index value: (self mustBreakAt: index) ] ]
]

{ #category : 'breaks' }
UnicodeLines >> isAllowedBreak: anIndex [
	"Tell whether a line can end just before anIndex, but does not have to."

	^ (self isBreak: anIndex) and: [ (self mustBreakAt: anIndex) not ]
]

{ #category : 'breaks' }
UnicodeLines >> isBreak: anIndex [
	"Tell whether a line can or must end just before anIndex."

	^ anIndex > 1 and: [ self isBoundary: anIndex ]
]

{ #category : 'breaks' }
UnicodeLines >> isMandatoryBreak: anIndex [
	"Tell whether a line must end just before anIndex."

	^ (self isBreak: anIndex) and: [ self mustBreakAt: anIndex ]
]

{ #category : 'breaks' }
UnicodeLines >> mandatoryBreaks [

	^ Array streamContents: [ :stream | self breaksDo: [ :index :isMandatory | isMandatory ifTrue: [ stream nextPut: index ] ] ]
]

{ #category : 'breaks' }
UnicodeLines >> mustBreakAt: aBreak [
	"LB3 at the end of the text, LB4 and LB5 after a line end."

	^ aBreak > string size or: [ (self automaton classAt: (string at: aBreak - 1) asInteger) isAnyOf: #( BK CR LF NL ) ]
]
