"
I hold the rules of UAX #14 for line breaks, LB1 to LB31, with no tailoring.

```smalltalk
| letter space open |
letter := UnicodeBreakClass named: #AL.
space := UnicodeBreakClass named: #SP.
open := UnicodeBreakClass named: #OP.
((UnicodeLineContext start after: letter) after: space) verdictBefore: letter. ""#break""
((UnicodeLineContext start after: open) after: space) verdictBefore: letter. ""#join""
```

My classes are the values of Line_Break as LB1 resolves them, so AI, CJ, SA, SG and XX are not among them. Their traits are the other properties the rules read: EastAsian, Initial and Final for quotation marks, UnassignedPictograph, and DottedCircle for U+25CC.

I know:

- `previous`: the class of the last character, where a combining mark leaves the class of its base (LB9);
- `note`: what a rule asks about the text before `previous`, or nil. `noteAfter:` finds it, and its names are in `noteAfterSpace`, `noteAfterQuote:`, `noteAfterHyphen` and the methods after them;
- `afterJoiner`: true right after a ZERO WIDTH JOINER, for LB8a.

The methods for the verdict are in the order of the rules, and each one ends by sending the next: the first rule that applies decides.
"
Class {
	#name : 'UnicodeLineContext',
	#superclass : 'UnicodeBreakContext',
	#instVars : [
		'note',
		'afterJoiner'
	],
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'classes' }
UnicodeLineContext class >> classForValues: values [

	^ self classNamed: (self resolve: values first category: values second) forValues: values
]

