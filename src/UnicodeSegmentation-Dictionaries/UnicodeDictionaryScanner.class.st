"
I go forward through a string and find its boundaries: those of the Unicode rules, and those that a dictionary adds between them. I answer the same messages as `UnicodeBoundaryScanner`.

```smalltalk
| scanner |
scanner := UnicodeDictionaryScanner on: 'ภาษาไทย ok' automaton: UnicodeDictionaryWordContext automaton dictionaries: UnicodeDictionarySet loaded.
scanner nextBoundaryUpTo: 10. ""5""
scanner nextBoundaryUpTo: 10. ""8""
scanner nextBoundaryUpTo: 10. ""9""
scanner nextBoundaryUpTo: 10. ""nil""
```

`rules` is a `UnicodeBoundaryScanner`. It goes a little ahead of me, and `ruleBoundary` is the boundary that it found and that I have not answered yet. `run` cuts the run of dictionary characters that I am in, when `isInRun` is true, and `cut` is its next cut. `runs` has the object that cuts the runs of each dictionary, as I use it again for the next run. `searched` is the last index where I have looked for the start of a run.

A boundary of the rules inside of a run starts a new run there. This happens after marks that have no base.

`isInGap` is true after a character that needs a dictionary and has none, for as long as the characters after it are ones that ICU passes over too. No run starts there. Only the dictionary of Chinese and Japanese has a character that this changes: the sign that makes a vowel long.
"
Class {
	#name : 'UnicodeDictionaryScanner',
	#superclass : 'Object',
	#instVars : [
		'string',
		'rules',
		'dictionaries',
		'position',
		'ruleBoundary',
		'run',
		'isInRun',
		'cut',
		'searched',
		'runs',
		'isInGap'
	],
	#category : 'UnicodeSegmentation-Dictionaries-Boundaries',
	#package : 'UnicodeSegmentation-Dictionaries',
	#tag : 'Boundaries'
}

{ #category : 'instance creation' }
UnicodeDictionaryScanner class >> on: aString automaton: anAutomaton dictionaries: aDictionarySet [

	^ self new setString: aString automaton: anAutomaton dictionaries: aDictionarySet
]

{ #category : 'scanning' }
UnicodeDictionaryScanner >> boundariesUpTo: limit do: aBlock [
	"Evaluate aBlock with each boundary from here up to the character at limit."

	[ position < limit ] whileTrue: [ (self nextBoundaryUpTo: limit) ifNotNil: [ :boundary | aBlock value: boundary ] ]
]

{ #category : 'private' }
UnicodeDictionaryScanner >> findRunUpTo: limit [
	"Look for the start of the next run. Tell whether there is one up to limit. A boundary of the rules ends a gap."

	[ searched < limit ] whileTrue: [
			| codePoint |
			searched := searched + 1.
			codePoint := (string at: searched) asInteger.
			isInGap := isInGap and: [ searched ~= ruleBoundary and: [ dictionaries continuesGapAt: codePoint ] ].
			isInGap ifFalse: [
					(dictionaries dictionaryFor: codePoint) ifNotNil: [ :dictionary |
							self startRunAt: searched with: dictionary.
							^ true ].
					isInGap := dictionaries startsGapAt: codePoint ] ].
	^ false
]

{ #category : 'scanning' }
UnicodeDictionaryScanner >> nextBoundaryUpTo: limit [
	"Go on up to the character at limit, and stop at the first that has a boundary before it. Answer its index, or nil when there is none."

	[ position < limit ] whileTrue: [
			| horizon |
			horizon := self readRulesUpTo: limit.
			position := (self nextCutUpTo: horizon) ifNil: [ horizon ] ifNotNil: [ :index |
					            index = ruleBoundary ifFalse: [ ^ position := index ].
					            index ].
			position = ruleBoundary ifTrue: [
					self passRuleBoundary.
					^ position ] ].
	^ nil
]

{ #category : 'private' }
UnicodeDictionaryScanner >> nextCutUpTo: limit [
	"Answer the index of the next cut of a dictionary, and forget it, or nil when there is none up to limit."

	[ isInRun or: [ self findRunUpTo: limit ] ] whileTrue: [
			cut ifNil: [ cut := run nextCut ].
			cut ifNotNil: [ :index |
					index > limit ifTrue: [ ^ nil ].
					cut := nil.
					^ index ].
			run last >= limit ifTrue: [ ^ nil ].
			searched := run last.
			isInRun := false ].
	^ nil
]

{ #category : 'private' }
UnicodeDictionaryScanner >> passRuleBoundary [
	"A run that goes on after a boundary of the rules is another run for the dictionary."

	ruleBoundary := nil.
	(isInRun and: [ position > run start ]) ifFalse: [ ^ self ].
	run restartAt: position.
	cut := nil
]

{ #category : 'accessing' }
UnicodeDictionaryScanner >> position [

	^ position
]

{ #category : 'private' }
UnicodeDictionaryScanner >> readRulesUpTo: limit [
	"Answer an index up to which I know the boundaries of the rules. The only one after position is ruleBoundary, or none when it is nil. I read the string in small parts, so that who asks for the first words of a long text does not wait for the rest."

	| horizon |
	ruleBoundary ifNotNil: [ ^ ruleBoundary min: limit ].
	horizon := limit min: position + 64.
	rules position < horizon ifTrue: [ ruleBoundary := rules nextBoundaryUpTo: horizon ].
	^ ruleBoundary ifNil: [ horizon ]
]

{ #category : 'initialization' }
UnicodeDictionaryScanner >> setString: aString automaton: anAutomaton dictionaries: aDictionarySet [

	string := aString.
	rules := UnicodeBoundaryScanner on: aString automaton: anAutomaton.
	dictionaries := aDictionarySet.
	runs := SmallDictionary new.
	self startAfter: 0 context: 1
]

{ #category : 'initialization' }
UnicodeDictionaryScanner >> startAfter: anIndex context: aNumber [
	"Go on from anIndex, the index of the last character read. aNumber is the context of the rules after it. When it is a character of a dictionary, its run is over, or this dictionary has a cut after it for sure."

	rules startAfter: anIndex context: aNumber.
	position := anIndex.
	searched := anIndex.
	ruleBoundary := nil.
	cut := nil.
	isInRun := false.
	isInGap := false.
	anIndex > 0 ifTrue: [ self takeCertainCutAt: anIndex + 1 ]
]

{ #category : 'private' }
UnicodeDictionaryScanner >> startRunAt: anIndex with: aDictionary [

	run := runs at: aDictionary ifAbsentPut: [ aDictionary newRunOn: string ].
	run startAt: anIndex with: aDictionary.
	isInRun := true
]

{ #category : 'private' }
UnicodeDictionaryScanner >> takeCertainCutAt: anIndex [
	"When the run of the character before goes on here, cut it here and start again."

	(dictionaries dictionaryFor: (string at: anIndex - 1) asInteger) ifNotNil: [ :dictionary |
			(dictionary continuesRunAt: anIndex in: string) ifTrue: [
					self startRunAt: anIndex with: dictionary.
					searched := anIndex.
					cut := anIndex ] ]
]
