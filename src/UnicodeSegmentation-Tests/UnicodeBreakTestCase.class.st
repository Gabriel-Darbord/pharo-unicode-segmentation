"
I am one line of an official test file, such as `÷ 0020 × 0308 ÷ 0020 ÷`: a string, and for each index whether there is a boundary there.

`marks` has one more element than `string`: `marks at: 1` is about the start of the text, and the last one about its end. ÷ is a boundary and × is none.

```smalltalk
(UnicodeBreakTestCase fromLine: '÷ 0020 × 0308 ÷ 0020 ÷	# a comment') marks. ""#(true false true true)""
```
"
Class {
	#name : 'UnicodeBreakTestCase',
	#superclass : 'Object',
	#instVars : [
		'line',
		'string',
		'marks'
	],
	#category : 'UnicodeSegmentation-Tests-Support',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
UnicodeBreakTestCase class >> allIn: aFileReference [
	"Read every line that is not empty and not a comment."

	| lines |
	lines := aFileReference readStreamDo: [ :stream | stream contents lines ].
	^ lines reject: [ :each | each trimBoth isEmpty or: [ each first = $# ] ] thenCollect: [ :each | self fromLine: each ]
]

{ #category : 'instance creation' }
UnicodeBreakTestCase class >> fromLine: aString [

	^ self new setLine: aString
]

{ #category : 'accessing' }
UnicodeBreakTestCase >> boundaries [
	"Answer the indices of the boundaries. The first segment starts at 1, also where the file has × at the start, because no line ends there."

	^ (1 to: marks size) select: [ :index | index = 1 or: [ marks at: index ] ]
]

{ #category : 'private' }
UnicodeBreakTestCase >> isBreakMark: aString [

	aString = '÷' ifTrue: [ ^ true ].
	aString = '×' ifTrue: [ ^ false ].
	^ self error: 'Not a mark: ' , aString
]

{ #category : 'accessing' }
UnicodeBreakTestCase >> marks [

	^ marks
]

{ #category : 'printing' }
UnicodeBreakTestCase >> printOn: aStream [

	aStream nextPutAll: line
]

{ #category : 'initialization' }
UnicodeBreakTestCase >> setLine: aString [
	"The marks and the code points take turns."

	| tokens |
	line := aString.
	tokens := (aString copyUpTo: $#) substrings.
	marks := (1 to: tokens size by: 2) collect: [ :index | self isBreakMark: (tokens at: index) ].
	string := String withAll:
		          ((2 to: tokens size by: 2) collect: [ :index | (Integer readFrom: (tokens at: index) base: 16) asCharacter ])
]

{ #category : 'accessing' }
UnicodeBreakTestCase >> string [

	^ string
]
