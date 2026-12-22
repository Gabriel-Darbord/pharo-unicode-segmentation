Class {
	#name : 'UnicodeLineWrapperTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
UnicodeLineWrapperTest >> testEmptyString [

	self assertEmpty: (self wrap: '' to: 10)
]

{ #category : 'tests' }
UnicodeLineWrapperTest >> testFewMeasures [
	"A line of n words asks for a number of measures that grows as the logarithm of n."

	| count string |
	count := 0.
	string := String streamContents: [ :stream | 1000 timesRepeat: [ stream nextPutAll: 'ab ' ] ].
	self
		assert: ((UnicodeLines on: string) wrapTo: 299 measuredBy: [ :text |
					 count := count + 1.
					 text size ]) size
		equals: 10.
	self assert: count < 200
]

{ #category : 'tests' }
UnicodeLineWrapperTest >> testIntervals [

	self
		assert: ((UnicodeLines on: 'one  two' , String lf , 'three') wrapIntervalsTo: 5 measuredBy: [ :text | text size ])
		equals: {
				(1 to: 5).
				(6 to: 9).
				(10 to: 14) }
]

{ #category : 'tests' }
UnicodeLineWrapperTest >> testLineEndStaysAfterATooWideGrapheme [

	self assert: (self wrap: 'a' , String lf , 'b' to: 0) equals: #( 'a' 'b' ).
	self assert: (self wrap: 'a  ' , String crlf , 'b' to: 0) equals: #( 'a' 'b' ).
	self assert: (self wrap: 'a' , String lf to: 0) equals: #( 'a' ).
	self assert: (self wrap: 'a' , String lf , String lf , 'b' to: 0) equals: #( 'a' '' 'b' )
]

{ #category : 'tests' }
UnicodeLineWrapperTest >> testLineEnds [

	self assert: (self wrap: 'one' , String crlf , String crlf , 'two three' to: 20) equals: #( 'one' '' 'two three' ).
	self assert: (self wrap: 'one' , String lf to: 20) equals: #( 'one' )
]

{ #category : 'tests' }
UnicodeLineWrapperTest >> testLongWordIsNotMeasuredAgainForEachLine [

	| measured lines |
	measured := 0.
	lines := (UnicodeLines on: (String new: 10000 withAll: $a) , ' bc de') wrapTo: 80 measuredBy: [ :text |
			         measured := measured + text size.
			         text size ].
	self assert: lines size equals: 126.
	self assert: lines last equals: 'bc de'.
	self assert: measured < 200000
]

{ #category : 'tests' }
UnicodeLineWrapperTest >> testNoBreakInsideOfAGrapheme [
	"UAX #14 allows a break between a space and a combining mark, but both are in one grapheme."

	| string |
	string := 'ab ' , (String with: 16r301 asCharacter) , 'cd'.
	self assert: (UnicodeLines on: string) allowedBreaks equals: #( 4 ).
	self assert: (self wrap: string to: 2) equals: {
			'ab'.
			(string copyFrom: 3 to: 5).
			'd' }
]

{ #category : 'tests' }
UnicodeLineWrapperTest >> testRestOfATooWideWordSharesItsLine [

	self assert: (self wrap: 'abcdefgh ij kl' to: 5) equals: #( 'abcde' 'fgh' 'ij kl' ).
	self assert: (self wrap: 'abcdefg ij kl' to: 5) equals: #( 'abcde' 'fg ij' 'kl' )
]

{ #category : 'tests' }
UnicodeLineWrapperTest >> testSpacesAtTheEndMayPassTheWidth [

	self assert: (self wrap: 'one     two' to: 3) equals: #( 'one' 'two' ).
	self assert: (self wrap: '     ' to: 3) equals: #( '' )
]

{ #category : 'tests' }
UnicodeLineWrapperTest >> testSpacesStayAfterATooWideGrapheme [

	| emoji |
	emoji := String with: 16r1F600 asCharacter.
	self assert: ((UnicodeLines on: emoji , ' ' , emoji) wrapIntervalsTo: 1 measuredBy: [ :text | text size * 2 ]) equals: {
			(1 to: 2).
			(3 to: 3) }.
	self
		assert: ((UnicodeLines on: 'W i W') wrapTo: 5 measuredBy: [ :text | text size * 3 + ((text occurrencesOf: $W) * 6) ])
		equals: #( 'W' 'i' 'W' ).
	self assert: (self wrap: 'ab   cd' to: 0) equals: #( 'a' 'b' 'c' 'd' ).
	self assert: (self wrap: 'a )' to: 0) equals: #( 'a' ')' )
]

{ #category : 'tests' }
UnicodeLineWrapperTest >> testTooWideWord [

	self assert: (self wrap: 'an incomprehensible word' to: 6) equals: #( 'an' 'incomp' 'rehens' 'ible' 'word' ).
	self assert: (self wrap: 'abc' to: 0) equals: #( 'a' 'b' 'c' )
]

{ #category : 'tests' }
UnicodeLineWrapperTest >> testTooWideWordIsCutBetweenGraphemes [
	"Each e has an accent of its own."

	| accented |
	accented := 'e' , (String with: 16r301 asCharacter).
	self assert: ((UnicodeLines on: accented , accented , accented) wrapTo: 3 measuredBy: [ :text | text size ]) equals: {
			accented.
			accented.
			accented }
]

{ #category : 'tests' }
UnicodeLineWrapperTest >> testWords [

	self assert: (self wrap: 'The quick brown fox' to: 10) equals: #( 'The quick' 'brown fox' ).
	self assert: (self wrap: 'The quick brown fox' to: 9) equals: #( 'The quick' 'brown fox' ).
	self assert: (self wrap: 'The quick brown fox' to: 8) equals: #( 'The' 'quick' 'brown' 'fox' ).
	self assert: (self wrap: 'The quick brown fox' to: 1000) equals: #( 'The quick brown fox' )
]

{ #category : 'running' }
UnicodeLineWrapperTest >> wrap: aString to: aNumber [
	"A width of one for each grapheme."

	^ (UnicodeLines on: aString) wrapTo: aNumber measuredBy: [ :text | (UnicodeGraphemes on: text) size ]
]
