"
I hold the default rules of UAX #29 for sentences, SB1 to SB998.

```smalltalk
| lower dot space |
lower := UnicodeBreakClass named: #Lower.
dot := UnicodeBreakClass named: #ATerm.
space := UnicodeBreakClass named: #Sp.
((UnicodeSentenceContext start after: dot) after: space) verdictBefore: lower. ""#join""
((UnicodeSentenceContext start after: dot) after: space) verdictBefore: (UnicodeBreakClass named: #Upper). ""#break""
```

I know:

- `previous`: #start, #CR, #ParaSep, #cased after an upper or lower case letter, else #Other;
- `terminator`: #ATerm after a full stop, #STerm after another end of sentence such as a question mark, nil when the sentence goes on;
- `stage`: what has come after the terminator: #terminator for nothing, #close for closing marks, #spaces for spaces;
- `afterCased`: true right after a full stop that follows an upper or lower case letter, for SB7.
"
Class {
	#name : 'UnicodeSentenceContext',
	#superclass : 'UnicodeBreakContext',
	#instVars : [
		'previous',
		'terminator',
		'stage',
		'afterCased'
	],
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'classes' }
UnicodeSentenceContext class >> classForValues: values [

	^ UnicodeBreakClass named: values first
]

{ #category : 'classes' }
UnicodeSentenceContext class >> propertyNames [

	^ #( #Sentence_Break )
]

{ #category : 'rules' }
UnicodeSentenceContext >> after: aClass [

	(self ignores: aClass) ifTrue: [ ^ self ].
	(self isTerminator: aClass) ifTrue: [
		^ self class new setTerminator: aClass name stage: #terminator afterCased: (previous == #cased and: [ aClass is: #ATerm ]) ].
	terminator ifNotNil: [
			((aClass is: #Close) and: [ stage ~~ #spaces ]) ifTrue: [
				^ self class new setTerminator: terminator stage: #close afterCased: false ].
			(aClass is: #Sp) ifTrue: [ ^ self class new setTerminator: terminator stage: #spaces afterCased: false ] ].
	^ self class new setPrevious: (self kindOf: aClass)
]

{ #category : 'private' }
UnicodeSentenceContext >> decideNextLetter: aClass [

	(aClass is: #Lower) ifTrue: [ ^ #yes ].
	(aClass isAnyOf: #( OLetter Upper end )) ifTrue: [ ^ #no ].
	((self isParagraphEnd: aClass) or: [ self isTerminator: aClass ]) ifTrue: [ ^ #no ].
	^ #skip
]

{ #category : 'private' }
UnicodeSentenceContext >> ignores: aClass [
	"SB5. At the start of a paragraph the character is not ignored, and stands for itself."

	^ (aClass isAnyOf: #( Extend Format )) and: [ (#( start CR ParaSep ) includes: previous) not ]
]

{ #category : 'initialization' }
UnicodeSentenceContext >> initialize [

	super initialize.
	previous := #start.
	afterCased := false
]

{ #category : 'private' }
UnicodeSentenceContext >> isParagraphEnd: aClass [

	^ aClass isAnyOf: #( Sep CR LF )
]

{ #category : 'private' }
UnicodeSentenceContext >> isTerminator: aClass [

	^ aClass isAnyOf: #( ATerm STerm )
]

{ #category : 'private' }
UnicodeSentenceContext >> joinsRightAfterFullStop: aClass [

	^ terminator == #ATerm and: [ (aClass is: #Numeric) or: [ afterCased and: [ aClass is: #Upper ] ] ]
]

{ #category : 'private' }
UnicodeSentenceContext >> kindOf: aClass [

	(aClass is: #CR) ifTrue: [ ^ #CR ].
	(aClass isAnyOf: #( Sep LF )) ifTrue: [ ^ #ParaSep ].
	(aClass isAnyOf: #( Upper Lower )) ifTrue: [ ^ #cased ].
	^ #Other
]

{ #category : 'initialization' }
UnicodeSentenceContext >> setPrevious: aSymbol [

	previous := aSymbol
]

{ #category : 'initialization' }
UnicodeSentenceContext >> setTerminator: aSymbol stage: aStage afterCased: aBoolean [

	previous := #Other.
	terminator := aSymbol.
	stage := aStage.
	afterCased := aBoolean
]

{ #category : 'comparing' }
UnicodeSentenceContext >> state [

	^ {
		  previous.
		  terminator.
		  stage.
		  afterCased }
]

{ #category : 'rules' }
UnicodeSentenceContext >> verdictAfterFullStopBefore: aClass [
	"SB8: the sentence goes on when the next letter is a small one."

	| answer |
	answer := self decideNextLetter: aClass.
	answer == #yes ifTrue: [ ^ #join ].
	answer == #no ifTrue: [ ^ #break ].
	^ UnicodeBreakLookahead
		  rule: 'SB8'
		  decision: [ :next | self decideNextLetter: next ]
		  found: #join
		  missing: #break
]

{ #category : 'rules' }
UnicodeSentenceContext >> verdictBefore: aClass [

	previous == #start ifTrue: [ ^ #join ]. "SB1 is about every text"
	(previous == #CR and: [ aClass is: #LF ]) ifTrue: [ ^ #join ]. "SB3"
	(#( CR ParaSep ) includes: previous) ifTrue: [ ^ #break ]. "SB4"
	(self ignores: aClass) ifTrue: [ ^ #join ]. "SB5"
	terminator ifNil: [ ^ #join ]. "SB998"
	(stage == #terminator and: [ self joinsRightAfterFullStop: aClass ]) ifTrue: [ ^ #join ]. "SB6, SB7"
	(aClass is: #SContinue) ifTrue: [ ^ #join ]. "SB8a"
	(self isTerminator: aClass) ifTrue: [ ^ #join ]. "SB8a"
	(stage ~~ #spaces and: [ aClass is: #Close ]) ifTrue: [ ^ #join ]. "SB9"
	((aClass is: #Sp) or: [ self isParagraphEnd: aClass ]) ifTrue: [ ^ #join ]. "SB9, SB10"
	terminator == #ATerm ifTrue: [ ^ self verdictAfterFullStopBefore: aClass ].
	^ #break "SB11"
]
