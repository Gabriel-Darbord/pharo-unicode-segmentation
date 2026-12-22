"
I hold the rules of UAX #29 for extended grapheme clusters: what a reader sees as one character.

```smalltalk
| e accent |
e := UnicodeGraphemeContext automaton classAt: $e codePoint.
accent := UnicodeGraphemeContext automaton classAt: 16r301.
(UnicodeGraphemeContext start after: e) verdictBefore: accent. ""#join""
(UnicodeGraphemeContext start after: accent) verdictBefore: e. ""#break""
```

I know:

- `previous`: the value of Grapheme_Cluster_Break of the last character, where the values that no rule tells apart have one name;
- `linked`: true after a linker of a conjunct and any extending characters, for GB9c;
- `emoji`: for GB11, #pictograph after a pictograph and any Extend, #joined after a ZERO WIDTH JOINER that follows them, else nil;
- `oddRegionalIndicators`: true when the last character is a regional indicator that has no partner before it, for GB12 and GB13.
"
Class {
	#name : 'UnicodeGraphemeContext',
	#superclass : 'UnicodeBreakContext',
	#instVars : [
		'previous',
		'linked',
		'emoji',
		'oddRegionalIndicators'
	],
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'classes' }
UnicodeGraphemeContext class >> classForValues: values [

	^ UnicodeBreakClass named: values first traits: (Array streamContents: [ :traits |
				   values second = #None ifFalse: [
						   traits nextPut: (values second = #Extend
								    ifTrue: [ #ConjunctExtend ]
								    ifFalse: [ values second ]) ].
				   values third = #Yes ifTrue: [ traits nextPut: #Pictographic ] ])
]

{ #category : 'classes' }
UnicodeGraphemeContext class >> propertyNames [

	^ #( #Grapheme_Cluster_Break #Indic_Conjunct_Break #Extended_Pictographic )
]

{ #category : 'rules' }
UnicodeGraphemeContext >> after: aClass [

	^ self class new
		  setPrevious: (self kindOf: aClass)
		  linked: ((aClass has: #Linker) or: [ linked and: [ aClass has: #ConjunctExtend ] ])
		  emoji: (self emojiAfter: aClass)
		  oddRegionalIndicators: ((aClass is: #Regional_Indicator) and: [ oddRegionalIndicators not ])
]

{ #category : 'private' }
UnicodeGraphemeContext >> emojiAfter: aClass [

	(aClass has: #Pictographic) ifTrue: [ ^ #pictograph ].
	emoji == #pictograph ifFalse: [ ^ nil ].
	(aClass is: #Extend) ifTrue: [ ^ #pictograph ].
	^ (aClass is: #ZWJ) ifTrue: [ #joined ]
]

{ #category : 'initialization' }
UnicodeGraphemeContext >> initialize [

	super initialize.
	previous := #start.
	linked := false.
	oddRegionalIndicators := false
]

{ #category : 'private' }
UnicodeGraphemeContext >> joinsHangulBefore: aClass [

	previous == #L ifTrue: [ ^ aClass isAnyOf: #( L V LV LVT ) ].
	previous == #V ifTrue: [ ^ aClass isAnyOf: #( V T ) ].
	^ previous == #T and: [ aClass is: #T ]
]

{ #category : 'private' }
UnicodeGraphemeContext >> kindOf: aClass [
	"Give one name to the values that decide the same way when they come before a boundary."

	(aClass isAnyOf: #( CR L Prepend )) ifTrue: [ ^ aClass name ].
	(aClass isAnyOf: #( LF Control )) ifTrue: [ ^ #Control ].
	(aClass isAnyOf: #( V LV )) ifTrue: [ ^ #V ].
	(aClass isAnyOf: #( T LVT )) ifTrue: [ ^ #T ].
	^ #Other
]

{ #category : 'initialization' }
UnicodeGraphemeContext >> setPrevious: aSymbol linked: aBoolean emoji: aSymbolOrNil oddRegionalIndicators: anotherBoolean [

	previous := aSymbol.
	linked := aBoolean.
	emoji := aSymbolOrNil.
	oddRegionalIndicators := anotherBoolean
]

{ #category : 'comparing' }
UnicodeGraphemeContext >> state [

	^ {
		  previous.
		  linked.
		  emoji.
		  oddRegionalIndicators }
]

{ #category : 'rules' }
UnicodeGraphemeContext >> verdictBefore: aClass [

	previous == #start ifTrue: [ ^ #join ]. "GB1 is about every text"
	(previous == #CR and: [ aClass is: #LF ]) ifTrue: [ ^ #join ]. "GB3"
	(#( CR Control ) includes: previous) ifTrue: [ ^ #break ]. "GB4"
	(aClass isAnyOf: #( Control CR LF )) ifTrue: [ ^ #break ]. "GB5"
	(self joinsHangulBefore: aClass) ifTrue: [ ^ #join ]. "GB6, GB7, GB8"
	(aClass isAnyOf: #( Extend ZWJ SpacingMark )) ifTrue: [ ^ #join ]. "GB9, GB9a"
	previous == #Prepend ifTrue: [ ^ #join ]. "GB9b"
	(linked and: [ aClass has: #Consonant ]) ifTrue: [ ^ #join ]. "GB9c"
	(emoji == #joined and: [ aClass has: #Pictographic ]) ifTrue: [ ^ #join ]. "GB11"
	(oddRegionalIndicators and: [ aClass is: #Regional_Indicator ]) ifTrue: [ ^ #join ]. "GB12, GB13"
	^ #break "GB999"
]
