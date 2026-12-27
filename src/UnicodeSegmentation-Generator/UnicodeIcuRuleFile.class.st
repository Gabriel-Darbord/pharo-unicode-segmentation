"
I am one file of break rules of ICU, such as `line_loose_cj.txt`. I know its definitions of sets, by name, and its rules in the order of the file. I drop the comments, and write any white space as one space.

```smalltalk
| file |
file := UnicodeIcuRuleFile readFrom: '$ID = [:LineBreak =  Ideographic:]; # a comment
$ID $CM* $HY;'.
file definitions at: 'ID'. ""'[:LineBreak = Ideographic:]'""
file rules first. ""'$ID $CM* $HY'""
```

A definition is a class of characters when it reads the property LineBreak, or when it is a list of characters. The others are unions that the rules use, such as `$AL_FOLLOW`.
"
Class {
	#name : 'UnicodeIcuRuleFile',
	#superclass : 'Object',
	#instVars : [
		'definitions',
		'rules'
	],
	#category : 'UnicodeSegmentation-Generator',
	#package : 'UnicodeSegmentation-Generator'
}

{ #category : 'instance creation' }
UnicodeIcuRuleFile class >> readFrom: aString [
	"aString is the contents of a file of rules."

	^ self new readFrom: aString
]

{ #category : 'accessing' }
UnicodeIcuRuleFile >> definitions [

	^ definitions
]

{ #category : 'initialization' }
UnicodeIcuRuleFile >> initialize [

	super initialize.
	definitions := Dictionary new.
	rules := OrderedCollection new
]

{ #category : 'testing' }
UnicodeIcuRuleFile >> isClass: aName [
	"Tell whether this definition is a class of characters, and not a union that the rules use."

	| set |
	set := definitions at: aName ifAbsent: [ ^ false ].
	^ (set includesSubstring: '[:LineBreak') or: [ set beginsWith: '[\u' ]
]

{ #category : 'reading' }
UnicodeIcuRuleFile >> readFrom: aString [
	"No set and no string of these files holds a # or a semicolon."

	| text |
	text := String space join: (aString lines collect: [ :line | line copyUpTo: $# ]).
	(text splitOn: $;) do: [ :each |
			| statement |
			statement := String space join: each substrings.
			statement ifNotEmpty: [ self readStatement: statement ] ]
]

{ #category : 'reading' }
UnicodeIcuRuleFile >> readStatement: aString [

	| words |
	words := aString substrings.
	(words size > 2 and: [ words second = '=' ])
		ifTrue: [ definitions at: words first allButFirst put: (String space join: (words allButFirst: 2)) ]
		ifFalse: [ rules add: aString ]
]

{ #category : 'accessing' }
UnicodeIcuRuleFile >> rules [

	^ rules
]
