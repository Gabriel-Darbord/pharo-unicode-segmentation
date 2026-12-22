"
I am the answer of a rule that needs to see more text than the next character. For example, WB6 keeps a letter and a colon together only when a letter follows the colon.

I start after the next character. `decision` is a block that takes the `UnicodeBreakClass` of a character, or the class named #end at the end of the text. It answers:

- #skip to look at the character after it,
- #yes when the rule applies,
- #no when it does not,
- another block to go on with that block from the character after it.

My verdict is `found` when the rule applies and `missing` when it does not; each is #join or #break. `rule` names the rule, for the reader and to compare me with another lookahead.

```smalltalk
UnicodeBreakLookahead
	rule: 'WB6'
	decision: [ :class |
		(class isAnyOf: #( Extend Format ZWJ ))
			ifTrue: [ #skip ]
			ifFalse: [ (class isAnyOf: #( ALetter #'Hebrew_Letter' )) ifTrue: [ #yes ] ifFalse: [ #no ] ] ]
	found: #join
	missing: #break
```

`UnicodeBreakAutomaton` asks the blocks once for each class and keeps the answers in `decisions`: one byte array for each block, with one entry for each class and a last one for the end of the text.
"
Class {
	#name : 'UnicodeBreakLookahead',
	#superclass : 'Object',
	#instVars : [
		'rule',
		'decision',
		'found',
		'missing',
		'decisions'
	],
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'instance creation' }
UnicodeBreakLookahead class >> rule: aString decision: aBlock found: foundVerdict missing: missingVerdict [
	"Each verdict is #join or #break."

	^ self new
		  setRule: aString
		  decision: aBlock
		  found: foundVerdict
		  missing: missingVerdict
]

{ #category : 'comparing' }
UnicodeBreakLookahead >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self species = anObject species ifFalse: [ ^ false ].
	^ rule = anObject rule and: [ found = anObject found and: [ missing = anObject missing ] ]
]

{ #category : 'testing' }
UnicodeBreakLookahead >> breaksIn: aString after: anIndex with: anAutomaton [
	"Tell whether there is a boundary before the character at anIndex, from the characters after it."

	| position step answers answer |
	position := anIndex.
	step := 1.
	answers := decisions at: 1.
	[
		position := position + 1.
		answer := answers at: (position > aString size
				           ifTrue: [ answers size ]
				           ifFalse: [ anAutomaton classNumberAt: (aString at: position) asInteger ]).
		answer = 2 ifTrue: [ ^ found == #break ].
		answer = 3 ifTrue: [ ^ missing == #break ].
		answer = 4 ifTrue: [ answers := decisions at: (step := step + 1) ] ] repeat
]

{ #category : 'accessing' }
UnicodeBreakLookahead >> found [

	^ found
]

{ #category : 'comparing' }
UnicodeBreakLookahead >> hash [

	^ (rule hash bitXor: found hash) bitXor: missing hash
]

{ #category : 'accessing' }
UnicodeBreakLookahead >> missing [

	^ missing
]

{ #category : 'initialization' }
UnicodeBreakLookahead >> prepareFor: classes [
	"Ask the blocks about every class, and keep the answers as numbers: 1 to skip, 2 for yes, 3 for no, 4 to go on with the next block. The last number of each table is for the end of the text."

	| block next |
	block := decision.
	decisions := Array streamContents: [ :stream |
			             [ block isNil ] whileFalse: [
					             next := nil.
					             stream nextPut: ((classes copyWith: (UnicodeBreakClass named: #end)) collect: [ :class |
								              | answer |
								              answer := block value: class.
								              #( skip yes no ) indexOf: answer ifAbsent: [
										              next := answer.
										              4 ] ]).
					             block := next ] ]
]

{ #category : 'printing' }
UnicodeBreakLookahead >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: rule;
		nextPut: $)
]

{ #category : 'accessing' }
UnicodeBreakLookahead >> rule [

	^ rule
]

{ #category : 'initialization' }
UnicodeBreakLookahead >> setRule: aString decision: aBlock found: foundVerdict missing: missingVerdict [

	rule := aString.
	decision := aBlock.
	found := foundVerdict.
	missing := missingVerdict
]
