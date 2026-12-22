"
I cut a string in lines that fit a width. `UnicodeLines` makes me, for `wrapTo:measuredBy:`.

`measure` is a block that takes a string and answers its width, in the unit of `width`. The block can ask a font, or count:

```smalltalk
(UnicodeLines on: 'The quick brown fox') wrapTo: 10 measuredBy: [ :text | text size ]. ""#('The quick' 'brown fox')""
```

I put as much on each line as I can. I measure a line as a whole, and without the spaces and the line end after it: they may go past the width. I do not measure every possible line. I suppose that a longer text is not narrower, and search by halves.

When a part that must stay on one line is too wide, I cut it between two graphemes. A line has at least one grapheme, even when that one is too wide. `cutEnd` is the end of the last part I had to cut. I keep it so that the lines after the first cut do not measure the rest of the part again.

UAX #14 allows a break between a space and a combining mark that follows it, which UAX #29 puts in one grapheme. I do not use such a break.
"
Class {
	#name : 'UnicodeLineWrapper',
	#superclass : 'Object',
	#instVars : [
		'string',
		'lines',
		'graphemes',
		'width',
		'measure',
		'cutEnd'
	],
	#category : 'UnicodeSegmentation-Segments',
	#package : 'UnicodeSegmentation',
	#tag : 'Segments'
}

{ #category : 'instance creation' }
UnicodeLineWrapper class >> on: someLines width: aNumber measuredBy: aBlock [
	"someLines is a UnicodeLines."

	^ self new setLines: someLines width: aNumber measure: aBlock
]

{ #category : 'private' }
UnicodeLineWrapper >> breakAfter: anIndex [
	"Answer the next break that is not inside a grapheme."

	| next |
	next := anIndex.
	[
		next := lines nextBoundaryAfter: next.
		graphemes isBoundary: next ] whileFalse.
	^ next
]

{ #category : 'private' }
UnicodeLineWrapper >> cutFrom: start [
	"Answer the last boundary between two graphemes, up to cutEnd, that fits. When none does, take one grapheme, with the spaces and the line end after it."

	^ (self lastFittingFrom: start next: [ :end | end < cutEnd ifTrue: [ graphemes nextBoundaryAfter: end ] ]) ifNil: [
		  self skipInvisibleFrom: (graphemes nextBoundaryAfter: start) ]
]

{ #category : 'private' }
UnicodeLineWrapper >> endOfLineFrom: start [
	"Answer the boundary after the line that begins at start."

	start < cutEnd ifTrue: [
			| end |
			end := self cutFrom: start.
			end < cutEnd ifTrue: [ ^ end ] ].
	(self
		 lastFittingFrom: start
		 next: [ :end | (end > start and: [ lines isMandatoryBreak: end ]) ifFalse: [ self breakAfter: end ] ]) ifNotNil: [ :end |
		^ end ].
	cutEnd := self breakAfter: start.
	^ self cutFrom: start
]

{ #category : 'private' }
UnicodeLineWrapper >> fitsFrom: start to: end [

	^ (measure value: (self visibleFrom: start to: end)) <= width
]

{ #category : 'accessing' }
UnicodeLineWrapper >> intervals [
	"Answer the interval of indices of each line. They hold every character of the string, the spaces and line ends included."

	| start |
	start := 1.
	^ Array streamContents: [ :stream |
			  [ start <= string size ] whileTrue: [
					  | next |
					  next := self endOfLineFrom: start.
					  stream nextPut: (start to: next - 1).
					  start := next ] ]
]

{ #category : 'private' }
UnicodeLineWrapper >> lastFittingFrom: start next: aBlock [
	"aBlock takes a possible end of the line and answers the one after it, or nil after the last. Answer the last end that fits, or nil when the first is too far. Try 1 end, then 2 more, then 4 more, until one is too far, and then search by halves."

	| ends fitting next |
	ends := OrderedCollection new.
	fitting := 0.
	next := aBlock value: start.
	[
		[ next isNil or: [ ends size > (fitting * 2) ] ] whileFalse: [
				ends addLast: next.
				next := aBlock value: next ].
		self fitsFrom: start to: ends last - 1 ] whileTrue: [
			next ifNil: [ ^ ends last ].
			fitting := ends size ].
	^ self lastOf: ends fittingFrom: start after: fitting
]

{ #category : 'private' }
UnicodeLineWrapper >> lastOf: ends fittingFrom: start after: aCount [
	"The first ends, aCount of them, are known to fit, and the last end not to. Answer the last that fits, or nil."

	| low high |
	low := aCount.
	high := ends size - 1.
	[ low < high ] whileTrue: [
			| middle |
			middle := low + high + 1 // 2.
			(self fitsFrom: start to: (ends at: middle) - 1)
				ifTrue: [ low := middle ]
				ifFalse: [ high := middle - 1 ] ].
	^ low > 0 ifTrue: [ ends at: low ]
]

{ #category : 'initialization' }
UnicodeLineWrapper >> setLines: someLines width: aNumber measure: aBlock [

	string := someLines string.
	lines := someLines.
	graphemes := UnicodeGraphemes on: string.
	width := aNumber.
	measure := aBlock.
	cutEnd := 0
]

{ #category : 'private' }
UnicodeLineWrapper >> skipInvisibleFrom: aBoundary [
	"Answer the boundary after the spaces and the line end that begin at aBoundary. I stop at cutEnd, which comes after a line end."

	| end |
	end := aBoundary.
	[ end < cutEnd ] whileTrue: [
			| next |
			next := graphemes nextBoundaryAfter: end.
			(lines lastVisibleFrom: next - 1 downTo: end) < end ifFalse: [ ^ end ].
			end := next ].
	^ end
]

{ #category : 'accessing' }
UnicodeLineWrapper >> strings [
	"Answer each line, without the spaces and the line end after it."

	^ self intervals collect: [ :each | self visibleFrom: each first to: each last ]
]

{ #category : 'private' }
UnicodeLineWrapper >> visibleFrom: start to: end [

	^ string copyFrom: start to: (lines lastVisibleFrom: end downTo: start)
]
