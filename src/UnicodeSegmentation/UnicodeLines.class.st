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

In Chinese and Japanese, there are strict, normal and loose rules. `on:locale:style:` takes them for one locale, and `UnicodeLineRules` says which ones there are:

```smalltalk
(UnicodeLines on: 'やっぱり' locale: 'ja' style: #strict) asArray. ""#('やっ' 'ぱ' 'り')""
(UnicodeLines on: 'やっぱり' locale: 'ja' style: #normal) asArray. ""#('や' 'っ' 'ぱ' 'り')""
```

I have no dictionary. Thai, Lao, Khmer and other scripts of the class SA need a dictionary to break between words. As UAX #14 asks without one, I treat their characters as letters, so a line breaks there only at spaces and at characters such as ZERO WIDTH SPACE. For Thai, Lao, Khmer and Burmese, `UnicodeDictionaryLines` also breaks between words. It is in the optional package `UnicodeSegmentation-Dictionaries`.
"
Class {
	#name : 'UnicodeLines',
	#superclass : 'UnicodeSegmentation',
	#instVars : [
		'rules'
	],
	#category : 'UnicodeSegmentation-Segments',
	#package : 'UnicodeSegmentation',
	#tag : 'Segments'
}

{ #category : 'accessing' }
UnicodeLines class >> contextClass [

	^ UnicodeLineContext
]

{ #category : 'instance creation' }
UnicodeLines class >> on: aString locale: aLanguageTag style: aSymbol [
	"aSymbol is #strict, #normal, #loose, or #default for what ICU takes in this locale. The locale is a language tag, such as ja or zh-Hant."

	^ self on: aString rules: (UnicodeLineRules locale: aLanguageTag style: aSymbol)
]

{ #category : 'instance creation' }
UnicodeLines class >> on: aString rules: someRules [
	"someRules is an instance of UnicodeLineRules, which many strings can share."

	^ (self on: aString) setRules: someRules
]

{ #category : 'breaks' }
UnicodeLines >> allowedBreaks [

	^ Array streamContents: [ :stream | self breaksDo: [ :index :isMandatory | isMandatory ifFalse: [ stream nextPut: index ] ] ]
]

{ #category : 'private' }
UnicodeLines >> automaton [

	^ rules ifNil: [ super automaton ] ifNotNil: [ rules automaton ]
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

{ #category : 'wrapping' }
UnicodeLines >> lastVisibleFrom: end downTo: start [
	"Answer the index of the last character that is not a space nor a line end, or start - 1 when there is none."

	end to: start by: -1 do: [ :index | ((self classAt: index) isAnyOf: #( SP BK CR LF NL )) ifFalse: [ ^ index ] ].
	^ start - 1
]

{ #category : 'breaks' }
UnicodeLines >> mandatoryBreaks [

	^ Array streamContents: [ :stream | self breaksDo: [ :index :isMandatory | isMandatory ifTrue: [ stream nextPut: index ] ] ]
]

{ #category : 'private' }
UnicodeLines >> mustBreakAt: aBreak [
	"LB3 at the end of the text, LB4 and LB5 after a line end."

	^ aBreak > string size or: [ (self classAt: aBreak - 1) isAnyOf: #( BK CR LF NL ) ]
]

{ #category : 'accessing' }
UnicodeLines >> rules [
	"Answer the UnicodeLineRules that I follow."

	^ rules ifNil: [ UnicodeLineRules default ]
]

{ #category : 'initialization' }
UnicodeLines >> setRules: someRules [

	rules := someRules
]

{ #category : 'wrapping' }
UnicodeLines >> wrapIntervalsTo: aWidth measuredBy: aBlock [
	"Answer the same lines as intervals of indices of my string. Together they hold every index, those of the spaces and line ends included."

	^ (UnicodeLineWrapper on: self width: aWidth measuredBy: aBlock) intervals
]

{ #category : 'wrapping' }
UnicodeLines >> wrapTo: aWidth measuredBy: aBlock [
	"Answer the lines of a paragraph with this width, in an array of strings. aBlock takes a string and answers its width. The lines come without the spaces and the line end after them."

	^ (UnicodeLineWrapper on: self width: aWidth measuredBy: aBlock) strings
]
