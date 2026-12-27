Class {
	#name : 'UnicodeLineWrapperTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeLineWrapperTest >> defaultTimeLimit [
	"Some texts are long, and a machine that runs the tests can be slow."

	^ 2 minutes
]

{ #category : 'running' }
UnicodeLineWrapperTest >> longRuns [
	"Answer what to repeat: ordinary text, a unit without any break, a break at each character, and texts where a rule looks far."

	^ #( 'やっぱり、コーヒー。' 'a' '…' '（' ' ' '( ' 'ab cd ' ) , {
		  (String with: 16r1F600 asCharacter).
		  (String with: 16r1F468 asCharacter with: 16r200D asCharacter).
		  (String with: 16r1F1EF asCharacter with: 16r1F1F5 asCharacter).
		  (String with: 16r1F1EF asCharacter with: 16r2060 asCharacter).
		  (String with: 16r301 asCharacter).
		  String lf }
]

{ #category : 'tests' }
UnicodeLineWrapperTest >> testEmergencySplit [
	"The style strict has no break in this text, so it is cut between graphemes when it is too wide. The style loose does the same with its breaks."

	| lines |
	self assert: (self wrap: '…………。' to: 4 style: #strict) equals: #( '……' '……' '。' ).
	self assert: (self wrap: '…………。' to: 4 style: #loose) equals: #( '……' '…' '…。' ).
	lines := UnicodeLines on: '…………。' locale: 'ja' style: #strict.
	self assertEmpty: lines allowedBreaks
]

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
UnicodeLineWrapperTest >> testOneParagraphAtSeveralWidths [

	| text |
	text := 'やっぱり……100％だ！'.
	self assert: (self wrap: text to: 100 style: #strict) equals: { text }.
	self assert: (self wrap: text to: 10 style: #strict) equals: #( 'やっぱ' 'り……' '100％だ！' ).
	self assert: (self wrap: text to: 10 style: #normal) equals: #( 'やっぱ' 'り……' '100％だ！' ).
	self assert: (self wrap: text to: 10 style: #loose) equals: #( 'やっぱり…' '…100％だ' '！' ).
	self assert: (self wrap: text to: 2 style: #loose) equals: #( 'や' 'っ' 'ぱ' 'り' '…' '…' '10' '0' '％' 'だ' '！' )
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

{ #category : 'tests' }
UnicodeLineWrapperTest >> testWorkGrowsWithTheLength [
	"When the text doubles, up to 100,000 characters, the work for each character stays the same, for a line without a width, a short one and one that has all."

	| benchmark |
	benchmark := UnicodeSegmentationBenchmark new.
	self longRuns do: [ :run |
			#( 0 40 1000000 ) do: [ :width |
					| before |
					before := nil.
					#( 12500 25000 50000 100000 ) do: [ :size |
							| now |
							now := benchmark workToWrap: run size: size width: width.
							self assert: now first <= (7 * size).
							self assert: now second <= (10 * size).
							before ifNotNil: [ now with: before do: [ :more :less | self assert: more <= (less * 21 / 10 + 1000) ] ].
							before := now ] ] ]
]

{ #category : 'tests' }
UnicodeLineWrapperTest >> testZeroWidthAndLineEndsAndEmoji [
	"One grapheme for each line. A family of emoji is one, and so is a Kana with a mark."

	| family voiced |
	family := String with: 16r1F468 asCharacter with: 16r200D asCharacter with: 16r1F467 asCharacter.
	voiced := 'か' , (String with: 16r3099 asCharacter).
	#( strict normal loose ) do: [ :style |
			self assert: (self wrap: family , voiced , 'っ' , String crlf , String lf , 'あ' to: 0 style: style) equals: {
					family.
					voiced.
					'っ'.
					''.
					'あ' } ]
]

{ #category : 'running' }
UnicodeLineWrapperTest >> wrap: aString to: aNumber [
	"A width of one for each grapheme."

	^ (UnicodeLines on: aString) wrapTo: aNumber measuredBy: [ :text | (UnicodeGraphemes on: text) size ]
]

{ #category : 'running' }
UnicodeLineWrapperTest >> wrap: aString to: aNumber style: aSymbol [
	"A wide character is as wide as two others."

	| comparison |
	comparison := UnicodeLineWrapComparison new.
	^ (UnicodeLines on: aString locale: 'ja' style: aSymbol) wrapTo: aNumber measuredBy: [ :part | comparison widthOf: part ]
]
