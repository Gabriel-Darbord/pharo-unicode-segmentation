"
I check that all ways to find a boundary agree when a dictionary cuts the text: forward, backward, and a question about one index, in any order. I also count how many characters are read, as `UnicodeReadingTest` does, when a text grows to more than 100,000 characters.
"
Class {
	#name : 'UnicodeDictionaryNavigationTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-DictionaryTests-Tests',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeDictionaryNavigationTest >> assertReadsGrowWithTheSize: aBlock [
	"When the size doubles, so does the number of characters read. No text has more than some reads for each character. In Chinese and Japanese, a place where the text can be cut is found by trying the words around it, and that takes some more. So does a reading mark, as its run is read once to know what to do with it."

	| others |
	others := self hardTextsOfChineseAndJapanese.
	self hardTexts do: [ :text |
			self kinds do: [ :kind |
					| rates |
					rates := #( 32000 64000 128000 ) collect: [ :size | self readsOf: (self repeat: text to: size) with: kind by: aBlock ].
					self assert: rates max < ((others includes: text)
							 ifTrue: [ 18 ]
							 ifFalse: [ 10 ]).
					self assert: rates last <= (rates first * 1.01) ] ]
]

{ #category : 'running' }
UnicodeDictionaryNavigationTest >> defaultTimeLimit [
	"Some texts are long, and a machine that runs the tests can be slow."

	^ 2 minutes
]

{ #category : 'running' }
UnicodeDictionaryNavigationTest >> forEachParagraph: count do: aBlock [
	"Evaluate aBlock with as many paragraphs of each language, and each kind of segmentation."

	self samples do: [ :samples |
			count timesRepeat: [
					| paragraph |
					paragraph := samples nextParagraph.
					self kinds do: [ :kind | aBlock value: paragraph value: kind ] ] ]
]

{ #category : 'running' }
UnicodeDictionaryNavigationTest >> hardTexts [
	"Answer texts that are one run each: words that begin alike and can be combined in many ways, characters that begin no word, and marks."

	^ {
		  'ตากลม'.
		  'มากกว่า'.
		  'การ'.
		  'ฟฟฝฝ'.
		  'ฃ'.
		  (String with: 16rE31 asCharacter).
		  'ພາສາ'.
		  (String with: 16rEAF asCharacter).
		  'ខ្មែរ'.
		  'កខគឃង'.
		  (String with: 16r17D2 asCharacter).
		  'မြန်မာစာ'.
		  'ၐၑ'.
		  (String with: 16r1039 asCharacter) } , self hardTextsOfChineseAndJapanese
]

{ #category : 'running' }
UnicodeDictionaryNavigationTest >> hardTextsOfChineseAndJapanese [
	"Words that go over each other everywhere, so that no cut is certain before the end, usual words, ideographs that no word has, Katakana, halfwidth Katakana with sound marks, a character that becomes several ones, and reading marks, whose cuts depend on the whole run."

	^ {
		  'つま'.
		  '東京都に行く'.
		  '中华人民共和国'.
		  (String with: 16r3400 asCharacter with: 16r20001 asCharacter).
		  'ア'.
		  'ヷ'.
		  'ｶﾞ'.
		  (String with: 16rFF9E asCharacter).
		  '㌀'.
		  self sentencesWithReadingMark.
		  ('つま' copyWith: 16r16FF1 asCharacter).
		  (String with: 16r16FF0 asCharacter).
		  (self sentencesWithReadingMark , '㌀') }
]

{ #category : 'running' }
UnicodeDictionaryNavigationTest >> indicesOf: aString shuffledWith: samples [

	| indices |
	indices := (1 to: aString size) asArray.
	indices size to: 2 by: -1 do: [ :index | indices swap: index with: (samples nextInteger: index) ].
	^ indices
]

{ #category : 'running' }
UnicodeDictionaryNavigationTest >> intervalAt: anIndex in: boundaries [

	^ (boundaries reverse detect: [ :each | each <= anIndex ]) to: (boundaries detect: [ :each | each > anIndex ]) - 1
]

{ #category : 'running' }
UnicodeDictionaryNavigationTest >> kinds [

	^ {
		  UnicodeDictionaryWords.
		  UnicodeDictionaryLines }
]

{ #category : 'running' }
UnicodeDictionaryNavigationTest >> readsOf: aString with: aSegmentationClass by: aBlock [
	"Answer how many characters are read for each character of the string."

	| counter |
	counter := UnicodeReadCounter on: aString.
	aBlock value: (aSegmentationClass on: counter) value: aString size.
	^ counter reads / aString size
]

{ #category : 'running' }
UnicodeDictionaryNavigationTest >> repeat: aString to: size [

	^ String new: size streamContents: [ :stream | size // aString size timesRepeat: [ stream nextPutAll: aString ] ]
]

{ #category : 'running' }
UnicodeDictionaryNavigationTest >> samples [
	"Answer the random paragraphs of each language, always the same ones."

	| samples |
	samples := ({
		            UnicodeThaiDictionary.
		            UnicodeLaoDictionary.
		            UnicodeKhmerDictionary.
		            UnicodeBurmeseDictionary } collect: [ :each | UnicodeDictionarySamples for: each default ]) , {
		           UnicodeChineseJapaneseSamples chinese.
		           UnicodeChineseJapaneseSamples japanese }.
	samples do: [ :each | each seed: 7 ].
	^ samples
]

{ #category : 'running' }
UnicodeDictionaryNavigationTest >> sentencesWithReadingMark [
	"A window starts again at each of these sentences, and the mark needs to know the whole run."

	^ (self repeat: '京都に行く' to: 50) copyWith: 16r16FF0 asCharacter
]

{ #category : 'tests' }
UnicodeDictionaryNavigationTest >> testEachIndexInAnyOrder [
	"The same object answers all the questions, so it keeps what it learned from the ones before."

	self samples do: [ :samples |
			30 timesRepeat: [
					| text |
					text := samples nextParagraph , samples nextParagraph , samples nextParagraph.
					self kinds do: [ :kind |
							| boundaries segments |
							boundaries := (kind on: text) boundaries.
							segments := kind on: text.
							(self indicesOf: text shuffledWith: samples) do: [ :index |
								self
									assert: text -> index -> (segments intervalAt: index)
									equals: text -> index -> (self intervalAt: index in: boundaries) ] ] ] ]
]

{ #category : 'tests' }
UnicodeDictionaryNavigationTest >> testEachIndexOfALongRun [
	"The run is longer than what a window keeps at once."

	self hardTexts do: [ :each |
			self kinds do: [ :kind |
					| text boundaries marks segments |
					text := self repeat: each to: 3000.
					boundaries := (kind on: text) boundaries.
					marks := Array new: text size + 1 withAll: false.
					boundaries do: [ :index | marks at: index put: true ].
					segments := kind on: text.
					(self indicesOf: text shuffledWith: self samples first) do: [ :index |
						self assert: each -> index -> (segments isBoundary: index) equals: each -> index -> (marks at: index) ] ] ]
]

{ #category : 'tests' }
UnicodeDictionaryNavigationTest >> testEachIndexWithANewObject [

	self forEachParagraph: 60 do: [ :text :kind |
			| boundaries |
			boundaries := (kind on: text) boundaries.
			1 to: text size + 1 do: [ :index |
				self assert: text -> index -> ((kind on: text) isBoundary: index) equals: text -> index -> (boundaries includes: index) ].
			1 to: text size do: [ :index |
					self
						assert: text -> index -> ((kind on: text) nextBoundaryAfter: index)
						equals: text -> index -> (boundaries detect: [ :each | each > index ]).
					self
						assert: text -> index -> ((kind on: text) previousBoundaryBefore: index + 1)
						equals: text -> index -> (boundaries reverse detect: [ :each | each <= index ]) ] ]
]

{ #category : 'tests' }
UnicodeDictionaryNavigationTest >> testFirstWordsOfALongText [
	"Who asks for the first word does not wait for the rest. A run without any known word is one word, so it is not here."

	{
		('ตากลม' -> 6).
		('มากกว่า' -> 8).
		('ພາສາ' -> 5).
		('ខ្មែរ' -> 6).
		('京都に行く' -> 3).
		('中华人民共和国' -> 3) } do: [ :each |
			| counter |
			counter := UnicodeReadCounter on: (self repeat: each key to: 100000).
			self assert: ((UnicodeDictionaryWords on: counter) nextBoundaryAfter: 1) equals: each value.
			self assert: counter reads < 200.
			counter := UnicodeReadCounter on: (self repeat: each key to: 100000).
			self assert: ((UnicodeDictionaryLines on: counter) nextBoundaryAfter: 1) <= each value.
			self assert: counter reads < 200 ]
]

{ #category : 'tests' }
UnicodeDictionaryNavigationTest >> testForwardAndBackwardCoverTheTextOnce [

	self forEachParagraph: 500 do: [ :text :kind |
			| segments forward backward next |
			segments := kind on: text.
			self assert: (String streamContents: [ :stream | segments do: [ :each | stream nextPutAll: each ] ]) equals: text.
			forward := OrderedCollection new.
			next := 1.
			segments startsAndEndsDo: [ :start :end |
					self assert: text -> start equals: text -> next.
					self assert: end >= start.
					next := end + 1.
					forward add: (start to: end) ].
			self assert: next equals: text size + 1.
			backward := OrderedCollection new.
			(kind on: text) reverseStartsAndEndsDo: [ :start :end | backward addFirst: (start to: end) ].
			self assert: text -> backward equals: text -> forward ]
]

{ #category : 'tests' }
UnicodeDictionaryNavigationTest >> testOnePlaceOfALongText [
	"In usual text a place where no word goes over is near, so a question about the middle does not read the whole run."

	#( '京都に行く' '中华人民共和国' '我喜欢学习中文' ) do: [ :each |
			| counter |
			counter := UnicodeReadCounter on: (self repeat: each to: 100000).
			(UnicodeDictionaryWords on: counter) intervalAt: 50000.
			self assert: counter reads < 1000 ]
]

{ #category : 'tests' }
UnicodeDictionaryNavigationTest >> testPlacesOfALongRunWithReadingMarks [
	"The cut before a reading mark depends on the whole run. So the first question reads the run, and the ones after it do not read it each time. A window has two scanners, and each of them can read the run once."

	{
		self sentencesWithReadingMark.
		(self sentencesWithReadingMark , '㌀') } do: [ :each |
			| text counter segments |
			text := self repeat: each to: 50000.
			counter := UnicodeReadCounter on: text.
			segments := UnicodeDictionaryWords on: counter.
			segments intervalAt: 25000.
			self assert: counter reads < (4 * text size).
			1 to: 100 do: [ :index |
					segments nextBoundaryAfter: index * 7919 \\ text size + 1.
					segments previousBoundaryBefore: index * 6101 \\ text size + 2 ].
			self assert: counter reads < (10 * text size) ]
]

{ #category : 'tests' }
UnicodeDictionaryNavigationTest >> testReadingMarksWhenTheRunChangesFarAway [
	"A reading mark is alone when a normalization changes nothing in its run. One other character that changes, at any end of the run, puts all the marks with the character before them. The last text has such a character before the run, in a gap."

	| marked changed |
	marked := self repeat: self sentencesWithReadingMark to: 2000.
	changed := '㌀'.
	{
		(marked -> true).
		(changed , marked -> false).
		(marked , changed -> false).
		(marked , ' ' , changed -> true).
		('ｶﾞカ' , marked -> false).
		('〱ｰ' , marked -> true) } do: [ :each |
			self kinds do: [ :kind |
					| text boundaries segments backward |
					text := each key.
					boundaries := (kind on: text) boundaries asSet.
					kind = UnicodeDictionaryWords ifTrue: [
							text withIndexDo: [ :character :index |
								character asInteger = 16r16FF0 ifTrue: [ self assert: (boundaries includes: index) equals: each value ] ] ].
					backward := Set new.
					(kind on: text) reverseStartsAndEndsDo: [ :start :end |
							backward
								add: start;
								add: end + 1 ].
					self assert: backward equals: boundaries.
					segments := kind on: text.
					(self indicesOf: text shuffledWith: self samples first) do: [ :index |
						self assert: index -> (segments isBoundary: index) equals: index -> (boundaries includes: index) ] ] ]
]

{ #category : 'tests' }
UnicodeDictionaryNavigationTest >> testReadsOfEachIndex [

	self assertReadsGrowWithTheSize: [ :segments :size | 1 to: size do: [ :index | segments nextBoundaryAfter: index ] ].
	self assertReadsGrowWithTheSize: [ :segments :size | size to: 2 by: -1 do: [ :index | segments previousBoundaryBefore: index ] ]
]

{ #category : 'tests' }
UnicodeDictionaryNavigationTest >> testReadsOfTraversal [

	self assertReadsGrowWithTheSize: [ :segments :size | segments do: [ :each |  ] ].
	self assertReadsGrowWithTheSize: [ :segments :size | segments reverseDo: [ :each |  ] ]
]