{ #category : 'classes' }
UnicodeLineContext class >> classNamed: resolved forValues: values [
	"Answer the class with this name and the traits that the values of my propertyNames give."

	| category |
	category := values second.
	(#( CM ZWJ ) includes: resolved) ifTrue: [ ^ UnicodeBreakClass named: resolved ].
	^ UnicodeBreakClass named: resolved traits: (Array streamContents: [ :traits |
				   (#( F W H ) includes: values third) ifTrue: [ traits nextPut: #EastAsian ].
				   (resolved = #QU and: [ category = #Pi ]) ifTrue: [ traits nextPut: #Initial ].
				   (resolved = #QU and: [ category = #Pf ]) ifTrue: [ traits nextPut: #Final ].
				   (category = #Cn and: [ values fourth = #Yes ]) ifTrue: [ traits nextPut: #UnassignedPictograph ] ])
]

{ #category : 'classes' }
UnicodeLineContext class >> classesOfSingleCharacters [
	"LB28a names U+25CC DOTTED CIRCLE."

	^ Dictionary with: 16r25CC -> (UnicodeBreakClass named: #AL traits: #( DottedCircle ))
]

{ #category : 'classes' }
UnicodeLineContext class >> propertyNames [

	^ #( #Line_Break #General_Category #East_Asian_Width #Extended_Pictographic )
]

{ #category : 'classes' }
UnicodeLineContext class >> resolve: lineBreak category: category [
	"LB1."

	(#( AI SG XX ) includes: lineBreak) ifTrue: [ ^ #AL ].
	lineBreak = #CJ ifTrue: [ ^ #NS ].
	lineBreak = #SA ifTrue: [
			^ (#( Mn Mc ) includes: category)
				  ifTrue: [ #CM ]
				  ifFalse: [ #AL ] ].
	^ lineBreak
]

{ #category : 'accessing' }
UnicodeLineContext class >> rulesName [
	"Answer the name of the file of ICU that has these rules."

	^ #line
]

{ #category : 'rules' }
UnicodeLineContext >> after: aClass [
	"LB9 and LB10: a combining mark leaves the class of its base, or is a letter when it has none."

	(self isCombining: aClass) ifFalse: [ ^ self class new setPrevious: aClass note: (self noteAfter: aClass) afterJoiner: false ].
	^ self hasBase
		  ifTrue: [ self class new setPrevious: previous note: note afterJoiner: (aClass is: #ZWJ) ]
		  ifFalse: [ self class new setPrevious: self letter note: nil afterJoiner: (aClass is: #ZWJ) ]
]

{ #category : 'private' }
UnicodeLineContext >> answerWhether: aBoolean at: aClass [
	"LB9: a lookahead does not see the combining marks."

	(self isCombining: aClass) ifTrue: [ ^ #skip ].
	^ aBoolean
		  ifTrue: [ #yes ]
		  ifFalse: [ #no ]
]

{ #category : 'private' }
UnicodeLineContext >> hasBase [

	^ (previous isAnyOf: #( start BK CR LF NL SP ZW )) not
]

{ #category : 'initialization' }
UnicodeLineContext >> initialize [

	super initialize.
	previous := UnicodeBreakClass named: #start.
	afterJoiner := false
]

{ #category : 'private' }
UnicodeLineContext >> isAfter: aSymbol [
	"Tell whether the last character is of this class, or only spaces follow one that is."

	^ (previous is: aSymbol) or: [ note == aSymbol ]
]

{ #category : 'private' }
UnicodeLineContext >> isAksara: aClass [

	^ (aClass isAnyOf: #( AK AS )) or: [ aClass has: #DottedCircle ]
]

{ #category : 'private' }
UnicodeLineContext >> isAlphabetic: aClass [

	^ aClass isAnyOf: #( AL HL )
]

{ #category : 'private' }
UnicodeLineContext >> isCombining: aClass [

	^ aClass isAnyOf: #( CM ZWJ )
]

{ #category : 'notes' }
UnicodeLineContext >> isInNumber [
	"After NU (SY | IS)*, for LB25."

	^ (previous is: #NU) or: [ note == #number ]
]

{ #category : 'private' }
UnicodeLineContext >> letter [

	^ UnicodeBreakClass named: #AL
]

{ #category : 'notes' }
UnicodeLineContext >> noteAfter: aClass [

	(aClass is: #SP) ifTrue: [ ^ self noteAfterSpace ].
	(aClass is: #QU) ifTrue: [ ^ self noteAfterQuote: aClass ].
	(aClass isAnyOf: #( HY HH )) ifTrue: [ ^ self noteAfterHyphen ].
	(aClass isAnyOf: #( SY IS )) ifTrue: [ ^ self isInNumber ifTrue: [ #number ] ].
	(aClass isAnyOf: #( CL CP )) ifTrue: [ ^ self isInNumber ifTrue: [ #closedNumber ] ].
	(aClass is: #VI) ifTrue: [ ^ (self isAksara: previous) ifTrue: [ #syllable ] ].
	(aClass is: #RI) ifTrue: [ ^ note == #odd ifFalse: [ #odd ] ].
	^ nil
]

{ #category : 'notes' }
UnicodeLineContext >> noteAfterHyphen [
	"#wordInitial for LB20a, #afterHebrew for LB21a."

	(previous isAnyOf: #( start BK CR LF NL SP ZW CB GL )) ifTrue: [ ^ #wordInitial ].
	^ (previous is: #HL) ifTrue: [ #afterHebrew ]
]

{ #category : 'notes' }
UnicodeLineContext >> noteAfterQuote: aClass [
	"#openingQuote for LB15a, #afterEastAsian for LB19a."

	((aClass has: #Initial) and: [ previous isAnyOf: #( start BK CR LF NL OP QU GL SP ZW ) ]) ifTrue: [ ^ #openingQuote ].
	^ (previous has: #EastAsian) ifTrue: [ #afterEastAsian ]
]

{ #category : 'notes' }
UnicodeLineContext >> noteAfterSpace [
	"What stands before the spaces, for the rules that look across them: LB8, LB14, LB15a, LB16 and LB17."

	(previous is: #SP) ifTrue: [ ^ note ].
	(previous isAnyOf: #( ZW OP B2 )) ifTrue: [ ^ previous name ].
	(previous isAnyOf: #( CL CP )) ifTrue: [ ^ #closing ].
	^ note == #openingQuote ifTrue: [ note ]
]

{ #category : 'initialization' }
UnicodeLineContext >> setPrevious: aClass note: aSymbolOrNil afterJoiner: aBoolean [

	previous := aClass.
	note := aSymbolOrNil.
	afterJoiner := aBoolean
]

{ #category : 'comparing' }
UnicodeLineContext >> state [

	^ {
		  previous.
		  note.
		  afterJoiner }
]

{ #category : 'rules' }
UnicodeLineContext >> verdictBefore: aClass [
	"LB2 to LB10."

	(previous is: #start) ifTrue: [ ^ #join ]. "LB2"
	((previous is: #CR) and: [ aClass is: #LF ]) ifTrue: [ ^ #join ]. "LB5"
	(previous isAnyOf: #( BK CR LF NL )) ifTrue: [ ^ #break ]. "LB4, LB5"
	(aClass isAnyOf: #( BK CR LF NL )) ifTrue: [ ^ #join ]. "LB6"
	(aClass isAnyOf: #( SP ZW )) ifTrue: [ ^ #join ]. "LB7"
	(self isAfter: #ZW) ifTrue: [ ^ #break ]. "LB8"
	afterJoiner ifTrue: [ ^ #join ]. "LB8a"
	(self isCombining: aClass) ifFalse: [ ^ self verdictOfJoinersBefore: aClass ].
	self hasBase ifTrue: [ ^ #join ]. "LB9"
	^ self verdictOfJoinersBefore: self letter "LB10"
]

{ #category : 'rules' }
UnicodeLineContext >> verdictOfAksarasBefore: aClass [
	"LB28a."

	((previous is: #AP) and: [ self isAksara: aClass ]) ifTrue: [ ^ #join ].
	((self isAksara: previous) and: [ aClass isAnyOf: #( VF VI ) ]) ifTrue: [ ^ #join ].
	(note == #syllable and: [ (aClass is: #AK) or: [ aClass has: #DottedCircle ] ]) ifTrue: [ ^ #join ].
	((self isAksara: previous) and: [ self isAksara: aClass ]) ifFalse: [ ^ self verdictOfLettersBefore: aClass ].
	^ self
		  when: [ :next | next is: #VF ]
		  answer: #join
		  otherwise: (self verdictOfLettersBefore: aClass)
		  rule: 'LB28a'
]

{ #category : 'rules' }
UnicodeLineContext >> verdictOfClosingQuote [
	"LB15b, and LB18 when it does not apply."

	^ self
		  when: [ :next | next isAnyOf: #( SP GL WJ CL QU CP EX IS SY BK CR LF NL ZW end ) ]
		  answer: #join
		  otherwise: #break
		  rule: 'LB15b'
]

{ #category : 'rules' }
UnicodeLineContext >> verdictOfDecimalMark [

	^ self
		  when: [ :next | next is: #NU ]
		  answer: #break
		  otherwise: #join
		  rule: 'LB15c'
]

{ #category : 'rules' }
UnicodeLineContext >> verdictOfHyphensBefore: aClass [

	((previous is: #CB) or: [ aClass is: #CB ]) ifTrue: [ ^ #break ]. "LB20"
	(note == #wordInitial and: [ self isAlphabetic: aClass ]) ifTrue: [ ^ #join ]. "LB20a"
	(aClass isAnyOf: #( BA HH HY NS )) ifTrue: [ ^ #join ]. "LB21"
	(previous is: #BB) ifTrue: [ ^ #join ]. "LB21"
	(note == #afterHebrew and: [ (aClass is: #HL) not ]) ifTrue: [ ^ #join ]. "LB21a"
	((previous is: #SY) and: [ aClass is: #HL ]) ifTrue: [ ^ #join ]. "LB21b"
	(aClass is: #IN) ifTrue: [ ^ #join ]. "LB22"
	^ self verdictOfNumbersBefore: aClass
]

{ #category : 'rules' }
UnicodeLineContext >> verdictOfJoinersBefore: aClass [

	((previous is: #WJ) or: [ aClass is: #WJ ]) ifTrue: [ ^ #join ]. "LB11"
	(previous is: #GL) ifTrue: [ ^ #join ]. "LB12"
	((aClass is: #GL) and: [ (previous isAnyOf: #( SP HY HH )) not ]) ifTrue: [ ^ #join ]. "LB12a"
	^ self verdictOfPunctuationBefore: aClass
]

{ #category : 'rules' }
UnicodeLineContext >> verdictOfLettersBefore: aClass [

	((previous is: #IS) and: [ self isAlphabetic: aClass ]) ifTrue: [ ^ #join ]. "LB29"
	(((self isAlphabetic: previous) or: [ previous is: #NU ]) and: [ (aClass is: #OP) and: [ (aClass has: #EastAsian) not ] ])
		ifTrue: [ ^ #join ]. "LB30"
	(((previous is: #CP) and: [ (previous has: #EastAsian) not ]) and: [ (self isAlphabetic: aClass) or: [ aClass is: #NU ] ])
		ifTrue: [ ^ #join ]. "LB30"
	(note == #odd and: [ aClass is: #RI ]) ifTrue: [ ^ #join ]. "LB30a"
	(((previous is: #EB) or: [ previous has: #UnassignedPictograph ]) and: [ aClass is: #EM ]) ifTrue: [ ^ #join ]. "LB30b"
	^ #break "LB31"
]

{ #category : 'rules' }
UnicodeLineContext >> verdictOfNumbersBefore: aClass [

	((self isAlphabetic: previous) and: [ aClass isAnyOf: #( NU PR PO ) ]) ifTrue: [ ^ #join ]. "LB23, LB24"
	((previous isAnyOf: #( NU PR PO )) and: [ self isAlphabetic: aClass ]) ifTrue: [ ^ #join ]. "LB23, LB24"
	((previous is: #PR) and: [ aClass isAnyOf: #( ID EB EM ) ]) ifTrue: [ ^ #join ]. "LB23a"
	((previous isAnyOf: #( ID EB EM )) and: [ aClass is: #PO ]) ifTrue: [ ^ #join ]. "LB23a"
	((self isInNumber or: [ note == #closedNumber ]) and: [ aClass isAnyOf: #( PO PR ) ]) ifTrue: [ ^ #join ]. "LB25"
	((self isInNumber or: [ previous isAnyOf: #( PO PR HY IS ) ]) and: [ aClass is: #NU ]) ifTrue: [ ^ #join ]. "LB25"
	((previous isAnyOf: #( PO PR )) and: [ aClass is: #OP ]) ifTrue: [ ^ self verdictOfOpenNumberBefore: aClass ]. "LB25"
	^ self verdictOfSyllablesBefore: aClass
]

{ #category : 'rules' }
UnicodeLineContext >> verdictOfOpenNumberBefore: aClass [
	"LB25: a sign stays with an open parenthesis when a number follows, or a decimal mark and a number."

	^ UnicodeBreakLookahead
		  rule: 'LB25'
		  decision: [ :next |
				  (next is: #IS)
					  ifTrue: [ [ :afterMark | self answerWhether: (afterMark is: #NU) at: afterMark ] ]
					  ifFalse: [ self answerWhether: (next is: #NU) at: next ] ]
		  found: #join
		  missing: (self verdictOfSyllablesBefore: aClass)
]

{ #category : 'rules' }
UnicodeLineContext >> verdictOfPunctuationBefore: aClass [

	(aClass isAnyOf: #( CL CP EX SY )) ifTrue: [ ^ #join ]. "LB13"
	(self isAfter: #OP) ifTrue: [ ^ #join ]. "LB14"
	note == #openingQuote ifTrue: [ ^ #join ]. "LB15a"
	((previous is: #SP) and: [ aClass has: #Final ]) ifTrue: [ ^ self verdictOfClosingQuote ]. "LB15b. Without a space, LB19 joins in any case"
	((previous is: #SP) and: [ aClass is: #IS ]) ifTrue: [ ^ self verdictOfDecimalMark ]. "LB15c, LB15d"
	(aClass is: #IS) ifTrue: [ ^ #join ]. "LB15d"
	((aClass is: #NS) and: [ (previous isAnyOf: #( CL CP )) or: [ note == #closing ] ]) ifTrue: [ ^ #join ]. "LB16"
	((aClass is: #B2) and: [ self isAfter: #B2 ]) ifTrue: [ ^ #join ]. "LB17"
	(previous is: #SP) ifTrue: [ ^ #break ]. "LB18"
	^ self verdictOfQuotesBefore: aClass
]

{ #category : 'rules' }
UnicodeLineContext >> verdictOfQuotesBefore: aClass [

	((aClass is: #QU) and: [ (aClass has: #Initial) not ]) ifTrue: [ ^ #join ]. "LB19"
	((previous is: #QU) and: [ (previous has: #Final) not ]) ifTrue: [ ^ #join ]. "LB19"
	((previous is: #QU) and: [ note ~~ #afterEastAsian or: [ (aClass has: #EastAsian) not ] ]) ifTrue: [ ^ #join ]. "LB19a"
	(aClass is: #QU) ifFalse: [ ^ self verdictOfHyphensBefore: aClass ].
	(previous has: #EastAsian) ifFalse: [ ^ #join ]. "LB19a"
	^ self
		  when: [ :next | (next has: #EastAsian) not ]
		  answer: #join
		  otherwise: (self verdictOfHyphensBefore: aClass)
		  rule: 'LB19a'
]

{ #category : 'rules' }
UnicodeLineContext >> verdictOfSyllablesBefore: aClass [

	((previous is: #JL) and: [ aClass isAnyOf: #( JL JV H2 H3 ) ]) ifTrue: [ ^ #join ]. "LB26"
	((previous isAnyOf: #( JV H2 )) and: [ aClass isAnyOf: #( JV JT ) ]) ifTrue: [ ^ #join ]. "LB26"
	((previous isAnyOf: #( JT H3 )) and: [ aClass is: #JT ]) ifTrue: [ ^ #join ]. "LB26"
	((previous isAnyOf: #( JL JV JT H2 H3 )) and: [ aClass is: #PO ]) ifTrue: [ ^ #join ]. "LB27"
	((previous is: #PR) and: [ aClass isAnyOf: #( JL JV JT H2 H3 ) ]) ifTrue: [ ^ #join ]. "LB27"
	((self isAlphabetic: previous) and: [ self isAlphabetic: aClass ]) ifTrue: [ ^ #join ]. "LB28"
	^ self verdictOfAksarasBefore: aClass
]

{ #category : 'private' }
UnicodeLineContext >> when: aBlock answer: aVerdict otherwise: anotherVerdict rule: aString [
	"Let the next character decide."

	aVerdict == anotherVerdict ifTrue: [ ^ aVerdict ].
	^ UnicodeBreakLookahead
		  rule: aString
		  decision: [ :next | self answerWhether: (aBlock value: next) at: next ]
		  found: aVerdict
		  missing: anotherVerdict
]
