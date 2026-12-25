"
I tell how close the words of this project and those of ICU4J are to words that people have checked. I read a treebank of Universal Dependencies, a file in the format CoNLL-U.

```smalltalk
| comparison |
comparison := UnicodeTreebankComparison new.
comparison readFrom: 'ja_gsd-ud-test.conllu' asFileReference contents.
comparison writeSentencesTo: 'texts.txt' asFileReference.
comparison compare: 'texts.txt' asFileReference with: 'answers.txt' asFileReference.
comparison check.
comparison report
```

`sentences` has an association for each sentence: its text, and the set of its words. A word is the interval of its indices, so the same word at another place is another one.

A word is right when both its start and its end are those of a word of the treebank. The precision is the part of the words found that are right, and the recall is the part of the words of the treebank that are found. White space is no word. `found` and `right` are bags with #here for each word of this project, and #there for each word of ICU4J.

As my superclass, I also list each boundary where this project and ICU4J differ, and `check` signals an error when there is one.
"
Class {
	#name : 'UnicodeTreebankComparison',
	#superclass : 'UnicodeExactComparison',
	#instVars : [
		'sentences',
		'found',
		'right'
	],
	#category : 'UnicodeSegmentation-DictionaryTests-Comparison',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Comparison'
}

{ #category : 'comparing' }
UnicodeTreebankComparison >> compareLines: lines answers: answers [

	| sentence |
	super compareLines: lines answers: answers.
	sentence := sentences at: texts.
	self assert: (self stringIn: lines first) = sentence key.
	self
		count: #here
		boundaries: (UnicodeDictionaryWords on: sentence key dictionaries: dictionaries dictionaries) boundaries
		in: sentence.
	self count: #there boundaries: { 1 } , answers first in: sentence
]

{ #category : 'comparing' }
UnicodeTreebankComparison >> count: aSymbol boundaries: boundaries in: aSentence [

	boundaries overlappingPairsDo: [ :start :next |
			| word |
			word := start to: next - 1.
			(word allSatisfy: [ :index | (aSentence key at: index) isSeparator ]) ifFalse: [
					found add: aSymbol.
					(aSentence value includes: word) ifTrue: [ right add: aSymbol ] ] ]
]

{ #category : 'initialization' }
UnicodeTreebankComparison >> initialize [

	super initialize.
	sentences := OrderedCollection new.
	found := Bag new.
	right := Bag new
]

{ #category : 'accessing' }
UnicodeTreebankComparison >> precisionOf: aSymbol [
	"Answer a fraction. The symbol is #here for this project, and #there for ICU4J."

	^ (right occurrencesOf: aSymbol) / (found occurrencesOf: aSymbol)
]

{ #category : 'reading' }
UnicodeTreebankComparison >> readFrom: aString [
	"An empty line ends a sentence. A line with a number has a word in its second field. A line whose number is a range, as 3-4, has the word as it is in the text, and the lines for its parts come after it."

	| text forms last |
	aString linesDo: [ :line |
			(line beginsWith: '# text = ') ifTrue: [
					text := line allButFirst: 9.
					forms := OrderedCollection new.
					last := 0 ].
			(line isNotEmpty and: [ line first isDigit ]) ifTrue: [
					| fields numbers |
					fields := line splitOn: Character tab.
					numbers := (fields first splitOn: $-) collect: [ :each | each asInteger ].
					((fields first includes: $.) or: [ numbers first <= last ]) ifFalse: [
							forms addLast: fields second.
							last := numbers last ] ].
			(line isEmpty and: [ text isNotNil ]) ifTrue: [
					sentences addLast: text -> (self wordsOf: forms in: text).
					text := nil ] ]
]

{ #category : 'accessing' }
UnicodeTreebankComparison >> recallOf: aSymbol [
	"Answer a fraction. See precisionOf:."

	^ (right occurrencesOf: aSymbol) / (sentences inject: 0 into: [ :sum :each | sum + each value size ])
]

{ #category : 'reporting' }
UnicodeTreebankComparison >> report [

	^ String streamContents: [ :stream |
			  stream nextPutAll: super report.
			  {
				  ('Here' -> #here).
				  ('ICU4J' -> #there) } do: [ :each |
					  stream
						  nextPutAll: ('{1}: {2} words found, {3} right, precision {4} %, recall {5} %' format: {
										   each key.
										   (found occurrencesOf: each value).
										   (right occurrencesOf: each value).
										   ((self precisionOf: each value) * 100 printShowingDecimalPlaces: 2).
										   ((self recallOf: each value) * 100 printShowingDecimalPlaces: 2) });
						  lf ] ]
]

{ #category : 'accessing' }
UnicodeTreebankComparison >> sentences [

	^ sentences
]

{ #category : 'reading' }
UnicodeTreebankComparison >> wordsOf: forms in: aString [

	| words index |
	words := Set new.
	index := 1.
	forms do: [ :form |
			[ (aString at: index) isSeparator ] whileTrue: [ index := index + 1 ].
			(aString copyFrom: index to: index + form size - 1) = form ifFalse: [ self error: 'The text does not have the word ' , form ].
			words add: (index to: index + form size - 1).
			index := index + form size ].
	^ words
]

{ #category : 'writing' }
UnicodeTreebankComparison >> writeSentencesTo: aFileReference [

	self write: (sentences collect: [ :each | 'root' -> each key ]) to: aFileReference
]
