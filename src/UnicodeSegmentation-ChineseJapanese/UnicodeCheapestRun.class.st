"
I cut a run of Chinese or Japanese text into the words whose costs have the lowest sum. I answer the cuts inside of the run, and never its two ends. I answer the same messages as `UnicodeDictionaryRun`.

```smalltalk
| run |
run := UnicodeCheapestRun on: '東京都に行く'.
run startAt: 1 with: UnicodeChineseJapaneseDictionary default.
run nextCut. ""3""
run nextCut. ""4""
```

I work as the engine `CjkBreakEngine` of ICU 79.1 does, and I find the same cuts:

1. I put the text in the normalization form NFKC. So a halfwidth or a circled Katakana, or a compatibility ideograph, is looked up as the usual character.
2. At each position I take the words of the dictionary that start there, each with its cost. When none has only one character, the character alone is a word with the highest cost, 255.
3. Where Katakana starts, all the Katakana up to the next other character is a word too, when it has fewer than 20 characters. Its cost depends on its size, and is the lowest for four characters. So a foreign name that no dictionary has stays in one piece, up to eight characters: a longer group costs more than its characters one by one.
4. For each position I keep the lowest cost up to there, and the start of the last word on this way.

A cut inside of what one character becomes is before this character. The indices that I answer are always those of the string.

ICU reads the whole run before it answers. I read only up to a node that every way passes: a place that no word goes over. The cuts before it do not depend on what follows. In most texts such a place comes after a few characters. A text can have none, such as the word つま written again and again. Then I read all of it, once.

My nodes are the places between two characters of the normalized text. The node n is before the character n:

- `codePoints` has the character after each node, and `places` its index in the string. `loaded` is the number of characters there;
- `costs` has the lowest cost up to each node, and `reached` is the last node that has one;
- `links` has the node before each node on the cheapest way, while I look for it. Then I turn these links round, from `node`, the one of the last cut, up to `certain`, the one that every way passes.

`last` is the last character of the string that I know to be of the run, and `isComplete` is true when the run ends there.

`isNormalized` tells whether the normalization changes nothing in the whole run. Only the reading marks of Vietnamese ideographs need it, and I must read the whole run to know it. So I keep the answer, and `checked` is the interval of the run that it is about. When I start again at another place of this run, I do not read it again.
"
Class {
	#name : 'UnicodeCheapestRun',
	#superclass : 'Object',
	#instVars : [
		'string',
		'dictionary',
		'characters',
		'words',
		'start',
		'last',
		'isComplete',
		'isNormalized',
		'codePoints',
		'places',
		'costs',
		'links',
		'loaded',
		'node',
		'certain',
		'reached',
		'isAfterKatakana',
		'lastCut',
		'checked'
	],
	#category : 'UnicodeSegmentation-ChineseJapanese',
	#package : 'UnicodeSegmentation-ChineseJapanese'
}

