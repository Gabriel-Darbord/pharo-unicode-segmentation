"
I am one case of the file `rbbitst.txt` of ICU: a string, the locale and the kind of boundary it is about, `word` or `line`, and the boundaries that the file asks for. `UnicodeIcuCaseReader` makes me.

The boundaries are indices of characters, as those of `UnicodeSegmentation>>boundaries`.
"
Class {
	#name : 'UnicodeIcuCase',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'locale',
		'string',
		'boundaries'
	],
	#category : 'UnicodeSegmentation-DictionaryTests-Support',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
UnicodeIcuCase class >> kind: aSymbol locale: aLocale string: aString boundaries: integers [

	^ self new
		  setKind: aSymbol
		  locale: aLocale
		  string: aString
		  boundaries: integers
]

{ #category : 'accessing' }
UnicodeIcuCase >> boundaries [
	"Answer what the file asks for."

	^ boundaries
]

{ #category : 'accessing' }
UnicodeIcuCase >> kind [

	^ kind
]

{ #category : 'accessing' }
UnicodeIcuCase >> lineRules [
	"A locale such as ja@lb=loose has the style after its name. This project has nothing for the key lw."

	| style |
	style := (locale includesSubstring: '@lb=')
		         ifTrue: [ (locale copyAfterLast: $=) asSymbol ]
		         ifFalse: [ #default ].
	^ UnicodeLineRules locale: (locale copyUpTo: $@) style: style
]

{ #category : 'accessing' }
UnicodeIcuCase >> locale [

	^ locale
]

{ #category : 'accessing' }
UnicodeIcuCase >> segmentation [
	"Answer the segments of the string with the dictionaries of this project, and with the line rules of the locale."

	^ kind = #word
		  ifTrue: [ UnicodeDictionaryWords on: string ]
		  ifFalse: [ UnicodeDictionaryLines on: string rules: self lineRules ]
]

{ #category : 'initialization' }
UnicodeIcuCase >> setKind: aSymbol locale: aLocale string: aString boundaries: integers [

	kind := aSymbol.
	locale := aLocale.
	string := aString.
	boundaries := integers
]

{ #category : 'accessing' }
UnicodeIcuCase >> string [

	^ string
]
