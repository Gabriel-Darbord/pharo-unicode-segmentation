"
I compare the line breaks of each locale and style with those of ICU4J 79.1, as my superclass does, but in texts that also have words of Thai, Lao, Khmer or Burmese. ICU then uses the dictionaries together with the rules of the locale, and so do I.

I also take real texts, which can have letters of these scripts:

```smalltalk
| comparison |
comparison := UnicodeDictionaryLineRulesComparison new.
comparison writeLinesOf: 'wikipedia-ja.txt' asFileReference to: 'texts.txt' asFileReference.
comparison compare: 'texts.txt' asFileReference with: 'answers.txt' asFileReference.
comparison check
```
"
Class {
	#name : 'UnicodeDictionaryLineRulesComparison',
	#superclass : 'UnicodeLineRulesComparison',
	#category : 'UnicodeSegmentation-DictionaryTests-Comparison',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Comparison'
}

{ #category : 'comparing' }
UnicodeDictionaryLineRulesComparison >> linesOf: aString with: someRules [

	^ UnicodeDictionaryLines on: aString rules: someRules
]

{ #category : 'texts' }
UnicodeDictionaryLineRulesComparison >> pieces [

	^ super pieces , #( 'ภาษาไทย' 'ພາສາລາວ' 'ភាសាខ្មែរ' 'မြန်မာစာ' 'ภาษาไทยง่าย' )
]
