"
I cut a run into words with a `UnicodeDictionary`. A run is a part of a string where every character is of the dictionary. I answer the cuts inside of the run, and never its two ends: the Unicode rules decide there.

```smalltalk
| run |
run := UnicodeDictionaryRun on: 'ภาษาไทย'.
run startAt: 1 with: UnicodeThaiDictionary default.
run nextCut. ""5""
run nextCut. ""nil""
```

I work as the break engines of ICU 79.1 for Thai, Lao, Khmer and Burmese do, and I find the same cuts:

1. At each position I take the words of the dictionary that start there. When there are several, I prefer the longest one after which two more words follow, or one that ends the run. Without any, I take the shortest one after which one word follows, or else the longest.
2. After no word, or a word of one or two characters, I look at what follows. When it is not the start of a known word, I add characters up to the next place where a known word starts.
3. I never cut before a combining mark. Some signs, such as the Thai MAIYAMOK, stay with the word before them.

I read the string as far as I need to, and not up to the end of the run. `last` is the last character that I know to be of the run, and `isComplete` is true when the run ends there. `position` is the last cut.

Words that begin alike lead to the same positions again and again. So I keep the answers of the dictionary: `matches` has the sizes of the words that start at the index with the same place in `matchStarts`. The two arrays have more places than there are characters in three words, so no answer is asked for twice while I look for one cut.
"
Class {
	#name : 'UnicodeDictionaryRun',
	#superclass : 'Object',
	#instVars : [
		'string',
		'dictionary',
		'start',
		'position',
		'last',
		'isComplete',
		'matchStarts',
		'matches'
	],
	#category : 'UnicodeSegmentation-Dictionaries-Boundaries',
	#package : 'UnicodeSegmentation-Dictionaries',
	#tag : 'Boundaries'
}

{ #category : 'instance creation' }
UnicodeDictionaryRun class >> on: aString [

	^ self new setString: aString
]

{ #category : 'cutting' }
UnicodeDictionaryRun >> endOfKnownWordFrom: anIndex [
	"Answer the index after the best word of the dictionary at anIndex, or anIndex when there is none. The best word is the longest one that ends the run, or that a word follows which ends the run or has another word after it. Else it is the shortest one that a word follows, or else the longest one."

	| sizes best |
	sizes := self matchesAt: anIndex.
	sizes ifEmpty: [ ^ anIndex ].
	best := anIndex + sizes last.
	(sizes size = 1 or: [ (self holds: best) not ]) ifTrue: [ ^ best ].
	sizes reverseDo: [ :size |
			| next following |
			next := anIndex + size.
			following := self matchesAt: next.
			following ifNotEmpty: [
					best := next.
					(self holds: next + following last) ifFalse: [ ^ best ].
					(following anySatisfy: [ :each | (self matchesAt: next + each) isNotEmpty ]) ifTrue: [ ^ best ] ] ].
	^ best
]

{ #category : 'cutting' }
UnicodeDictionaryRun >> endOfUnknownFrom: anIndex [
	"Answer the next index where a word of the dictionary starts and where a word can end just before, or the index after the run."

	| index |
	index := anIndex + 1.
	[ (self holds: index) and: [ (self isStartOfKnownWord: index) not ] ] whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : 'cutting' }
UnicodeDictionaryRun >> endOfWordFrom: anIndex [
	"Answer the index after the word that starts at anIndex."

	| end |
	end := self endOfKnownWordFrom: anIndex.
	(end - anIndex < 3 and: [ (self holds: end) and: [ self isUnknownAt: end afterWord: end > anIndex ] ]) ifTrue: [
		end := self endOfUnknownFrom: end ].
	[ (self holds: end) and: [ dictionary isMark: (string at: end) asInteger ] ] whileTrue: [ end := end + 1 ].
	^ ((self holds: end) and: [ (self matchesAt: end) isEmpty ])
		  ifTrue: [ end + (dictionary suffixSizeIn: string at: end) ]
		  ifFalse: [ end ]
]

{ #category : 'private' }
UnicodeDictionaryRun >> holds: anIndex [
	"Tell whether the character at anIndex is in the run. Read what I need to know it."

	^ anIndex <= last or: [ (self reach: anIndex) >= anIndex ]
]

{ #category : 'private' }
UnicodeDictionaryRun >> isStartOfKnownWord: anIndex [

	^ (dictionary canEndWord: (string at: anIndex - 1) asInteger) and: [
		  (dictionary canStartWord: (string at: anIndex) asInteger) and: [ (self matchesAt: anIndex) isNotEmpty ] ]
]

{ #category : 'cutting' }
UnicodeDictionaryRun >> isUnknownAt: anIndex afterWord: aBoolean [
	"Tell whether what follows is to be added to the word before it. After a short word, two characters that begin a word are enough to leave it alone, when a third one follows."

	(self matchesAt: anIndex) ifNotEmpty: [ ^ false ].
	^ aBoolean not or: [
		  ((self holds: anIndex + 2) and: [ dictionary words isStartOfWordIn: string from: anIndex to: anIndex + 1 ]) not ]
]

{ #category : 'accessing' }
UnicodeDictionaryRun >> last [
	"Answer the last index that I know to be in the run."

	^ last
]

{ #category : 'private' }
UnicodeDictionaryRun >> matchesAt: anIndex [
	"Answer the sizes of the words of the dictionary that start at anIndex and end in the run, in ascending order."

	| slot |
	slot := anIndex \\ matchStarts size + 1.
	(matchStarts at: slot) = anIndex ifFalse: [
			matchStarts at: slot put: anIndex.
			matches at: slot put: (dictionary words sizesIn: string from: anIndex to: (self reach: anIndex + dictionary words longest - 1)) ].
	^ matches at: slot
]

{ #category : 'cutting' }
UnicodeDictionaryRun >> nextCut [
	"Answer the index of the next cut inside of the run, or nil when there is none."

	(self holds: position) ifFalse: [ ^ nil ].
	position := self endOfWordFrom: position.
	^ (self holds: position) ifTrue: [ position ]
]

{ #category : 'private' }
UnicodeDictionaryRun >> reach: anIndex [
	"Read up to anIndex, or to the end of the run when it comes before. Answer where I am."

	[ isComplete or: [ last >= anIndex ] ] whileFalse: [
			(last < string size and: [ dictionary includes: (string at: last + 1) asInteger ])
				ifTrue: [ last := last + 1 ]
				ifFalse: [ isComplete := true ] ].
	^ last min: anIndex
]

{ #category : 'initialization' }
UnicodeDictionaryRun >> restartAt: anIndex [
	"Go on in the same run as if it began at anIndex. A run that is too short has no cut."

	start := anIndex.
	position := anIndex.
	(self holds: anIndex + dictionary minimumRunSize - 1) ifFalse: [ position := last + 1 ]
]

{ #category : 'initialization' }
UnicodeDictionaryRun >> setString: aString [

	string := aString.
	matchStarts := Array new: 128.
	matches := Array new: matchStarts size
]

{ #category : 'accessing' }
UnicodeDictionaryRun >> start [

	^ start
]

{ #category : 'initialization' }
UnicodeDictionaryRun >> startAt: anIndex with: aDictionary [
	"Begin the run whose first character is at anIndex."

	dictionary := aDictionary.
	last := anIndex.
	isComplete := false.
	self restartAt: anIndex
]
