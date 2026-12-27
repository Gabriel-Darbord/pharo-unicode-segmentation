"
I cut a string where a line can end, as `UnicodeLines` does, and also between the words of Thai, Lao, Khmer and Burmese text, which I look up in dictionaries.

```smalltalk
(UnicodeDictionaryLines on: 'ภาษาไทยง่าย ok') asArray. ""#('ภาษา' 'ไทย' 'ง่าย ' 'ok')""
(UnicodeDictionaryLines on: 'ภาษาไทยง่าย ok') wrapTo: 8 measuredBy: [ :text | text size ]. ""#('ภาษาไทย' 'ง่าย ok')""
```

The rules are those of UAX #14, in `UnicodeLineContext`. A dictionary only adds breaks inside of a run of characters of its script. What is allowed between such a run and what stands around it, such as a digit, a bracket or a no-break space, is for the rules to say.

The dictionary of Chinese and Japanese changes nothing here: the rules allow a break between almost any two of their characters.

I use the dictionary of each language that is loaded in the image. `on:dictionaries:` takes the ones to use.
"
Class {
	#name : 'UnicodeDictionaryLines',
	#superclass : 'UnicodeLines',
	#instVars : [
		'dictionaries'
	],
	#category : 'UnicodeSegmentation-Dictionaries-Segments',
	#package : 'UnicodeSegmentation-Dictionaries',
	#tag : 'Segments'
}

{ #category : 'instance creation' }
UnicodeDictionaryLines class >> on: aString [
	"Use every dictionary that is loaded in the image."

	^ (super on: aString) setDictionaries: UnicodeDictionarySet loaded
]

{ #category : 'instance creation' }
UnicodeDictionaryLines class >> on: aString dictionaries: aCollection [
	"aCollection has instances of UnicodeDictionary."

	^ (super on: aString) setDictionaries: (UnicodeDictionarySet withAll: aCollection)
]

{ #category : 'instance creation' }
UnicodeDictionaryLines class >> on: aString dictionaries: aCollection rules: someRules [
	"aCollection has instances of UnicodeDictionary, and someRules is an instance of UnicodeLineRules."

	^ (self on: aString dictionaries: aCollection) setRules: someRules
]

{ #category : 'private' }
UnicodeDictionaryLines >> newScanner [

	^ UnicodeDictionaryScanner on: string automaton: self automaton dictionaries: dictionaries
]

{ #category : 'private' }
UnicodeDictionaryLines >> newWindow [

	^ UnicodeDictionaryWindow on: string automaton: self automaton dictionaries: dictionaries
]

{ #category : 'initialization' }
UnicodeDictionaryLines >> setDictionaries: aDictionarySet [

	dictionaries := aDictionarySet forLines
]
