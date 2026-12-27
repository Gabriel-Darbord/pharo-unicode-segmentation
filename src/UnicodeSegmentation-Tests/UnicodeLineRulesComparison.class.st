"
I compare the line breaks of each locale and style with those of ICU4J 79.1, for every index of a text, and whether the break is mandatory. The script `scripts/compare/icu4j/lines-with-pharo.sh` runs me with all I need, and the page `docs/line-rules.md` says what I have found.

I write texts to a file, and the program in `scripts/compare/icu4j` answers them in another file. It has a line for each text and each of my settings, with the indices of the breaks, and a ! after a mandatory one:

```smalltalk
| comparison |
comparison := UnicodeLineRulesComparison new.
comparison write: (comparison randomTexts: 20000) to: 'texts.txt' asFileReference.
comparison compare: 'texts.txt' asFileReference with: 'answers.txt' asFileReference.
comparison check
```

A setting is a locale with a style, as ICU writes it, and the `UnicodeLineRules` for it. By default I have the four styles of five locales. `forEachRules` has one setting for each set of rules.

`kinds` has one character for each way in which the rules can treat a character: two characters are of the same kind when they have the same class in all the rules. `affectedKinds` leaves out the kinds that no tailoring has to do with.

`answers` counts the lines I have compared, `breaks` counts the breaks in them, and `differences` describes each line that is not the same.
"
Class {
	#name : 'UnicodeLineRulesComparison',
	#superclass : 'Object',
	#instVars : [
		'settings',
		'random',
		'answers',
		'breaks',
		'differences'
	],
	#category : 'UnicodeSegmentation-Tests-Support',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
UnicodeLineRulesComparison class >> forEachRules [
	"Answer a comparison with one setting for each of the six sets of rules."

	^ self new setSettings: #( 'root' 'root@lb=loose' 'ja' 'ja@lb=strict' 'ja@lb=normal' 'ja@lb=loose' )
]

