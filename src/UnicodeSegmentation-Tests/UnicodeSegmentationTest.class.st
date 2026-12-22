Class {
	#name : 'UnicodeSegmentationTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeSegmentationTest >> allKinds [

	^ UnicodeSegmentation subclasses
]

{ #category : 'tests' }
UnicodeSegmentationTest >> testBoundariesFromAnyIndex [

	| words |
	words := UnicodeWords on: 'one two'.
	self assert: words boundaries equals: #( 1 4 5 8 ).
	self assert: ((1 to: 7) collect: [ :index | words nextBoundaryAfter: index ]) equals: #( 4 4 4 5 8 8 8 ).
	self assert: ((2 to: 8) collect: [ :index | words previousBoundaryBefore: index ]) equals: #( 1 1 1 4 5 5 5 ).
	self assert: ((1 to: 8) select: [ :index | words isBoundary: index ]) equals: #( 1 4 5 8 )
]

{ #category : 'tests' }
UnicodeSegmentationTest >> testCharactersAboveUnicode [
	"Pharo has characters above U+10FFFF. They are like U+10FFFF, which is never assigned."

	{
		16r110000.
		16r3FFFFF.
		Character maxVal } do: [ :codePoint |
			| string last |
			string := 'a. b' , (String with: codePoint asCharacter) , '. ' , (String with: codePoint asCharacter with: 16r301 asCharacter)
			          , 'c'.
			last := string copyReplaceAll: (String with: codePoint asCharacter) with: (String with: 16r10FFFF asCharacter).
			self allKinds do: [ :kind |
					| segments |
					segments := kind on: string.
					self assert: segments boundaries equals: (kind on: last) boundaries.
					self assert: ('' join: segments) equals: string.
					self
						assert: ((1 to: string size) collect: [ :index | (kind on: string) intervalAt: index ])
						equals: ((1 to: string size) collect: [ :index | (kind on: last) intervalAt: index ]) ].
			self assert: (UnicodeWords on: string) words equals: #( 'a' 'b' 'c' ).
			self assert: ((UnicodeLines on: string) wrapTo: 4 measuredBy: [ :text | text size ]) size equals: 3 ]
]

{ #category : 'tests' }
UnicodeSegmentationTest >> testCollection [

	| words |
	words := UnicodeWords on: 'one two'.
	self assert: words size equals: 3.
	self assert: words string equals: 'one two'.
	self assert: words first equals: 'one'.
	self assert: words last equals: 'two'.
	self assert: (words collect: [ :each | each size ]) asArray equals: #( 3 1 3 ).
	self assert: (words select: [ :each | each size = 3 ]) asArray equals: #( 'one' 'two' ).
	self assert: (words includes: 'two').
	self should: [ words add: 'three' ] raise: ShouldNotImplement.
	self should: [ words remove: 'one' ] raise: ShouldNotImplement
]

{ #category : 'tests' }
UnicodeSegmentationTest >> testEmptyString [

	self allKinds do: [ :kind |
			| segments |
			segments := kind on: ''.
			self assertEmpty: segments.
			self assert: segments size equals: 0.
			self assertEmpty: segments boundaries.
			self assertEmpty: segments asArray.
			self assertEmpty: (segments first: 3).
			self deny: (segments isBoundary: 1).
			self assert: (segments nextBoundaryAfter: 0) isNil.
			self assert: (segments previousBoundaryBefore: 1) isNil.
			self should: [ segments first ] raise: CollectionIsEmpty.
			self should: [ segments last ] raise: CollectionIsEmpty.
			self should: [ segments segmentAt: 1 ] raise: SubscriptOutOfBounds ]
]

{ #category : 'tests' }
UnicodeSegmentationTest >> testExtensions [

	self assert: 'one two' unicodeWords words equals: #( 'one' 'two' ).
	self assert: 'ab' unicodeGraphemes size equals: 2.
	self assert: 'One. Two.' unicodeSentences asArray equals: #( 'One. ' 'Two.' ).
	self assert: 'one two' unicodeLines asArray equals: #( 'one ' 'two' ).
	self assert: #symbol unicodeGraphemes size equals: 6
]

{ #category : 'tests' }
UnicodeSegmentationTest >> testFirstSegments [

	| words |
	words := UnicodeWords on: 'one two'.
	self assertEmpty: (words first: 0).
	self assert: (words first: 2) equals: #( 'one' ' ' ).
	self assert: (words first: 10) equals: #( 'one' ' ' 'two' )
]

{ #category : 'tests' }
UnicodeSegmentationTest >> testIndicesOutsideOfTheString [

	| words |
	words := UnicodeWords on: 'one two'.
	self assert: (words nextBoundaryAfter: -5) equals: 1.
	self assert: (words nextBoundaryAfter: 0) equals: 1.
	self assert: (words nextBoundaryAfter: 7) equals: 8.
	self assert: (words nextBoundaryAfter: 8) isNil.
	self assert: (words nextBoundaryAfter: 100) isNil.
	self assert: (words previousBoundaryBefore: 100) equals: 8.
	self assert: (words previousBoundaryBefore: 9) equals: 8.
	self assert: (words previousBoundaryBefore: 8) equals: 5.
	self assert: (words previousBoundaryBefore: 1) isNil.
	self assert: (words previousBoundaryBefore: -5) isNil.
	#( -1 0 9 100 ) do: [ :index | self deny: (words isBoundary: index) ]
]

{ #category : 'tests' }
UnicodeSegmentationTest >> testKindsOfStrings [
	"A ByteString, a WideString and a Symbol with the same characters have the same segments."

	| byte wide symbol |
	byte := 'Café au lait. Yes!'.
	wide := byte asWideString.
	symbol := byte asSymbol.
	self deny: byte isWideString.
	self assert: wide isWideString.
	self allKinds do: [ :kind |
			self assert: (kind on: wide) boundaries equals: (kind on: byte) boundaries.
			self assert: (kind on: symbol) boundaries equals: (kind on: byte) boundaries.
			self assert: ('' join: (kind on: symbol)) equals: byte ].
	self assert: (UnicodeWords on: #one) first equals: 'one'
]

{ #category : 'tests' }
UnicodeSegmentationTest >> testOneCharacter [

	self allKinds do: [ :kind |
			#( 16r61 16r20 16r0A 16r301 16r200D 16r1F600 16r1F1EB 16r10FFFF 0 ) do: [ :codePoint |
					| string segments |
					string := String with: codePoint asCharacter.
					segments := kind on: string.
					self assert: segments asArray equals: { string }.
					self assert: segments boundaries equals: #( 1 2 ).
					self assert: segments last equals: string.
					self assert: (segments previousBoundaryBefore: 2) equals: 1.
					self assert: (segments nextBoundaryAfter: 1) equals: 2 ] ]
]

{ #category : 'tests' }
UnicodeSegmentationTest >> testReverse [

	| segments intervals |
	segments := OrderedCollection new.
	(UnicodeWords on: 'one two') reverseDo: [ :each | segments add: each ].
	self assert: segments asArray equals: #( 'two' ' ' 'one' ).
	intervals := OrderedCollection new.
	(UnicodeWords on: 'one two') reverseStartsAndEndsDo: [ :start :end | intervals add: (start to: end) ].
	self assert: intervals asArray equals: {
			(5 to: 7).
			(4 to: 4).
			(1 to: 3) }
]

{ #category : 'tests' }
UnicodeSegmentationTest >> testSegmentAt [

	| words |
	words := UnicodeWords on: 'one two'.
	self assert: ((1 to: 7) collect: [ :index | words segmentAt: index ]) equals: #( 'one' 'one' 'one' ' ' 'two' 'two' 'two' ).
	self assert: (words intervalAt: 6) equals: (5 to: 7).
	self should: [ words intervalAt: 0 ] raise: SubscriptOutOfBounds.
	self should: [ words intervalAt: 8 ] raise: SubscriptOutOfBounds
]

{ #category : 'tests' }
UnicodeSegmentationTest >> testTextWithoutAnyResetForLong [
	"Nothing tells the parity of a regional indicator but the start of their row."

	| flags |
	flags := UnicodeGraphemes on: 'a' , (String new: 1001 withAll: 16r1F1EB asCharacter).
	self deny: (flags isBoundary: 1001).
	self assert: (flags isBoundary: 1002).
	self assert: (flags isBoundary: 500).
	self assert: (flags previousBoundaryBefore: 1003) equals: 1002.
	self assert: flags size equals: 502
]
