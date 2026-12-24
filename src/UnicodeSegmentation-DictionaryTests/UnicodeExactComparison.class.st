"
I compare the boundaries that all the dictionaries together give with those of ICU4J 79.1. This project then has a dictionary for each language for which ICU has one, so no difference has an explanation.

```smalltalk
| comparison |
comparison := UnicodeExactComparison new.
comparison writeParagraphs: 10000 to: 'texts.txt' asFileReference.
comparison compare: 'texts.txt' asFileReference with: 'answers.txt' asFileReference.
comparison check
```

Each text has two lines, words (W) and lines (L), as ICU4J finds them. I ask for them in the root locale: for lines, ICU has other rules in the locales of Chinese and Japanese, which allow more breaks, and this project has those of UAX #14.

The random paragraphs are in Burmese, in Chinese, in Japanese, and in all the languages mixed. `writeLinesOf:to:` takes a real text: each of its lines is a text for me.
"
Class {
	#name : 'UnicodeExactComparison',
	#superclass : 'UnicodeDictionaryComparison',
	#category : 'UnicodeSegmentation-DictionaryTests-Comparison',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Comparison'
}

{ #category : 'comparing' }
UnicodeExactComparison >> compareLines: lines answers: found [

	| string |
	string := self stringIn: lines first.
	texts := texts + 1.
	self
		compare: #words
		of: (UnicodeDictionaryWords on: string dictionaries: dictionaries dictionaries)
		with: found first
		withoutOthers: found first.
	self
		compare: #lines
		of: (UnicodeDictionaryLines on: string dictionaries: dictionaries dictionaries)
		with: found second
		withoutOthers: found second
]

{ #category : 'texts' }
UnicodeExactComparison >> fixedTexts [

	^ (self icuCases collect: [ :each | 'root' -> each string ]) , (self paragraphs: 150)
]

{ #category : 'initialization' }
UnicodeExactComparison >> initialize [

	super initialize.
	dictionaries := UnicodeDictionarySet withAll: {
			                UnicodeThaiDictionary default.
			                UnicodeLaoDictionary default.
			                UnicodeKhmerDictionary default.
			                UnicodeBurmeseDictionary default.
			                UnicodeChineseJapaneseDictionary default }
]

{ #category : 'accessing' }
UnicodeExactComparison >> kinds [

	^ 'WL'
]

{ #category : 'texts' }
UnicodeExactComparison >> mixedParagraphs: count from: samples [
	"Answer paragraphs where each part is of any of the languages, or something that can stand between words."

	| chooser others |
	chooser := samples last.
	others := chooser otherTexts.
	^ (1 to: count) collect: [ :index |
			  chooser join: 2 + (chooser nextInteger: 10) of: [
					  (chooser nextInteger: 3) = 1
						  ifTrue: [ chooser oneOf: others ]
						  ifFalse: [ (chooser oneOf: samples) nextPart ] ] ]
]

{ #category : 'texts' }
UnicodeExactComparison >> paragraphs: count [
	"Answer as many random paragraphs in Burmese, in Chinese, in Japanese and in mixed languages, each with the locale to ask for. They are always the same."

	| samples all |
	samples := {
		           (UnicodeDictionarySamples for: UnicodeBurmeseDictionary default).
		           UnicodeChineseJapaneseSamples chinese.
		           UnicodeChineseJapaneseSamples japanese }.
	all := (self languages collect: [ :each | UnicodeDictionarySamples for: each value ]) , samples.
	all do: [ :each | each seed: 96 ].
	^ (samples flatCollect: [ :each | (1 to: count) collect: [ :index | 'root' -> each nextParagraph ] ])
	  , ((self mixedParagraphs: count from: all) collect: [ :each | 'root' -> each ])
]

{ #category : 'initialization' }
UnicodeExactComparison >> replaceDictionary: aDictionary [
	"Use this one in place of mine of the same class. A test gives me one that is wrong."

	dictionaries := UnicodeDictionarySet withAll: (dictionaries dictionaries collect: [ :each |
				                 each class == aDictionary class
					                 ifTrue: [ aDictionary ]
					                 ifFalse: [ each ] ])
]

{ #category : 'writing' }
UnicodeExactComparison >> writeLinesOf: aFileReference to: anotherFileReference [
	"Write each line of a text in UTF-8 that is not empty."

	self
		write: (aFileReference contents lines reject: [ :each | each isEmpty ] thenCollect: [ :each | 'root' -> each ])
		to: anotherFileReference
]