{ #category : 'texts' }
UnicodeLineRulesComparison >> affectedKinds [
	"Answer the characters whose class depends on the rules, and those of the classes that the changed rules name or that stand beside them."

	| kinds |
	kinds := OrderedCollection new.
	self kinds keysAndValuesDo: [ :classes :character |
			(classes asSet size > 1 or: [ classes first isAnyOf: #( ID IN HH HY BA NS EX PO PR OP CL QU NU AL HL CM ZWJ SP GL IS LF ) ])
				ifTrue: [ kinds add: character ] ].
	^ kinds asArray
]

{ #category : 'texts' }
UnicodeLineRulesComparison >> affectedTriples [
	"Some rules look at two characters before a break, or at two after it."

	| kinds |
	kinds := self affectedKinds.
	^ self pairsOf: kinds between: (kinds collect: [ :each | String with: each ])
]

{ #category : 'texts' }
UnicodeLineRulesComparison >> allPairs [
	"Answer every pair of kinds side by side, with a space, a mark or a joiner between them, in a short sentence, and in a long run."

	| pairs run |
	pairs := self pairsOf: self kinds values asArray between: {
			         ''.
			         ' '.
			         (String with: 16r301 asCharacter).
			         (String with: 16r200D asCharacter) }.
	run := String new: 300 withAll: $漢.
	^ pairs , ((pairs first: self kinds size squared) collect: [ :each | '漢{1}かa' format: { each } ])
	  , ((self pairsOf: self affectedKinds between: #( '' )) collect: [ :each |
				   '{1}{2}{1}' format: {
						   run.
						   each } ])
]

{ #category : 'accessing' }
UnicodeLineRulesComparison >> answers [

	^ answers
]

{ #category : 'accessing' }
UnicodeLineRulesComparison >> breaks [

	^ breaks
]

{ #category : 'comparing' }
UnicodeLineRulesComparison >> breaksIn: aString with: someRules [
	"Answer my line for a text, as the program writes it."

	^ String streamContents: [ :stream |
			  (self linesOf: aString with: someRules) breaksDo: [ :index :isMandatory |
					  stream position = 0 ifFalse: [ stream space ].
					  stream print: index.
					  isMandatory ifTrue: [ stream nextPut: $! ].
					  breaks := breaks + 1 ] ]
]

{ #category : 'reporting' }
UnicodeLineRulesComparison >> check [
	"Signal an error when I have compared nothing, or when something is not the same."

	answers = 0 ifTrue: [ ^ self error: 'Nothing was compared' ].
	differences ifNotEmpty: [
			self error: ('{1} answers are not the same. The shortest one: {2}' format: {
						 differences size.
						 (differences detectMin: [ :each | each size ]) }) ]
]

{ #category : 'texts' }
UnicodeLineRulesComparison >> codePoints [
	"Answer code points with all the combinations of properties, and those that a tailoring names."

	| codePoints |
	codePoints := OrderedCollection withAll: (16r20 to: 16r3FFF).
	codePoints addAll: (16r4000 to: 16r10FFFF by: 31).
	UnicodeSegmentationData allProperties do: [ :each | each lastCodePointsDo: [ :codePoint | codePoints add: codePoint ] ].
	self contextClasses do: [ :each | codePoints addAll: each classesOfSingleCharacters keys asArray sort ].
	^ codePoints
]

{ #category : 'writing' }
UnicodeLineRulesComparison >> codePointsOf: aString [

	^ String space join: (aString asArray collect: [ :each | each codePoint printStringBase: 16 ])
]

{ #category : 'comparing' }
UnicodeLineRulesComparison >> compare: texts with: replies [
	"Compare two files."

	texts readStreamDo: [ :questions | replies readStreamDo: [ :found | self compareStream: questions with: found ] ]
]

{ #category : 'comparing' }
UnicodeLineRulesComparison >> compare: here with: found of: aString for: aName [

	answers := answers + 1.
	here = found ifFalse: [
			differences add: ('{1}, {2}: here {3}, ICU4J {4}' format: {
						 aName.
						 (self codePointsOf: aString).
						 here.
						 found }) ]
]

{ #category : 'comparing' }
UnicodeLineRulesComparison >> compareStream: questions with: replies [

	[ questions atEnd ] whileFalse: [
			| text |
			text := self stringIn: questions nextLine.
			settings do: [ :each |
					| here |
					replies atEnd ifTrue: [ ^ self error: 'There are fewer answers than questions' ].
					here := self breaksIn: text with: each value.
					self
						compare: here
						with: replies nextLine
						of: text
						for: each key ] ].
	replies atEnd ifFalse: [ ^ self error: 'There are more answers than questions' ]
]

{ #category : 'texts' }
UnicodeLineRulesComparison >> contextClasses [
	"Answer the classes that have line rules, UAX #14 first."

	^ {
		  UnicodeLineContext.
		  UnicodeChineseJapaneseStrictLineContext.
		  UnicodeNormalLineContext.
		  UnicodeChineseJapaneseNormalLineContext.
		  UnicodeLooseLineContext.
		  UnicodeChineseJapaneseLooseLineContext }
]

{ #category : 'accessing' }
UnicodeLineRulesComparison >> differences [

	^ differences
]

{ #category : 'texts' }
UnicodeLineRulesComparison >> fixedTexts [
	"Answer the texts whose answers are in the repository: the shortest ones, every pair of affected kinds, and some random texts."

	^ self witnesses , (self pairsOf: self affectedKinds between: #( '' )) , (self randomTexts: 400)
]

{ #category : 'initialization' }
UnicodeLineRulesComparison >> initialize [

	super initialize.
	random := Random seed: 117.
	answers := 0.
	breaks := 0.
	differences := OrderedCollection new.
	self setSettings: (#( 'ja' 'zh' 'zh_Hans' 'zh_Hant' 'root' ) flatCollect: [ :locale |
			 #( '' '@lb=strict' '@lb=normal' '@lb=loose' ) collect: [ :style | locale , style ] ])
]

{ #category : 'texts' }
UnicodeLineRulesComparison >> kinds [
	"Answer a character for each array of the classes that the six rules give it."

	| kinds automata |
	automata := self contextClasses collect: [ :each | each automaton ].
	kinds := OrderedDictionary new.
	self codePoints do: [ :codePoint |
		kinds at: (automata collect: [ :each | each classAt: codePoint ]) ifAbsentPut: [ codePoint asCharacter ] ].
	^ kinds
]

{ #category : 'comparing' }
UnicodeLineRulesComparison >> linesOf: aString with: someRules [

	^ UnicodeLines on: aString rules: someRules
]

{ #category : 'texts' }
UnicodeLineRulesComparison >> pairsOf: characters between: strings [
	"Answer the text of each character with each other one, for each string that stands between the two."

	^ strings flatCollect: [ :between |
		  characters flatCollect: [ :first | characters collect: [ :second | (String with: first) , between , (String with: second) ] ] ]
]

{ #category : 'texts' }
UnicodeLineRulesComparison >> pieces [

	^ #( 'やっぱり' 'コーヒー' '人々' '「はい」' '「え？」' '“你好”' '中文，' '……' '——' '100％' '￥100' '25℃' '3〜5' 'ﾃｷｽﾄ' '第3章。' 'ABC' ' ' '時々、' '（注）' '日本・中国'
	     '〽' '5€' '№5' '2026-12-26' 'そう！？' '한국' ) , {
		  (String with: 16r1F600 asCharacter).
		  (String with: 16r1F468 asCharacter with: 16r200D asCharacter with: 16r1F469 asCharacter).
		  (String with: 16r1F1EF asCharacter with: 16r1F1F5 asCharacter).
		  (String with: 16r845B asCharacter with: 16rE0100 asCharacter).
		  (String with: 16r304B asCharacter with: 16r3099 asCharacter).
		  (String with: 16r20BB7 asCharacter).
		  String crlf.
		  String lf }
]

{ #category : 'texts' }
UnicodeLineRulesComparison >> randomTexts: count [
	"Answer texts of 2 to 24 parts, always the same ones. A part is a character of any kind, one of an affected kind, or a piece of a Chinese or Japanese sentence."

	| all affected pieces |
	all := self kinds values asArray.
	affected := self affectedKinds.
	pieces := self pieces.
	^ (1 to: count) collect: [ :index |
			  String streamContents: [ :stream |
					  1 + (random nextInteger: 23) timesRepeat: [
							  (random nextInteger: 3)
								  caseOf: {
										  ([ 1 ] -> [ stream nextPut: (all atRandom: random) ]).
										  ([ 2 ] -> [ stream nextPut: (affected atRandom: random) ]) }
								  otherwise: [ stream nextPutAll: (pieces atRandom: random) ] ] ] ]
]

{ #category : 'initialization' }
UnicodeLineRulesComparison >> replaceSettings: associations [
	"Each association has the name of a setting and its UnicodeLineRules. A test gives me rules that are wrong."

	settings := associations
]

{ #category : 'reporting' }
UnicodeLineRulesComparison >> report [

	^ '{1} answers, {2} breaks, {3} differences' format: {
			  answers.
			  breaks.
			  differences size }
]

{ #category : 'initialization' }
UnicodeLineRulesComparison >> rulesNamed: aName [

	^ UnicodeLineRules locale: (aName copyUpTo: $@) style: ((aName includes: $=)
			   ifTrue: [ (aName copyAfter: $=) asSymbol ]
			   ifFalse: [ #default ])
]

{ #category : 'initialization' }
UnicodeLineRulesComparison >> setSettings: names [
	"The names are as ICU writes them, such as ja@lb=strict."

	settings := names collect: [ :each | each -> (self rulesNamed: each) ]
]

{ #category : 'accessing' }
UnicodeLineRulesComparison >> settings [

	^ settings
]

{ #category : 'reading' }
UnicodeLineRulesComparison >> stringIn: aLine [

	^ aLine substrings collect: [ :each | (Integer readFrom: each base: 16) asCharacter ] as: String
]

{ #category : 'accessing' }
UnicodeLineRulesComparison >> tableOfWitnesses [
	"Answer the table of the page about these rules: each text that is not cut alike by all of them, with | where a line can end."

	^ String streamContents: [ :stream |
			  self witnesses do: [ :text |
					  | cuts |
					  cuts := settings collect: [ :each | '|' join: (self linesOf: text with: each value) ].
					  cuts asSet size > 1 ifTrue: [
							  cuts do: [ :each |
									  stream
										  nextPutAll: '| `';
										  nextPutAll: (each copyReplaceAll: '|' with: '¦');
										  nextPutAll: '` ' ].
							  stream
								  nextPut: $|;
								  lf ] ] ]
]

{ #category : 'texts' }
UnicodeLineRulesComparison >> witnesses [
	"Answer the shortest text for each difference between the sets of rules, and some where all of them agree."

	^ #( 'やっ' 'コー' 'っ％' '」 っ' '人々' '3〜' '中・' '中：' '中！' '……' '中‐' '中‐a' '中–' 'a–' '中％' '5％' 'a％' '％5' '￥5' '￥(5' 'a￥' '5￥' '中“' '”中'
	     '”5' ' ”a' '〼“〼' '中。' '「中' '——' '中-' ) , {
		  (String with: $っ with: 16r3099 asCharacter with: $っ).
		  (String with: $中 with: 16rE0100 asCharacter with: $！).
		  (String with: $中 with: 16r2060 asCharacter with: $っ).
		  (String with: 16r1F600 asCharacter with: $っ).
		  (String with: $中 with: Character lf with: $っ) }
]

{ #category : 'writing' }
UnicodeLineRulesComparison >> write: texts on: aStream [

	texts do: [ :each |
			each ifNotEmpty: [
					aStream
						nextPutAll: (self codePointsOf: each);
						lf ] ]
]

{ #category : 'writing' }
UnicodeLineRulesComparison >> write: texts to: aFileReference [
	"A text without characters has no line in the file."

	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :stream | self write: texts on: stream ]
]

{ #category : 'writing' }
UnicodeLineRulesComparison >> writeLinesOf: aFileReference to: anotherFileReference [
	"Write each line of a text in UTF-8 as a text."

	self write: aFileReference contents lines to: anotherFileReference
]
