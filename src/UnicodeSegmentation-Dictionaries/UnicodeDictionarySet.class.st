"
I am the dictionaries of one segmentation. I find the one for a character.

```smalltalk
| set |
set := UnicodeDictionarySet withAll: { UnicodeThaiDictionary default. UnicodeLaoDictionary default }.
set dictionaryFor: 16r0E01. ""an UnicodeThaiDictionary""
set dictionaryFor: $a codePoint. ""nil""
```

`UnicodeDictionarySet loaded` has a dictionary for each language that is in the image.

`first` and `last` are the bounds of the code points of all my dictionaries. Most characters of other scripts are outside of them, so I answer nil fast.
"
Class {
	#name : 'UnicodeDictionarySet',
	#superclass : 'Object',
	#instVars : [
		'dictionaries',
		'first',
		'last'
	],
	#category : 'UnicodeSegmentation-Dictionaries-Words',
	#package : 'UnicodeSegmentation-Dictionaries',
	#tag : 'Words'
}

{ #category : 'instance creation' }
UnicodeDictionarySet class >> loaded [
	"Answer a dictionary for each language whose package is in the image."

	^ self withAll: (UnicodeDictionary allSubclasses reject: [ :each | each isAbstract ] thenCollect: [ :each | each default ])
]

{ #category : 'instance creation' }
UnicodeDictionarySet class >> withAll: aCollection [
	"aCollection has instances of UnicodeDictionary."

	^ self new setDictionaries: aCollection
]

{ #category : 'accessing' }
UnicodeDictionarySet >> dictionaries [

	^ dictionaries
]

{ #category : 'accessing' }
UnicodeDictionarySet >> dictionaryFor: codePoint [
	"Answer the dictionary that has this character, or nil."

	(codePoint < first or: [ codePoint > last ]) ifTrue: [ ^ nil ].
	^ dictionaries detect: [ :each | each includes: codePoint ] ifNone: [ nil ]
]

{ #category : 'initialization' }
UnicodeDictionarySet >> setDictionaries: aCollection [

	dictionaries := aCollection asArray.
	first := dictionaries inject: 16r110000 into: [ :lowest :each | lowest min: each firstCodePoint ].
	last := dictionaries inject: 0 into: [ :highest :each | highest max: each lastCodePoint ]
]
