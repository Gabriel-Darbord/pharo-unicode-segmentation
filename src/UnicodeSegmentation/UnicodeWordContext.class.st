"
I hold the default rules of UAX #29 for words, WB1 to WB999.

```smalltalk
| letter dot |
letter := UnicodeBreakClass named: #ALetter.
dot := UnicodeBreakClass named: #MidNumLet.
(UnicodeWordContext start after: letter) verdictBefore: dot. ""a UnicodeBreakLookahead(WB6)""
((UnicodeWordContext start after: letter) after: dot) verdictBefore: letter. ""#join""
```

I know:

- `previous`: the value of Word_Break of the last character that WB4 does not ignore, or #Other for the values no rule asks about;
- `bridge`: after a letter or a digit and a mark such as an apostrophe, what the next character must be to stay in the word: #letter, #Hebrew_Letter or #Numeric, else nil;
- `afterJoiner`: true right after a ZERO WIDTH JOINER, for WB3c;
- `oddRegionalIndicators`: true when the last character is a regional indicator that has no partner before it, for WB15 and WB16.

The trait WordLike of a class does not come from a rule. It marks letters and numbers, so that `UnicodeWords` can tell a word from what stands between words.
"
Class {
	#name : 'UnicodeWordContext',
	#superclass : 'UnicodeBreakContext',
	#instVars : [
		'previous',
		'bridge',
		'afterJoiner',
		'oddRegionalIndicators'
	],
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'classes' }
UnicodeWordContext class >> classForValues: values [

	^ UnicodeBreakClass named: values first traits: (Array streamContents: [ :traits |
				   values second = #Yes ifTrue: [ traits nextPut: #Pictographic ].
				   (self isWordLike: values first category: values third) ifTrue: [ traits nextPut: #WordLike ] ])
]

{ #category : 'classes' }
UnicodeWordContext class >> isWordLike: aWordBreak category: aCategory [
	"A letter or a number, of any script."

	^ (#( ALetter #Hebrew_Letter Katakana Numeric ) includes: aWordBreak) or: [ 'LN' includes: aCategory first ]
]

{ #category : 'classes' }
UnicodeWordContext class >> propertyNames [

	^ #( #Word_Break #Extended_Pictographic #General_Category )
]

{ #category : 'rules' }
UnicodeWordContext >> after: aClass [

	(self ignores: aClass) ifTrue: [ ^ self afterIgnored: aClass ].
	^ self class new
		  setPrevious: (self kindOf: aClass)
		  bridge: (self bridgeAfter: aClass)
		  afterJoiner: false
		  oddRegionalIndicators: ((aClass is: #Regional_Indicator) and: [ oddRegionalIndicators not ])
]

{ #category : 'private' }
UnicodeWordContext >> afterIgnored: aClass [
	"WB4: the character is as good as absent, but two spaces are no longer side by side for WB3d. After a line end or the start of the text it is not ignored, and stands for itself."

	^ self class new
		  setPrevious: ((#( start CR Newline WSegSpace ) includes: previous)
				   ifTrue: [ #Other ]
				   ifFalse: [ previous ])
		  bridge: bridge
		  afterJoiner: (aClass is: #ZWJ)
		  oddRegionalIndicators: oddRegionalIndicators
]

{ #category : 'private' }
UnicodeWordContext >> bridgeAfter: aClass [

	(self isAfterLetter and: [ self isMiddleOfLetters: aClass ]) ifTrue: [ ^ #letter ].
	(previous == #Hebrew_Letter and: [ aClass is: #Double_Quote ]) ifTrue: [ ^ #Hebrew_Letter ].
	(previous == #Numeric and: [ self isMiddleOfNumber: aClass ]) ifTrue: [ ^ #Numeric ].
	^ nil
]

{ #category : 'private' }
UnicodeWordContext >> ignores: aClass [

	^ aClass isAnyOf: #( Extend Format ZWJ )
]

{ #category : 'initialization' }
UnicodeWordContext >> initialize [

	super initialize.
	previous := #start.
	afterJoiner := false.
	oddRegionalIndicators := false
]

{ #category : 'private' }
UnicodeWordContext >> isAfterLetter [

	^ previous == #ALetter or: [ previous == #Hebrew_Letter ]
]

{ #category : 'private' }
UnicodeWordContext >> isLetter: aClass [

	^ aClass isAnyOf: #( ALetter #Hebrew_Letter )
]

{ #category : 'private' }
UnicodeWordContext >> isMiddleOfLetters: aClass [

	^ aClass isAnyOf: #( MidLetter MidNumLet #Single_Quote )
]

{ #category : 'private' }
UnicodeWordContext >> isMiddleOfNumber: aClass [

	^ aClass isAnyOf: #( MidNum MidNumLet #Single_Quote )
]

{ #category : 'private' }
UnicodeWordContext >> joinIfNext: aBlock rule: aString [
	"The rule asks for one more character, and does not see those that WB4 ignores."

	^ UnicodeBreakLookahead
		  rule: aString
		  decision: [ :next |
				  (self ignores: next)
					  ifTrue: [ #skip ]
					  ifFalse: [
							  (aBlock value: next)
								  ifTrue: [ #yes ]
								  ifFalse: [ #no ] ] ]
		  found: #join
		  missing: #break
]

{ #category : 'private' }
UnicodeWordContext >> joinWhen: aBoolean [

	^ aBoolean
		  ifTrue: [ #join ]
		  ifFalse: [ #break ]
]

{ #category : 'private' }
UnicodeWordContext >> joinsAcrossMark: aClass [

	bridge ifNil: [ ^ false ].
	^ bridge == #letter
		  ifTrue: [ self isLetter: aClass ]
		  ifFalse: [ aClass is: bridge ]
]

{ #category : 'private' }
UnicodeWordContext >> kindOf: aClass [

	(aClass isAnyOf: #( CR ALetter #Hebrew_Letter Numeric Katakana ExtendNumLet WSegSpace )) ifTrue: [ ^ aClass name ].
	(aClass isAnyOf: #( LF Newline )) ifTrue: [ ^ #Newline ].
	^ #Other
]

{ #category : 'initialization' }
UnicodeWordContext >> setPrevious: aSymbol bridge: aSymbolOrNil afterJoiner: aBoolean oddRegionalIndicators: anotherBoolean [

	previous := aSymbol.
	bridge := aSymbolOrNil.
	afterJoiner := aBoolean.
	oddRegionalIndicators := anotherBoolean
]

{ #category : 'comparing' }
UnicodeWordContext >> state [

	^ {
		  previous.
		  bridge.
		  afterJoiner.
		  oddRegionalIndicators }
]

{ #category : 'rules' }
UnicodeWordContext >> verdictAfterLetterBefore: aClass [

	((self isLetter: aClass) or: [ aClass isAnyOf: #( Numeric ExtendNumLet ) ]) ifTrue: [ ^ #join ]. "WB5, WB9, WB13a"
	previous == #Hebrew_Letter ifTrue: [
			(aClass is: #Single_Quote) ifTrue: [ ^ #join ]. "WB7a"
			(aClass is: #Double_Quote) ifTrue: [ ^ self joinIfNext: [ :next | next is: #Hebrew_Letter ] rule: 'WB7b' ] ].
	(self isMiddleOfLetters: aClass) ifTrue: [ ^ self joinIfNext: [ :next | self isLetter: next ] rule: 'WB6' ].
	^ #break
]

{ #category : 'rules' }
UnicodeWordContext >> verdictAfterNumberBefore: aClass [

	((self isLetter: aClass) or: [ aClass isAnyOf: #( Numeric ExtendNumLet ) ]) ifTrue: [ ^ #join ]. "WB8, WB10, WB13a"
	(self isMiddleOfNumber: aClass) ifTrue: [ ^ self joinIfNext: [ :next | next is: #Numeric ] rule: 'WB12' ].
	^ #break
]

{ #category : 'rules' }
UnicodeWordContext >> verdictBefore: aClass [

	previous == #start ifTrue: [ ^ #join ]. "WB1 is about every text"
	(previous == #CR and: [ aClass is: #LF ]) ifTrue: [ ^ #join ]. "WB3"
	(#( CR Newline ) includes: previous) ifTrue: [ ^ #break ]. "WB3a"
	(aClass isAnyOf: #( Newline CR LF )) ifTrue: [ ^ #break ]. "WB3b"
	(afterJoiner and: [ aClass has: #Pictographic ]) ifTrue: [ ^ #join ]. "WB3c"
	(previous == #WSegSpace and: [ aClass is: #WSegSpace ]) ifTrue: [ ^ #join ]. "WB3d"
	(self ignores: aClass) ifTrue: [ ^ #join ]. "WB4"
	(self joinsAcrossMark: aClass) ifTrue: [ ^ #join ]. "WB7, WB7c, WB11"
	self isAfterLetter ifTrue: [ ^ self verdictAfterLetterBefore: aClass ].
	previous == #Numeric ifTrue: [ ^ self verdictAfterNumberBefore: aClass ].
	previous == #Katakana ifTrue: [ ^ self joinWhen: (aClass isAnyOf: #( Katakana ExtendNumLet )) ]. "WB13, WB13a"
	previous == #ExtendNumLet ifTrue: [ "WB13a, WB13b"
		^ self joinWhen: (aClass isAnyOf: #( ExtendNumLet ALetter #Hebrew_Letter Numeric Katakana )) ].
	^ self joinWhen: (oddRegionalIndicators and: [ aClass is: #Regional_Indicator ]) "WB15, WB16, WB999"
]