{ #category : 'testing' }
UnicodeCheapestRun class >> isKatakana: codePoint [
	"Tell whether the character can be in a group of Katakana. The middle dot at U+30FB cannot."

	codePoint < 16r30A1 ifTrue: [ ^ false ].
	codePoint <= 16r30FE ifTrue: [ ^ codePoint ~= 16r30FB ].
	^ codePoint between: 16rFF66 and: 16rFF9F
]

{ #category : 'instance creation' }
UnicodeCheapestRun class >> on: aString [

	^ self new setString: aString
]

{ #category : 'reading' }
UnicodeCheapestRun >> addCharacter: codePoint at: anIndex [

	loaded = codePoints size ifTrue: [ self grow ].
	loaded := loaded + 1.
	codePoints at: loaded put: codePoint.
	places at: loaded put: anIndex
]

{ #category : 'reading' }
UnicodeCheapestRun >> addCharactersFrom: first [
	"Add a character that changes, or one with marks. I look at the whole run only when nothing changes here."

	((self isNormalizedFrom: first to: last) and: [ self wasNormalized ])
		ifTrue: [ first to: last do: [ :index | self addCharacter: (string at: index) asInteger at: index ] ]
		ifFalse: [
				(UnicodeNormalizationForm nfkc normalize: (string copyFrom: first to: last)) do: [ :each |
					self addCharacter: each asInteger at: first ] ]
]

{ #category : 'reading' }
UnicodeCheapestRun >> forgetPassedNodes [
	"Move what I still need to the start of the arrays."

	| passed |
	passed := certain - 1.
	codePoints
		replaceFrom: 1
		to: loaded - passed
		with: codePoints
		startingAt: certain.
	places
		replaceFrom: 1
		to: loaded - passed
		with: places
		startingAt: certain.
	loaded := loaded - passed.
	certain := 1.
	node := 1
]

{ #category : 'reading' }
UnicodeCheapestRun >> grow [

	| size |
	size := codePoints size * 2.
	codePoints := codePoints grownBy: size - codePoints size.
	places := places grownBy: size - places size.
	costs := costs grownBy: size + 32 - costs size.
	links := links grownBy: size + 32 - links size
]

{ #category : 'reading' }
UnicodeCheapestRun >> holds: aNode [
	"Tell whether the run has a character after this node. Read what I need to know it."

	[ aNode <= loaded ] whileFalse: [
			isComplete ifTrue: [ ^ false ].
			self readCharacter ].
	^ true
]

{ #category : 'reading' }
UnicodeCheapestRun >> isNormalizedFrom: first to: end [
	"Tell whether the normalization changes none of these characters."

	first to: end do: [ :index | (characters hasMapping: (string at: index) asInteger) ifTrue: [ ^ false ] ].
	^ true
]

{ #category : 'cutting' }
UnicodeCheapestRun >> katakanaCostFor: aSize [
	"Answer the cost of a group of Katakana of this size, as ICU has it."

	^ #( 984 408 240 204 252 300 372 480 ) at: aSize ifAbsent: [ 8192 ]
]

{ #category : 'accessing' }
UnicodeCheapestRun >> last [
	"Answer the last index that I know to be in the run."

	^ last
]

{ #category : 'cutting' }
UnicodeCheapestRun >> leaveNode: aNode [
	"Take each word that starts at this node. The words of the dictionary cost less than 255, so the character alone counts only when it is no word."

	| cost entry next isKatakana |
	cost := costs at: aNode.
	entry := 0.
	next := aNode.
	[ (self holds: next) and: [ (entry := words entryFor: (codePoints at: next) after: entry) > 0 ] ] whileTrue: [
			| wordCost |
			wordCost := words costAt: entry.
			next := next + 1.
			wordCost > 0 ifTrue: [ self reach: next from: aNode cost: cost + wordCost ] ].
	self reach: aNode + 1 from: aNode cost: cost + 255.
	isKatakana := self class isKatakana: (codePoints at: aNode).
	(isKatakana and: [ isAfterKatakana not ]) ifTrue: [ self takeKatakanaFrom: aNode cost: cost ].
	isAfterKatakana := isKatakana
]

{ #category : 'cutting' }
UnicodeCheapestRun >> nextCut [
	"Answer the index of the next cut inside of the run, or nil when there is none. Two nodes can have the same place, when one character became several ones."

	[
		node = certain ifTrue: [
				(self holds: certain) ifFalse: [ ^ nil ].
				self passToCertainNode ].
		node := links at: node.
		(self holds: node) ifFalse: [ ^ nil ].
		(places at: node) > lastCut ] whileFalse.
	^ lastCut := places at: node
]

{ #category : 'cutting' }
UnicodeCheapestRun >> passToCertainNode [
	"Find the next node that every way passes, and turn round the links that lead to it."

	| current following |
	certain > 512 ifTrue: [ self forgetPassedNodes ].
	costs at: certain put: 0.
	reached := certain.
	current := certain.
	[
		self leaveNode: current.
		current := current + 1.
		current = reached ] whileFalse.
	certain := current.
	following := nil.
	[ current = node ] whileFalse: [
			| before |
			before := links at: current.
			links at: current put: following.
			following := current.
			current := before ].
	links at: node put: following
]

{ #category : 'cutting' }
UnicodeCheapestRun >> reach: aNode from: anotherNode cost: aCost [
	"A way that costs the same as one that I know does not replace it."

	[ reached < aNode ] whileTrue: [
			reached := reached + 1.
			costs at: reached put: SmallInteger maxVal ].
	aCost < (costs at: aNode) ifTrue: [
			costs at: aNode put: aCost.
			links at: aNode put: anotherNode ]
]

{ #category : 'reading' }
UnicodeCheapestRun >> readCharacter [
	"Read the next character of the string, with the marks that belong to it."

	| first codePoint |
	first := last + 1.
	codePoint := (string at: first) asInteger.
	last := first.
	[
		isComplete := (dictionary continuesRunAt: last + 1 in: string) not.
		isComplete not and: [ (characters kindOf: (string at: last + 1) asInteger) anyMask: 32 ] ] whileTrue: [ last := last + 1 ].
	(first = last and: [ (characters hasMapping: codePoint) not ])
		ifTrue: [ self addCharacter: codePoint at: first ]
		ifFalse: [ self addCharactersFrom: first ]
]

{ #category : 'initialization' }
UnicodeCheapestRun >> restartAt: anIndex [
	"There is a boundary of the rules here, so the run is over. I start another one when I am asked to."

	last := anIndex - 1.
	isComplete := true.
	loaded := 0.
	certain := 1.
	node := 1
]

{ #category : 'initialization' }
UnicodeCheapestRun >> setString: aString [

	string := aString.
	codePoints := Array new: 64.
	places := Array new: 64.
	costs := Array new: 96.
	links := Array new: 96
]

{ #category : 'accessing' }
UnicodeCheapestRun >> start [

	^ start
]

{ #category : 'initialization' }
UnicodeCheapestRun >> startAt: anIndex with: aDictionary [
	"Begin the run whose first character is at anIndex."

	dictionary := aDictionary.
	characters := aDictionary characters.
	words := aDictionary words.
	start := anIndex.
	last := anIndex - 1.
	lastCut := anIndex.
	isComplete := false.
	isAfterKatakana := false.
	loaded := 0.
	certain := 1.
	node := 1
]

{ #category : 'cutting' }
UnicodeCheapestRun >> takeKatakanaFrom: aNode cost: aCost [

	| end |
	end := aNode + 1.
	[ end - aNode < 20 and: [ (self holds: end) and: [ self class isKatakana: (codePoints at: end) ] ] ] whileTrue: [ end := end + 1 ].
	end - aNode < 20 ifTrue: [ self reach: end from: aNode cost: aCost + (self katakanaCostFor: end - aNode) ]
]

{ #category : 'reading' }
UnicodeCheapestRun >> wasNormalized [
	"ICU counts the marks one by one when nothing in the run changes, and else as a part of the character before them. I keep the answer when I start again, as I can start at many places of one long run."

	(checked isNotNil and: [ last between: checked first and: checked last ]) ifFalse: [
			checked := dictionary runAround: last in: string.
			isNormalized := self isNormalizedFrom: checked first to: checked last ].
	^ isNormalized
]
