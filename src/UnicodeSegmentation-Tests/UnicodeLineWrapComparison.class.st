"
I compare the lines of wrapped paragraphs with those that a simple program finds. The program is in `scripts/compare/icu4j`: it takes the breaks of ICU4J 79.1 and its graphemes, and tries every place in turn. It shares nothing with `UnicodeLineWrapper` but the rules of the page `docs/line-rules.md`.

Each question is a paragraph, a width and one of my settings, and the answer has the index where each line begins:

```smalltalk
| comparison |
comparison := UnicodeLineWrapComparison new.
comparison write: (comparison questions: 2000) to: 'paragraphs.txt' asFileReference.
comparison compare: 'paragraphs.txt' asFileReference with: 'answers.txt' asFileReference.
comparison check
```

`widthOf:` is the width that both sides take. A mark has no width, a wide character has 2, and the others have 1:

```smalltalk
UnicodeLineWrapComparison new widthOf: '漢字ab'. ""6""
```
"
Class {
	#name : 'UnicodeLineWrapComparison',
	#superclass : 'UnicodeLineRulesComparison',
	#category : 'UnicodeSegmentation-Tests-Support',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Support'
}

{ #category : 'comparing' }
UnicodeLineWrapComparison >> compareStream: questions with: replies [

	[ questions atEnd ] whileFalse: [
			| fields text |
			replies atEnd ifTrue: [ ^ self error: 'There are fewer answers than questions' ].
			fields := questions nextLine substrings.
			text := self stringIn: (String space join: (fields allButFirst: 2)).
			self
				compare: (self startsOf: text width: fields second asInteger with: (self rulesNamed: fields first))
				with: replies nextLine
				of: text
				for: fields first , ' ' , fields second ].
	replies atEnd ifFalse: [ ^ self error: 'There are more answers than questions' ]
]

{ #category : 'texts' }
UnicodeLineWrapComparison >> paragraphs: count [
	"Answer short paragraphs. Some have words that are wider than most lines."

	| pieces |
	pieces := self pieces , #( 'unbreakable' '………………………………' '((((((((((((' '   ' ).
	^ (self randomTexts: count // 2) , ((1 to: count + 1 // 2) collect: [ :index |
		   String streamContents: [ :stream | 40 timesRepeat: [ stream nextPutAll: (pieces atRandom: random) ] ] ])
]

{ #category : 'texts' }
UnicodeLineWrapComparison >> questions: count [
	"Answer an array of a setting, a width and a text for each paragraph and each width. The settings take turns."

	^ (self paragraphs: count) withIndexCollect: [ :text :index |
			  self widths withIndexCollect: [ :width :offset |
					  {
						  (settings atWrap: index + offset).
						  width.
						  text } ] ]
]

{ #category : 'comparing' }
UnicodeLineWrapComparison >> startsOf: aString width: aNumber with: someRules [
	"Answer where each line after the first begins, and the end of the text."

	| intervals |
	intervals := (self linesOf: aString with: someRules) wrapIntervalsTo: aNumber measuredBy: [ :text | self widthOf: text ].
	breaks := breaks + intervals size.
	^ String space join: (intervals collect: [ :each | (each last + 1) printString ])
]

{ #category : 'accessing' }
UnicodeLineWrapComparison >> widthOf: aString [

	^ aString inject: 0 into: [ :sum :each | sum + (self widthOfCodePoint: each codePoint) ]
]

{ #category : 'accessing' }
UnicodeLineWrapComparison >> widthOfCodePoint: codePoint [

	((codePoint between: 16r300 and: 16r36F) or: [ codePoint = 16r200D or: [ codePoint between: 16rFE00 and: 16rFE0F ] ]) ifTrue: [
		^ 0 ].
	^ codePoint >= 16r1100
		  ifTrue: [ 2 ]
		  ifFalse: [ 1 ]
]

{ #category : 'accessing' }
UnicodeLineWrapComparison >> widths [

	^ #( 0 1 2 5 12 25 60 1000 )
]

{ #category : 'writing' }
UnicodeLineWrapComparison >> write: questions on: aStream [

	questions do: [ :group |
			group do: [ :each |
					aStream
						nextPutAll: each first key;
						space;
						print: each second;
						space;
						nextPutAll: (self codePointsOf: each third);
						lf ] ]
]
