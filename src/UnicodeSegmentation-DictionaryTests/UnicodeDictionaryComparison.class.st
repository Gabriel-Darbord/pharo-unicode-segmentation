"
I compare the boundaries that the dictionaries of Thai, Lao and Khmer give, without the others, with those of ICU4J 79.1. My subclass `UnicodeExactComparison` compares all the dictionaries together. The script `scripts/compare/icu4j/with-pharo.sh` runs me with all I need, and the page `docs/dictionaries.md` says what I have found.

I write texts to a file, and the program in `scripts/compare/icu4j` answers them in another file. Then I count the boundaries that are the same, and list the others:

```smalltalk
| comparison |
comparison := UnicodeDictionaryComparison new.
comparison writeParagraphs: 10000 to: 'texts.txt' asFileReference.
comparison compare: 'texts.txt' asFileReference with: 'answers.txt' asFileReference.
comparison report
```

Each text has four lines: words (W) and lines (L) as ICU4J finds them, and the same (V and M) without the dictionaries that ICU4J has for other scripts.

`scores` counts the boundaries, for each kind and for each place: `inside` a run of characters of one dictionary, at the `edge` of such a run, or `elsewhere`. The three numbers are those that both have, those that only ICU4J has and those that only this project has.

A difference is explained when ICU4J without its other dictionaries agrees with this project, and when a character beside it is of a script with such a dictionary or such rules: see `causes`. `explained` counts them by the name of the cause. All the others are in `unexplained`, and `check` signals an error when there are any.
"
Class {
	#name : 'UnicodeDictionaryComparison',
	#superclass : 'Object',
	#instVars : [
		'scores',
		'explained',
		'unexplained',
		'dictionaries',
		'texts'
	],
	#category : 'UnicodeSegmentation-DictionaryTests-Comparison',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Comparison'
}

