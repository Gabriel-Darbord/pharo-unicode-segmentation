Class {
	#name : 'UnicodeWordsTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
UnicodeWordsTest >> testIsWordAt [

	| words |
	words := UnicodeWords on: 'one, 2'.
	self assert: ((1 to: 6) collect: [ :index | words isWordAt: index ]) equals: #( true true true false false true ).
	self should: [ words isWordAt: 7 ] raise: SubscriptOutOfBounds
]

{ #category : 'tests' }
UnicodeWordsTest >> testSegments [

	self
		assert: (UnicodeWords on: 'Can''t stop: e.g. 3,456.78!') asArray
		equals: #( 'Can''t' ' ' 'stop' ':' ' ' 'e.g' '.' ' ' '3,456.78' '!' )
]

{ #category : 'tests' }
UnicodeWordsTest >> testWords [

	self assert: (UnicodeWords on: 'Can''t stop: e.g. 3,456.78!') words equals: #( 'Can''t' 'stop' 'e.g' '3,456.78' ).
	self assertEmpty: (UnicodeWords on: ' ... _ - ') words
]

{ #category : 'tests' }
UnicodeWordsTest >> testWordsDoStopsEarly [

	| count |
	count := 0.
	(UnicodeWords on: 'one two three') wordsDo: [ :each |
			count := count + 1.
			each = 'two' ifTrue: [ ^ self assert: count equals: 2 ] ].
	self fail
]

{ #category : 'tests' }
UnicodeWordsTest >> testWordsOfOtherScripts [
	"Hebrew, Katakana, an ideograph, a Thai word, and a circled number."

	#( 'שלום' 'カタカナ' '中' '①' ) do: [ :each | self assert: (UnicodeWords on: each , ' - ') words equals: { each } ].
	self assert: ('' join: (UnicodeWords on: 'ภาษา') words) equals: 'ภาษา'
]
