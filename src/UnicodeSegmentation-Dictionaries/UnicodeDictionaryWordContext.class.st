"
I hold the rules for words that a dictionary completes. UAX #29 asks for other rules than the default ones in scripts such as Thai, Lao, Khmer and Burmese, and I have the ones of ICU: a character with the class SA in Line_Break is a letter for me, as if its Word_Break was ALetter.

So the default rules put a boundary between two Thai letters, and I put none: the dictionary adds the boundaries between words.

```smalltalk
| thai latin |
thai := UnicodeWordContext automaton classAt: 16r0E01. ""Other WordLike""
thai := UnicodeDictionaryWordContext automaton classAt: 16r0E01. ""ALetter WordLike""
latin := UnicodeDictionaryWordContext automaton classAt: $a codePoint. ""ALetter WordLike""
```
"
Class {
	#name : 'UnicodeDictionaryWordContext',
	#superclass : 'UnicodeWordContext',
	#category : 'UnicodeSegmentation-Dictionaries-Rules',
	#package : 'UnicodeSegmentation-Dictionaries',
	#tag : 'Rules'
}

{ #category : 'classes' }
UnicodeDictionaryWordContext class >> classForValues: values [
	"The marks of these scripts have a value of their own in Word_Break, and keep it."

	^ super classForValues: ((values first = #Other and: [ values last = #SA ])
			   ifTrue: [ values copyWithFirst: #ALetter ]
			   ifFalse: [ values ])
]

{ #category : 'classes' }
UnicodeDictionaryWordContext class >> propertyNames [

	^ super propertyNames copyWith: #Line_Break
]
