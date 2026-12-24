"
I cut a string into words as `UnicodeWords` does, and I look up in dictionaries the words of languages that put nothing between them: Thai, Lao, Khmer, Burmese, Chinese and Japanese.

```smalltalk
(UnicodeDictionaryWords on: 'ภาษาไทยง่าย ok') asArray. ""#('ภาษา' 'ไทย' 'ง่าย' ' ' 'ok')""
(UnicodeDictionaryWords on: 'ภาษาไทยง่าย ok') words. ""#('ภาษา' 'ไทย' 'ง่าย' 'ok')""
(UnicodeDictionaryWords on: 'ภาษาไทยง่าย ok') segmentAt: 6. ""'ไทย'""
```

I use the dictionary of each language that is loaded in the image. To use only some, name them:

```smalltalk
(UnicodeDictionaryWords on: 'ภาษาไทย' dictionaries: { UnicodeThaiDictionary default }) asArray. ""#('ภาษา' 'ไทย')""
```

A run of characters of such a script that has no dictionary here is one segment. My rules are in `UnicodeDictionaryWordContext`, and in `UnicodeChineseJapaneseWordContext` when I have the dictionary of these languages.
"
Class {
	#name : 'UnicodeDictionaryWords',
	#superclass : 'UnicodeWords',
	#instVars : [
		'dictionaries'
	],
	#category : 'UnicodeSegmentation-Dictionaries-Segments',
	#package : 'UnicodeSegmentation-Dictionaries',
	#tag : 'Segments'
}

{ #category : 'accessing' }
UnicodeDictionaryWords class >> contextClass [

	^ UnicodeDictionaryWordContext
]

{ #category : 'instance creation' }
UnicodeDictionaryWords class >> on: aString [
	"Use every dictionary that is loaded in the image."

	^ (super on: aString) setDictionaries: UnicodeDictionarySet loaded
]

{ #category : 'instance creation' }
UnicodeDictionaryWords class >> on: aString dictionaries: aCollection [
	"aCollection has instances of UnicodeDictionary."

	^ (super on: aString) setDictionaries: (UnicodeDictionarySet withAll: aCollection)
]

{ #category : 'accessing' }
UnicodeDictionaryWords >> automaton [
	"The rules can depend on the dictionaries."

	^ dictionaries wordContextClass automaton
]

{ #category : 'private' }
UnicodeDictionaryWords >> newScanner [

	^ UnicodeDictionaryScanner on: string automaton: self automaton dictionaries: dictionaries
]

{ #category : 'private' }
UnicodeDictionaryWords >> newWindow [

	^ UnicodeDictionaryWindow on: string automaton: self automaton dictionaries: dictionaries
]

{ #category : 'initialization' }
UnicodeDictionaryWords >> setDictionaries: aDictionarySet [

	dictionaries := aDictionarySet
]
