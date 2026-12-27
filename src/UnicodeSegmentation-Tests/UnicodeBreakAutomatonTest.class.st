Class {
	#name : 'UnicodeBreakAutomatonTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeBreakAutomatonTest >> automata [
	"Those of every kind of segmentation, and of the line rules for a locale and a style."

	^ (UnicodeBreakContext subclasses collect: [ :each | each automaton ])
	  , (UnicodeTailoredLineContext allSubclasses collect: [ :each | each automaton ])
]

{ #category : 'tests' }
UnicodeBreakAutomatonTest >> testLinesHaveOnlyResolvedClasses [
	"LB1."

	UnicodeLineContext automaton classes do: [ :class | self deny: (class isAnyOf: #( AI CJ SA SG XX )) ]
]

{ #category : 'tests' }
UnicodeBreakAutomatonTest >> testLoadResetsAutomata [
	"Do what Metacello does after it loads the package: an update must not keep the tables of the old version."

	| automaton package |
	automaton := UnicodeGraphemeContext automaton.
	package := BaselineOfUnicodeSegmentation version packages detect: [ :each | each name = 'UnicodeSegmentation' ].
	BaselineOfUnicodeSegmentation new perform: package postLoadDoIt value.
	self deny: UnicodeGraphemeContext automaton identicalTo: automaton
]

{ #category : 'tests' }
UnicodeBreakAutomatonTest >> testResetAutomata [

	| automaton |
	automaton := UnicodeGraphemeContext automaton.
	self assert: UnicodeGraphemeContext automaton identicalTo: automaton.
	UnicodeBreakContext resetAutomata.
	self deny: UnicodeGraphemeContext automaton identicalTo: automaton.
	self assert: UnicodeGraphemeContext automaton classes equals: automaton classes
]

{ #category : 'tests' }
UnicodeBreakAutomatonTest >> testResets [
	"A reset is the context after the character, whatever comes before."

	self automata do: [ :automaton |
			'aZ中' do: [ :character |
					| reset |
					reset := automaton contexts at: (automaton resetAt: character asInteger).
					automaton contexts do: [ :context | self assert: (context after: (automaton classAt: character asInteger)) equals: reset ] ] ].
	self assert: (UnicodeGraphemeContext automaton resetAt: 16r1F1EB) equals: 0
]

{ #category : 'tests' }
UnicodeBreakAutomatonTest >> testStartNeverBreaks [

	UnicodeBreakContext subclassesDo: [ :contextClass |
		contextClass automaton classes do: [ :class | self assert: (contextClass start verdictBefore: class) equals: #join ] ]
]

{ #category : 'tests' }
UnicodeBreakAutomatonTest >> testTransitionsFollowTheContexts [

	self automata do: [ :automaton |
			automaton contexts doWithIndex: [ :context :contextNumber |
					automaton classes doWithIndex: [ :class :classNumber |
						self
							assert: (automaton contexts at: (automaton contextAfter: classNumber from: contextNumber))
							equals: (context after: class) ] ] ]
]