{ #category : 'comparing' }
UnicodeDictionaryComparison >> causeAt: anIndex in: aString [
	"Answer which other dictionary of ICU has to do with a boundary, from the characters around it. The marks before it do not count."

	| base |
	base := anIndex - 1.
	[ base > 1 and: [ self isMark: (aString at: base) ] ] whileTrue: [ base := base - 1 ].
	^ self causes keys
		  detect: [ :name |
				  {
					  base.
					  anIndex } anySatisfy: [ :index |
					  (self causes at: name) anySatisfy: [ :interval | interval includes: (aString at: index) asInteger ] ] ]
		  ifNone: [ nil ]
]

{ #category : 'comparing' }
UnicodeDictionaryComparison >> causes [
	"Answer the code points that go to the other dictionaries of ICU, by the name of what cuts them there."

	^ Dictionary newFromPairs: {
			  'Chinese and Japanese dictionary of ICU, and its rules for these scripts and Korean'.
			  {
				  (16r2E80 to: 16r2FDF).
				  (16r3005 to: 16r3007).
				  (16r3021 to: 16r303B).
				  (16r3041 to: 16r30FF).
				  (16r31F0 to: 16r31FF).
				  (16r32D0 to: 16r3357).
				  (16r3400 to: 16r4DBF).
				  (16r4E00 to: 16r9FFF).
				  (16rAC00 to: 16rD7A3).
				  (16rF900 to: 16rFAFF).
				  (16rFF66 to: 16rFF9F).
				  (16r1AFF0 to: 16r1B16F).
				  (16r20000 to: 16r3FFFD) }.
			  'Burmese dictionary of ICU'.
			  {
				  (16r1000 to: 16r103F).
				  (16r1050 to: 16r109F).
				  (16rA9E0 to: 16rA9FE).
				  (16rAA60 to: 16rAA7F) } }
]

{ #category : 'reporting' }
UnicodeDictionaryComparison >> check [
	"Signal an error when I have compared nothing, or when a difference has no explanation."

	texts = 0 ifTrue: [ ^ self error: 'Nothing was compared' ].
	unexplained ifNotEmpty: [
			self error: ('{1} differences are not explained. The first one: {2}' format: {
						 unexplained size.
						 unexplained first }) ]
]

{ #category : 'comparing' }
UnicodeDictionaryComparison >> checkCasesWith: aFileReference [
	"The file has the answers of ICU4J to what I write with writeCasesTo:. They must be those that the test file asks for. Answer the number of cases."

	| cases |
	cases := self icuCases.
	aFileReference readStreamDo: [ :replies |
			cases do: [ :each |
					(self nextIndicesIn: replies) = (each boundaries copyWithout: 1) ifFalse: [
						self error: ('ICU4J does not give what its test file asks for: {1}' format: { each string printString }) ] ].
			replies atEnd ifFalse: [ self error: 'There are more answers than questions' ] ].
	^ cases size
]

{ #category : 'comparing' }
UnicodeDictionaryComparison >> compare: aKind of: aSegmentation with: found withoutOthers: plain [
	"found has the boundaries of ICU4J, and plain those it finds without its Chinese, Japanese and Burmese dictionaries. Every string has a boundary at its end, so I do not count that one."

	| string here |
	string := aSegmentation string.
	here := aSegmentation boundaries.
	2 to: string size do: [ :index |
			| isHere isThere |
			isHere := here includes: index.
			isThere := found includes: index.
			(isHere or: [ isThere ]) ifTrue: [
					self
						count: aKind
						at: (self placeOf: index in: string)
						here: isHere
						there: isThere ].
			isHere = isThere ifFalse: [
					| cause |
					cause := isHere = (plain includes: index) ifTrue: [ self causeAt: index in: string ].
					cause
						ifNil: [
								unexplained add: (self
										 describe: aKind
										 at: index
										 in: string
										 here: isHere) ]
						ifNotNil: [ explained add: aKind -> cause ] ] ]
]

{ #category : 'comparing' }
UnicodeDictionaryComparison >> compare: strings with: answers [
	"Compare two files. Answer myself, with the counts."

	strings readStreamDo: [ :questions | answers readStreamDo: [ :replies | self compareStream: questions with: replies ] ]
]

{ #category : 'comparing' }
UnicodeDictionaryComparison >> compareLines: lines answers: found [

	| string |
	string := self stringIn: lines first.
	texts := texts + 1.
	self
		compare: #words
		of: (UnicodeDictionaryWords on: string dictionaries: dictionaries dictionaries)
		with: found first
		withoutOthers: found second.
	self
		compare: #lines
		of: (UnicodeDictionaryLines on: string dictionaries: dictionaries dictionaries)
		with: found third
		withoutOthers: found fourth
]

{ #category : 'comparing' }
UnicodeDictionaryComparison >> compareStream: questions with: replies [
	"The two streams have a line for each other. Answer myself, with the counts."

	[ questions atEnd ] whileFalse: [
			| lines found |
			lines := self kinds asArray collect: [ :each | questions nextLine ].
			found := lines collect: [ :each | self nextIndicesIn: replies ].
			self assert: (lines collect: [ :each | each first ] as: String) = self kinds.
			self compareLines: lines answers: found ].
	replies atEnd ifFalse: [ self error: 'There are more answers than questions' ]
]

{ #category : 'comparing' }
UnicodeDictionaryComparison >> count: aKind at: aPlace here: isHere there: isThere [

	| counts index |
	counts := scores at: aKind -> aPlace ifAbsentPut: [ Array new: 3 withAll: 0 ].
	index := isHere
		         ifTrue: [
				         isThere
					         ifTrue: [ 1 ]
					         ifFalse: [ 3 ] ]
		         ifFalse: [ 2 ].
	counts at: index put: (counts at: index) + 1
]

{ #category : 'reporting' }
UnicodeDictionaryComparison >> describe: aKind at: anIndex in: aString here: isHere [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: aKind;
				  nextPutAll: ' at ';
				  print: anIndex;
				  nextPutAll: (isHere
						   ifTrue: [ ', only here:' ]
						   ifFalse: [ ', only ICU4J:' ]).
			  aString do: [ :each |
					  stream
						  space;
						  nextPutAll: (each codePoint printStringBase: 16) ] ]
]

{ #category : 'comparing' }
UnicodeDictionaryComparison >> dictionaryAt: anIndex in: aString [

	^ dictionaries dictionaryFor: (aString at: anIndex) asInteger
]

{ #category : 'accessing' }
UnicodeDictionaryComparison >> explained [

	^ explained
]

{ #category : 'texts' }
UnicodeDictionaryComparison >> fixedTexts [
	"Answer the texts of the comparison that needs no Java, each with its locale: those of the test file of ICU, and some random paragraphs of each language."

	^ (self icuCases collect: [ :each | 'root' -> each string ]) , (self paragraphs: 300)
]

{ #category : 'texts' }
UnicodeDictionaryComparison >> icuCases [

	^ UnicodeIcuCaseReader new readFrom: (UnicodeDictionaryFiles icu / 'rbbitst.txt') contents
]

{ #category : 'reading' }
UnicodeDictionaryComparison >> indicesIn: aString [

	^ aString substrings collect: [ :each | each asInteger ]
]

{ #category : 'initialization' }
UnicodeDictionaryComparison >> initialize [

	super initialize.
	dictionaries := UnicodeDictionarySet withAll: (self languages collect: [ :each | each value ]).
	scores := Dictionary new.
	explained := Bag new.
	unexplained := OrderedCollection new.
	texts := 0
]

{ #category : 'comparing' }
UnicodeDictionaryComparison >> isMark: aCharacter [

	^ (UnicodeWordContext automaton classAt: aCharacter asInteger) isAnyOf: #( Extend Format ZWJ )
]

{ #category : 'accessing' }
UnicodeDictionaryComparison >> kinds [
	"Answer the letter of each line that I write for a text."

	^ 'WVLM'
]

{ #category : 'accessing' }
UnicodeDictionaryComparison >> languages [
	"Answer the dictionary for each locale."

	^ {
		  ('th' -> UnicodeThaiDictionary default).
		  ('lo' -> UnicodeLaoDictionary default).
		  ('km' -> UnicodeKhmerDictionary default) }
]

{ #category : 'reading' }
UnicodeDictionaryComparison >> nextIndicesIn: replies [

	replies atEnd ifTrue: [ ^ self error: 'There are fewer answers than questions' ].
	^ self indicesIn: replies nextLine
]

{ #category : 'texts' }
UnicodeDictionaryComparison >> paragraphs: count [
	"Answer as many random paragraphs for each language, each with its locale. They are always the same."

	^ self languages flatCollect: [ :each |
			  | samples |
			  samples := UnicodeDictionarySamples for: each value.
			  samples seed: 76.
			  (1 to: count) collect: [ :index | each key -> samples nextParagraph ] ]
]

{ #category : 'comparing' }
UnicodeDictionaryComparison >> placeOf: anIndex in: aString [

	| before after |
	before := self dictionaryAt: anIndex - 1 in: aString.
	after := self dictionaryAt: anIndex in: aString.
	(before isNil and: [ after isNil ]) ifTrue: [ ^ #elsewhere ].
	^ before == after
		  ifTrue: [ #inside ]
		  ifFalse: [ #edge ]
]

{ #category : 'reporting' }
UnicodeDictionaryComparison >> report [
	"Answer the counts as text."

	^ String streamContents: [ :stream |
			  stream
				  print: texts;
				  nextPutAll: ' texts';
				  lf.
			  #( words lines ) do: [ :kind |
					  #( inside edge elsewhere ) do: [ :place |
							  scores at: kind -> place ifPresent: [ :counts |
									  stream
										  nextPutAll: ('{1}, {2}: {3} the same, {4} only in ICU4J, {5} only here' format: {
														   kind.
														   place } , counts);
										  lf ] ] ].
			  explained asSet do: [ :each |
					  stream
						  nextPutAll: ('explained, {1}: {2} by the {3}' format: {
										   each key.
										   (explained occurrencesOf: each).
										   each value });
						  lf ].
			  stream
				  nextPutAll: 'unexplained: ';
				  print: unexplained size;
				  lf ]
]

{ #category : 'accessing' }
UnicodeDictionaryComparison >> scores [

	^ scores
]

{ #category : 'reading' }
UnicodeDictionaryComparison >> stringIn: aLine [

	^ aLine substrings allButFirst collect: [ :each | (Integer readFrom: each base: 16) asCharacter ] as: String
]

{ #category : 'accessing' }
UnicodeDictionaryComparison >> unexplained [

	^ unexplained
]

{ #category : 'writing' }
UnicodeDictionaryComparison >> write: aString locale: aLocale on: aStream [

	self kinds do: [ :kind |
			aStream
				nextPut: kind;
				nextPut: $:;
				nextPutAll: aLocale.
			self writeCodePointsOf: aString on: aStream ]
]

{ #category : 'writing' }
UnicodeDictionaryComparison >> write: associations on: aStream [

	associations do: [ :each | self write: each value locale: each key on: aStream ]
]

{ #category : 'writing' }
UnicodeDictionaryComparison >> write: associations to: aFileReference [
	"The value of each association is a text, and the key is its locale."

	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :stream | self write: associations on: stream ]
]

{ #category : 'writing' }
UnicodeDictionaryComparison >> writeCasesTo: aFileReference [
	"Write the cases of the test file of ICU, each with its own locale."

	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :stream |
			self icuCases do: [ :each |
					stream nextPutAll: (each kind == #word
							 ifTrue: [ 'W:' ]
							 ifFalse: [ 'L:' ]).
					stream nextPutAll: each locale.
					self writeCodePointsOf: each string on: stream ] ]
]

{ #category : 'writing' }
UnicodeDictionaryComparison >> writeCodePointsOf: aString on: aStream [

	aString do: [ :each |
			aStream
				space;
				nextPutAll: (each codePoint printStringBase: 16) ].
	aStream lf
]

{ #category : 'writing' }
UnicodeDictionaryComparison >> writeFixedTextsTo: aFileReference [

	self write: self fixedTexts to: aFileReference
]

{ #category : 'writing' }
UnicodeDictionaryComparison >> writeParagraphs: count to: aFileReference [
	"Write as many paragraphs for each language."

	self write: (self paragraphs: count) to: aFileReference
]
