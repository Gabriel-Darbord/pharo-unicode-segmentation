Class {
	#name : 'UnicodeGraphemesTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeGraphemesTest >> graphemes: codePoints [
	"Answer the sizes of the graphemes."

	^ ((UnicodeGraphemes on: (self string: codePoints)) collect: [ :each | each size ]) asArray
]

{ #category : 'running' }
UnicodeGraphemesTest >> string: codePoints [

	^ codePoints collect: [ :each | each asCharacter ] as: String
]

{ #category : 'tests' }
UnicodeGraphemesTest >> testAccent [

	self assert: (self graphemes: #( 16r65 16r301 16r65 )) equals: #( 2 1 )
]

{ #category : 'tests' }
UnicodeGraphemesTest >> testDevanagariConjunct [
	"KA, VIRAMA, SSA is one conjunct (GB9c). Without the virama they are two letters."

	self assert: (self graphemes: #( 16r915 16r94D 16r937 )) equals: #( 3 ).
	self assert: (self graphemes: #( 16r915 16r937 )) equals: #( 1 1 )
]

{ #category : 'tests' }
UnicodeGraphemesTest >> testEmojiFamily [
	"Man, woman, girl, joined."

	self assert: (self graphemes: #( 16r1F468 16r200D 16r1F469 16r200D 16r1F467 )) equals: #( 5 ).
	self assert: (self graphemes: #( 16r1F468 16r1F469 )) equals: #( 1 1 )
]

{ #category : 'tests' }
UnicodeGraphemesTest >> testEmojiWithSkinTone [

	self assert: (self graphemes: #( 16r1F44D 16r1F3FD 16r1F44D )) equals: #( 2 1 )
]

{ #category : 'tests' }
UnicodeGraphemesTest >> testFlags [

	self assert: (self graphemes: #( 16r1F1EB 16r1F1F7 16r1F1EF 16r1F1F5 16r1F1EB )) equals: #( 2 2 1 )
]

{ #category : 'tests' }
UnicodeGraphemesTest >> testHangul [

	self assert: (self graphemes: #( 16r1100 16r1161 16r11A8 16rAC00 16r11A8 )) equals: #( 3 2 )
]

{ #category : 'tests' }
UnicodeGraphemesTest >> testLineEnd [

	self assert: (self graphemes: #( 13 10 10 13 )) equals: #( 2 1 1 )
]

{ #category : 'tests' }
UnicodeGraphemesTest >> testTruncate [

	self assert: ((UnicodeGraphemes on: 'Hello world') truncateTo: 5) equals: 'Hell…'.
	self assert: ((UnicodeGraphemes on: 'Hello world') truncateTo: 8 ellipsis: '...') equals: 'Hello...'.
	self assert: ((UnicodeGraphemes on: 'Hello world') truncateTo: 5 ellipsis: '') equals: 'Hello'
]

{ #category : 'tests' }
UnicodeGraphemesTest >> testTruncateKeepsWholeGraphemes [

	| flags |
	flags := self string: #( 16r1F1EB 16r1F1F7 16r1F1EF 16r1F1F5 16r1F1EE 16r1F1F9 ).
	self assert: ((UnicodeGraphemes on: flags) truncateTo: 2) equals: (flags first: 2) , '…'
]

{ #category : 'tests' }
UnicodeGraphemesTest >> testTruncateShortString [

	self assert: ((UnicodeGraphemes on: 'Hello') truncateTo: 5) equals: 'Hello'.
	self assert: ((UnicodeGraphemes on: 'Hello') truncateTo: 100) equals: 'Hello'.
	self assert: ((UnicodeGraphemes on: '') truncateTo: 0) equals: ''
]

{ #category : 'tests' }
UnicodeGraphemesTest >> testTruncateToLessThanTheEllipsis [

	self assert: ((UnicodeGraphemes on: 'Hello') truncateTo: 2 ellipsis: '...') equals: '..'.
	self assert: ((UnicodeGraphemes on: 'Hello') truncateTo: 1) equals: '…'.
	self assert: ((UnicodeGraphemes on: 'Hello') truncateTo: 0) equals: ''.
	self assert: ((UnicodeGraphemes on: 'Hello') truncateTo: -1) equals: ''
]
