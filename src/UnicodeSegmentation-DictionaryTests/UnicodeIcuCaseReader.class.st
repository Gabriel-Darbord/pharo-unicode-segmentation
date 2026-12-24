"
I read the cases for words and lines in the file `rbbitst.txt` of ICU. The start of the file says how it is written. I leave out the cases for characters, sentences and titles, and those that come with rules of their own.

```smalltalk
| case |
case := (UnicodeIcuCaseReader new readFrom: '<word><data>•ab•\u0020•</data>') first.
case string. ""'ab '""
case boundaries. ""#(1 3 4)""
```

A locale applies from the next kind on, so `nextLocale` holds it until then.
"
Class {
	#name : 'UnicodeIcuCaseReader',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'locale',
		'nextLocale',
		'cases'
	],
	#category : 'UnicodeSegmentation-DictionaryTests-Support',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Support'
}

{ #category : 'private' }
UnicodeIcuCaseReader >> add: aCharacter to: characters [
	"The file writes some characters as two UTF-16 surrogates. They are one character."

	| low high |
	low := aCharacter codePoint.
	high := characters ifEmpty: [ 0 ] ifNotEmpty: [ characters last codePoint ].
	((low between: 16rDC00 and: 16rDFFF) and: [ high between: 16rD800 and: 16rDBFF ])
		ifTrue: [
				characters
					removeLast;
					add: ((high - 16rD800 bitShift: 10) + (low - 16rDC00) + 16r10000) asCharacter ]
		ifFalse: [ characters add: aCharacter ]
]

{ #category : 'private' }
UnicodeIcuCaseReader >> bullet [

	^ 16r2022 asCharacter
]

{ #category : 'private' }
UnicodeIcuCaseReader >> characterNames [
	"Answer the code points of the names in the cases for words and lines."

	^ Dictionary newFromPairs:
		  #( 'RUPEE SIGN' 16r20A8 'DESERET SMALL LETTER ENG' 16r1044D 'MATHEMATICAL BOLD SMALL Z' 16r1D433 'MATHEMATICAL SANS-SERIF BOLD ITALIC PI SYMBOL'
		     16r1D7C9 'COMBINING ACUTE ACCENT' 16r0301 'SYRIAC ABBREVIATION MARK' 16r070F 'COMBINING GRAVE ACCENT'
		     16r0300 )
]

{ #category : 'initialization' }
UnicodeIcuCaseReader >> initialize [

	super initialize.
	nextLocale := 'root'.
	cases := OrderedCollection new
]

{ #category : 'private' }
UnicodeIcuCaseReader >> readData: aString [

	| stream characters boundaries |
	kind ifNil: [ ^ self ].
	stream := aString readStream.
	characters := OrderedCollection new.
	boundaries := OrderedCollection new.
	[ stream atEnd ] whileFalse: [
			| character |
			character := stream next.
			(character = $< or: [ character = self bullet ])
				ifTrue: [
						character = $< ifTrue: [ stream upTo: $> ].
						boundaries add: characters size + 1 ]
				ifFalse: [
						(character = $\
							 ifTrue: [ self readEscapeFrom: stream ]
							 ifFalse: [ character ]) ifNotNil: [ :found | self add: found to: characters ] ] ].
	cases add: (UnicodeIcuCase
			 kind: kind
			 locale: locale
			 string: (characters as: String)
			 boundaries: boundaries asArray)
]

{ #category : 'private' }
UnicodeIcuCaseReader >> readEscapeFrom: aStream [
	"Answer the character, or nil at the end of a line: the text goes on in the next one."

	| character |
	character := aStream next.
	character = Character lf ifTrue: [ ^ nil ].
	character = $u ifTrue: [ ^ (Integer readFrom: (aStream next: 4) base: 16) asCharacter ].
	character = $U ifTrue: [ ^ (Integer readFrom: (aStream next: 8) base: 16) asCharacter ].
	character = $n ifTrue: [ ^ Character lf ].
	character = $r ifTrue: [ ^ Character cr ].
	character = $t ifTrue: [ ^ Character tab ].
	character = $N ifFalse: [ ^ character ].
	aStream next.
	^ (self characterNames at: (aStream upTo: $})) asCharacter
]

{ #category : 'reading' }
UnicodeIcuCaseReader >> readFrom: aString [
	"Answer the cases in the order of the file."

	| stream |
	stream := aString readStream.
	[ stream atEnd ] whileFalse: [
			| character |
			character := stream next.
			character = $# ifTrue: [ stream upTo: Character lf ].
			character = $< ifTrue: [ self readTag: (stream upTo: $>) from: stream ] ].
	^ cases asArray
]

{ #category : 'private' }
UnicodeIcuCaseReader >> readTag: aTag from: aStream [
	"The cases of `lineML` are for a model that ICU4J does not contain."

	aTag = 'data' ifTrue: [ ^ self readData: (aStream upToAll: '</data>') ].
	(#( 'rules' 'badrules' ) includes: aTag) ifTrue: [
			aStream upToAll: ('</{1}>' format: { aTag }).
			^ kind := nil ].
	(aTag beginsWith: 'locale ') ifTrue: [ ^ nextLocale := (aTag allButFirst: 7) trimBoth ].
	(#( 'word' 'line' 'char' 'sent' 'title' 'lineML' ) includes: aTag) ifFalse: [
		^ self error: ('Unknown tag: {1}' format: { aTag }) ].
	locale := nextLocale.
	kind := (#( #word #line ) includes: aTag asSymbol) ifTrue: [ aTag asSymbol ]
]
