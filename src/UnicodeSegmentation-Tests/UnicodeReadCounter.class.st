"
I stand for a string and count how many characters are read. The tests use me to check that a segmentation reads no more than it should, without a clock.

```smalltalk
| counter |
counter := UnicodeReadCounter on: 'Hello world'.
(UnicodeWords on: counter) first. ""'Hello'""
counter reads. ""6""
```
"
Class {
	#name : 'UnicodeReadCounter',
	#superclass : 'Object',
	#instVars : [
		'string',
		'reads'
	],
	#category : 'UnicodeSegmentation-Tests-Support',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
UnicodeReadCounter class >> on: aString [

	^ self new setString: aString
]

{ #category : 'accessing' }
UnicodeReadCounter >> at: anIndex [

	reads := reads + 1.
	^ string at: anIndex
]

{ #category : 'copying' }
UnicodeReadCounter >> copyFrom: start to: end [
	"A copy does not look at the characters."

	^ string copyFrom: start to: end
]

{ #category : 'testing' }
UnicodeReadCounter >> ifEmpty: aBlock [

	^ string isEmpty ifTrue: aBlock
]

{ #category : 'testing' }
UnicodeReadCounter >> isEmpty [

	^ string isEmpty
]

{ #category : 'testing' }
UnicodeReadCounter >> isNotEmpty [

	^ string isNotEmpty
]

{ #category : 'accessing' }
UnicodeReadCounter >> reads [

	^ reads
]

{ #category : 'initialization' }
UnicodeReadCounter >> setString: aString [

	string := aString.
	reads := 0
]

{ #category : 'accessing' }
UnicodeReadCounter >> size [

	^ string size
]
