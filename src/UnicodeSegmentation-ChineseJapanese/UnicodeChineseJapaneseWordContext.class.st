"
I hold the rules for words that go with the dictionary of Chinese and Japanese. They are those of ICU 79.1, in its file `word.txt`.

The default rules put a boundary on each side of an ideograph and of a Hiragana, and the dictionary could only add more. So I put none between two characters of the scripts Han, Hiragana and Katakana that touch each other, and the dictionary finds the words.

ICU has two more rules, and I have them too, so that a text has the same words here and there:

- two syllables of Korean that touch each other stay together, and nothing cuts them;
- a syllable of Korean is not a letter for the other rules. So there is a boundary between it and a Latin letter or a digit.

```smalltalk
(UnicodeDictionaryWords on: '한국어abc') asArray. ""#('한국어' 'abc')""
(UnicodeWords on: '한국어abc') asArray. ""#('한국어abc')""
```

`isAdjacent` is true when nothing that WB4 ignores, such as a combining mark, is after the last character.
"
Class {
	#name : 'UnicodeChineseJapaneseWordContext',
	#superclass : 'UnicodeDictionaryWordContext',
	#instVars : [
		'isAdjacent'
	],
	#category : 'UnicodeSegmentation-ChineseJapanese',
	#package : 'UnicodeSegmentation-ChineseJapanese'
}

{ #category : 'accessing' }
UnicodeChineseJapaneseWordContext class >> automaton [

	^ automaton ifNil: [ automaton := UnicodeChineseJapaneseAutomaton forContext: self ]
]

{ #category : 'rules' }
UnicodeChineseJapaneseWordContext >> after: aClass [

	^ (super after: aClass) setAdjacent: (aClass isAnyOf: #( Ideographic Katakana Hangul ))
]

{ #category : 'initialization' }
UnicodeChineseJapaneseWordContext >> initialize [

	super initialize.
	isAdjacent := false
]

{ #category : 'private' }
UnicodeChineseJapaneseWordContext >> kindOf: aClass [

	^ (aClass isAnyOf: #( Ideographic Hangul ))
		  ifTrue: [ aClass name ]
		  ifFalse: [ super kindOf: aClass ]
]

{ #category : 'initialization' }
UnicodeChineseJapaneseWordContext >> setAdjacent: aBoolean [

	isAdjacent := aBoolean
]

{ #category : 'comparing' }
UnicodeChineseJapaneseWordContext >> state [

	^ super state copyWith: isAdjacent
]

{ #category : 'rules' }
UnicodeChineseJapaneseWordContext >> verdictBefore: aClass [

	isAdjacent ifTrue: [
			(previous == #Hangul and: [ aClass is: #Hangul ]) ifTrue: [ ^ #join ].
			((#( Ideographic Katakana ) includes: previous) and: [ aClass isAnyOf: #( Ideographic Katakana ) ]) ifTrue: [ ^ #join ] ].
	^ super verdictBefore: aClass
]
