"
I read the line rules of ICU and its locales, and write the tables of `UnicodeLineRulesData`.

`directory` holds files of ICU, unchanged: `rules` has the rules and `locales` says which locale uses which. The class of a character in these rules begins with its Line_Break property, which I read from the files of the Unicode Character Database. This makes the tables again:

```smalltalk
(UnicodeLineRulesGenerator on: 'data/icu-79.1' asFileReference unicode: 'data/18.0.0' asFileReference) generate
```

The file `line.txt` has the rules of UAX #14. For each other file I compare the sets of characters with those of `line.txt`, and keep the characters that a set gains. A character that a set loses must be in another one.

`ruleChangesIn:` answers the rules that a file adds, and those of `line.txt` that it does not have. I write no code for them: they are in the subclasses of `UnicodeTailoredLineContext`, and a test compares them with a list. When a new version of ICU changes them, this test fails.
"
Class {
	#name : 'UnicodeLineRulesGenerator',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'lineBreak',
		'files',
		'valueNames'
	],
	#category : 'UnicodeSegmentation-Generator',
	#package : 'UnicodeSegmentation-Generator'
}

{ #category : 'instance creation' }
UnicodeLineRulesGenerator class >> on: aFileReference unicode: anotherFileReference [
	"The first directory holds files of ICU, and the second one the Unicode Character Database."

	^ self new setDirectory: aFileReference unicode: anotherFileReference
]

{ #category : 'accessing' }
UnicodeLineRulesGenerator >> classChangesIn: aName [
	"Answer the code points that each class gains in this file, by the name of the class. A character that a class loses must be in another one."

	| file gained lost |
	file := self fileNamed: aName.
	gained := Dictionary new.
	lost := Set new.
	(self namesOfClassesChangedIn: file) do: [ :name |
			| now before added |
			now := self setNamed: name in: file.
			before := self defaultSetNamed: name.
			lost addAll: (before difference: now).
			added := now difference: before.
			added ifNotEmpty: [ gained at: name asSymbol put: added asArray sort ] ].
	gained do: [ :each | lost removeAllFoundIn: each ].
	lost ifNotEmpty: [ ^ self error: aName , ' has characters without a class' ].
	^ gained
]

{ #category : 'accessing' }
UnicodeLineRulesGenerator >> classTable [
	"Answer the literal array with, for each file, the classes that gain characters, and the first and the last code point of each run of them."

	^ self tableOf: self ruleNames with: [ :name :stream |
			  | changes |
			  changes := self classChangesIn: name.
			  changes keys sort do: [ :class |
					  stream
						  nextPutAll: class;
						  nextPutAll: ' #( '.
					  self writeRunsOf: (changes at: class) on: stream.
					  stream nextPutAll: ') ' ] ]
]

{ #category : 'reading' }
UnicodeLineRulesGenerator >> codePointsOf: aSymbol [
	"Answer the code points with this value of Line_Break."

	| codePoints first |
	codePoints := Set new.
	first := 0.
	lineBreak runsDo: [ :last :value |
			value = aSymbol ifTrue: [ codePoints addAll: (first to: last) ].
			first := last + 1 ].
	^ codePoints
]

{ #category : 'generating' }
UnicodeLineRulesGenerator >> compile: selector literal: aString [

	UnicodeLineRulesData class
		compile: (String streamContents: [ :stream |
					 stream
						 nextPutAll: selector;
						 cr;
						 tab;
						 nextPutAll:
							 '"UnicodeLineRulesGenerator writes this method from files of ICU, © Unicode, Inc. and others, under the Unicode License V3: see data/icu-79.1/LICENSE.txt."';
						 cr;
						 cr;
						 tab;
						 nextPutAll: '^ ';
						 nextPutAll: aString ])
		classified: 'generated data'
]

{ #category : 'reading' }
UnicodeLineRulesGenerator >> defaultSetNamed: aName [
	"Answer the characters of a class in line.txt: none when it does not have the class."

	| file |
	file := self fileNamed: 'line'.
	^ (file isClass: aName)
		  ifTrue: [ self setNamed: aName in: file ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'reading' }
UnicodeLineRulesGenerator >> fileNamed: aName [

	^ files at: aName ifAbsentPut: [ UnicodeIcuRuleFile readFrom: (directory / 'rules' / (aName , '.txt')) contents ]
]

{ #category : 'generating' }
UnicodeLineRulesGenerator >> generate [
	"Write the tables into the image, and have the next segmentation read them."

	self
		compile: #classTable literal: self classTable;
		compile: #localeTable literal: self localeTable;
		compile: #icuVersion literal: (directory basename copyAfter: $-) printString.
	UnicodeBreakContext resetAutomata
]

{ #category : 'accessing' }
UnicodeLineRulesGenerator >> localeTable [
	"Answer the literal array with, for each locale, its styles and the names of their rules."

	| locales |
	locales := self locales.
	^ self tableOf: locales keys sort with: [ :name :stream |
			  | styles |
			  styles := locales at: name.
			  styles keys sort do: [ :style |
					  stream
						  nextPutAll: style;
						  space;
						  nextPutAll: (styles at: style);
						  space ] ]
]

{ #category : 'accessing' }
UnicodeLineRulesGenerator >> locales [
	"Answer the names of the rules for each style, by locale. ICU writes `line_loose` for the style loose, and `line` for the default one. The rules for phrases are left out."

	| locales |
	locales := Dictionary new.
	(directory / 'locales') files do: [ :each | locales at: each basenameWithoutExtension put: (self readLocale: each contents) ].
	^ locales
]

{ #category : 'reading' }
UnicodeLineRulesGenerator >> namesOfClassesChangedIn: aFile [

	| defaults |
	defaults := (self fileNamed: 'line') definitions.
	^ aFile definitions keys select: [ :each |
		  (aFile isClass: each) and: [ (aFile definitions at: each) ~= (defaults at: each ifAbsent: [ '' ]) ] ]
]

{ #category : 'reading' }
UnicodeLineRulesGenerator >> readElementFrom: aStream in: aFile [
	"Answer the code points of the next part of a set: [:LineBreak = value:], \\uXXXX, $NAME, or another set."

	aStream skipSeparators.
	(aStream peekFor: $\) ifTrue: [
			aStream next.
			^ Set with: (Integer readFrom: (aStream next: 4) base: 16) ].
	(aStream peekFor: $$) ifTrue: [
			| name |
			name := String streamContents: [ :stream |
				        [ aStream atEnd not and: [ aStream peek isAlphaNumeric ] ] whileTrue: [ stream nextPut: aStream next ] ].
			^ self setNamed: name in: aFile ].
	aStream next = $[ ifFalse: [ ^ self error: 'Not a set: ' , aStream contents ].
	(aStream peekFor: $:) ifTrue: [
			| property |
			property := aStream upToAll: ':]'.
			(property beginsWith: 'LineBreak') ifFalse: [ ^ self error: 'Not the property LineBreak: ' , property ].
			^ self codePointsOf: (self valueNamed: (property copyAfter: $=) trimBoth) ].
	^ self readSetFrom: aStream in: aFile
]

{ #category : 'reading' }
UnicodeLineRulesGenerator >> readLocale: aString [
	"A line has the name of a kind and a style, and then the name of a file between quotation marks."

	| styles |
	styles := Dictionary new.
	aString lines do: [ :line |
			| name |
			name := (line copyUpTo: $:) trimBoth.
			((name = 'line' or: [ name beginsWith: 'line_' ]) and: [ (name includesSubstring: 'phrase') not ]) ifTrue: [
					| style |
					style := name = 'line'
						         ifTrue: [ #default ]
						         ifFalse: [ (name allButFirst: 5) asSymbol ].
					styles at: style put: ((line copyAfter: $") copyUpTo: $.) asSymbol ] ].
	^ styles
]

{ #category : 'reading' }
UnicodeLineRulesGenerator >> readSetFrom: aStream in: aFile [
	"Read up to the bracket that closes the set. A minus takes away the part after it."

	| codePoints |
	codePoints := Set new.
	[
		aStream skipSeparators.
		aStream peekFor: $] ] whileFalse: [
			(aStream peekFor: $-)
				ifTrue: [ codePoints removeAllFoundIn: (self readElementFrom: aStream in: aFile) ]
				ifFalse: [ codePoints addAll: (self readElementFrom: aStream in: aFile) ] ].
	^ codePoints
]

{ #category : 'accessing' }
UnicodeLineRulesGenerator >> ruleChangesIn: aName [
	"Answer the rules and the unions of sets that this file adds, then those of line.txt that it does not have."

	| now before |
	now := self statementsIn: (self fileNamed: aName).
	before := self statementsIn: (self fileNamed: 'line').
	^ {
		  (now reject: [ :each | before includes: each ]).
		  (before reject: [ :each | now includes: each ]) }
]

{ #category : 'reading' }
UnicodeLineRulesGenerator >> ruleNames [
	"Answer the names of the files that change the rules of `line`."

	^ ((directory / 'rules') files collect: [ :each | each basenameWithoutExtension ] as: Array) sort copyWithout: 'line'
]

{ #category : 'initialization' }
UnicodeLineRulesGenerator >> setDirectory: aFileReference unicode: anotherFileReference [

	directory := aFileReference.
	lineBreak := (UnicodeSegmentationDataGenerator on: anotherFileReference)
		             readProperty: #Line_Break
		             from: 'LineBreak.txt'
		             default: 'XX'.
	files := Dictionary new
]

{ #category : 'reading' }
UnicodeLineRulesGenerator >> setNamed: aName in: aFile [

	^ self readElementFrom: (aFile definitions at: aName) readStream in: aFile
]

{ #category : 'reading' }
UnicodeLineRulesGenerator >> statementsIn: aFile [

	| unions |
	unions := aFile definitions keys asArray sort reject: [ :each | aFile isClass: each ].
	^ (unions collect: [ :each |
			   '${1} = {2}' format: {
					   each.
					   (aFile definitions at: each) } ]) , aFile rules
]

{ #category : 'private' }
UnicodeLineRulesGenerator >> tableOf: names with: aBlock [
	"Answer the literal array where each name has an array after it. aBlock takes the name and a stream, and writes what is in this array."

	^ String streamContents: [ :stream |
			  stream nextPutAll: '#('.
			  names do: [ :name |
					  stream
						  cr;
						  tab;
						  tab;
						  nextPutAll: name;
						  nextPutAll: ' #( '.
					  aBlock value: name value: stream.
					  stream nextPut: $) ].
			  stream nextPutAll: ' )' ]
]

{ #category : 'reading' }
UnicodeLineRulesGenerator >> valueNamed: aString [
	"The files write a value of LineBreak in its long form, as in [:LineBreak = Hyphen:], and the Unicode Character Database in its short one. In line.txt, the name of the first set that has a value is its short form."

	valueNames ifNil: [
			valueNames := Dictionary new.
			(self fileNamed: 'line') definitions keysAndValuesDo: [ :name :set |
				(set includesSubstring: '[:LineBreak') ifTrue: [
					valueNames at: ((set copyAfter: $=) copyUpTo: $:) trimBoth put: name asSymbol ] ] ].
	^ valueNames at: aString
]

{ #category : 'private' }
UnicodeLineRulesGenerator >> writeCodePoint: codePoint on: aStream [

	aStream
		nextPutAll: '16r';
		nextPutAll: (codePoint printStringBase: 16);
		space
]

{ #category : 'private' }
UnicodeLineRulesGenerator >> writeRunsOf: codePoints on: aStream [
	"The code points are in ascending order. Write the first and the last one of each run."

	codePoints withIndexDo: [ :codePoint :index |
			(index > 1 and: [ (codePoints at: index - 1) = (codePoint - 1) ]) ifFalse: [ self writeCodePoint: codePoint on: aStream ].
			(index < codePoints size and: [ (codePoints at: index + 1) = (codePoint + 1) ]) ifFalse: [
				self writeCodePoint: codePoint on: aStream ] ]
]
