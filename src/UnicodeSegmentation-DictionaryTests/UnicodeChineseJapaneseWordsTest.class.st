"
I check the words of Chinese and Japanese text, one rule at a time, with all the dictionaries loaded. A test gives the parts that a text must have, and ICU4J 79.1 answers the same parts.
"
Class {
	#name : 'UnicodeChineseJapaneseWordsTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-DictionaryTests-Tests',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeChineseJapaneseWordsTest >> assertParts: strings [
	"The strings, joined together, must be cut into the same strings."

	self assert: (UnicodeDictionaryWords on: (strings inject: '' into: [ :text :each | text , each ])) asArray equals: strings
]

{ #category : 'running' }
UnicodeChineseJapaneseWordsTest >> string: codePoints [

	^ codePoints collect: [ :each | each asCharacter ] as: String
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testAutomatonNamesTheScripts [

	| automaton |
	automaton := UnicodeChineseJapaneseWordContext automaton.
	#( 16r4EAC 16r3042 16r20BB7 16r3007 ) do: [ :each | self assert: ((automaton classAt: each) is: #Ideographic) ].
	#( 16rAC00 16rD7A3 ) do: [ :each | self assert: ((automaton classAt: each) is: #Hangul) ].
	self assert: ((automaton classAt: 16r30AB) is: #Katakana).
	#( 16r41 16r1100 16rE01 16r1000 ) do: [ :each |
		self assert: (automaton classAt: each) equals: (UnicodeDictionaryWordContext automaton classAt: each) ]
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testCompatibilityCharacters [
	"A character in brackets or a square word becomes several characters, and no cut is inside of it."

	self
		assertParts: #( '㈱' '京都' '㍿' );
		assertParts: { '㌀'. 'に' };
		assertParts: { (self string: #( 16rF909 16r7D04 )) }
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testDefaultWordsAreUnchanged [
	"The default rules put a boundary on each side of an ideograph and of a Hiragana, and none in Katakana or between a syllable of Korean and a letter."

	self assert: (UnicodeWords on: '京都に行く') asArray equals: #( '京' '都' 'に' '行' 'く' ).
	self assert: (UnicodeWords on: 'ドラゴンボール') asArray equals: #( 'ドラゴンボール' ).
	self assert: (UnicodeWords on: '한국어abc') asArray equals: #( '한국어abc' )
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testDictionariesToUse [
	"Without the dictionary of Chinese and Japanese, the text has the words of the default rules."

	self
		assert: (UnicodeDictionaryWords on: '京都ภาษาไทย' dictionaries: { UnicodeThaiDictionary default }) asArray
		equals: #( '京' '都' 'ภาษา' 'ไทย' ).
	self
		assert: (UnicodeDictionaryWords on: '京都ภาษาไทย' dictionaries: { UnicodeChineseJapaneseDictionary default }) asArray
		equals: #( '京都' 'ภาษาไทย' )
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testDigitsAndLatin [
	"Digits and Latin letters are not of the run. The number signs of Chinese are."

	self
		assertParts: #( '2026' '年' '12' '月' '24' '日' );
		assertParts: #( '私' 'は' 'Unicode' 'を' '使う' );
		assertParts: #( '一' '〇〇' '円' )
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testExtentUnderTheCursor [
	"In the middle of a word, at its start and at its end."

	| words |
	words := UnicodeDictionaryWords on: '北京大学生'.
	3 to: 5 do: [ :index | self assert: (words intervalAt: index) equals: (3 to: 5) ].
	self assert: (words segmentAt: 2) equals: '北京'
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testGaps [
	"ICU has no dictionary for a Kana repeat mark, and passes over what touches it."

	self
		assertParts: #( '京都〱京都' );
		assertParts: #( '京都〱' )
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testHalfwidthKatakana [
	"It is looked up in the usual form, and a sound mark is never alone."

	self
		assertParts: #( 'ｶﾞｷﾞｸﾞ' 'の' );
		assertParts: #( 'ﾄﾞﾗｺﾞﾝ' 'ﾎﾞｰﾙ' )
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testKatakana [
	"The dictionary cuts it too. What it does not have stays together up to eight characters. A longer group costs more than its characters one by one."

	self
		assertParts: #( 'ドラゴン' 'ボール' 'ゼット' );
		assertParts: #( '東京' 'スカイ' 'ツリー' 'へ' );
		assertParts: {
				(String new: 8 withAll: $ヷ).
				'京都' };
		assertParts: ((1 to: 9) collect: [ :each | 'ヷ' ])
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testKorean [
	"No dictionary cuts it. ICU separates it from the letters around it."

	self
		assertParts: #( '한국어' '中文' '한국' );
		assertParts: #( '한국어' 'abc' '한국어' '12' )
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testLinesAreUnchanged [
	"The rules of UAX #14 decide alone, with the dictionary or without it."

	#( '京都に行く。' '東京スカイツリーへ' '中国人「北京」 word' 'ｶﾞｷﾞちょっとー' '한국어 中文' ) do: [ :each |
			self assert: (UnicodeDictionaryLines on: each) boundaries equals: (UnicodeLines on: each) boundaries.
			self
				assert: ((UnicodeDictionaryLines on: each) wrapTo: 4 measuredBy: [ :text | text size ])
				equals: ((UnicodeLines on: each) wrapTo: 4 measuredBy: [ :text | text size ]) ]
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testMixedScripts [
	"Each dictionary cuts the characters of its script, and the rules decide between them."

	self
		assertParts: #( '中国人' 'ไทย' 'ภาษา' '北京' );
		assertParts: #( '京都' 'မြန်မာ' 'စာ' '北京' );
		assertParts: #( '我' '喜欢' 'กรุงเทพ' '学习' '中文' );
		assertParts: #( 'Tokyo' 'の' '京都' ' ' 'word' 'に' )
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testOriginalIndices [
	"A character outside of the Basic Multilingual Plane counts as one, and so does one that becomes several characters."

	| ideograph text |
	ideograph := self string: #( 16r20BB7 ).
	text := ideograph , '野家で食べる'.
	self assert: (UnicodeDictionaryWords on: text) boundaries equals: #( 1 2 4 5 8 ).
	self assertParts: {
			ideograph.
			'野家'.
			'で'.
			'食べる' }.
	text := '㌀京都' , ideograph , '京都'.
	self assert: (UnicodeDictionaryWords on: text) boundaries equals: #( 1 2 4 5 7 )
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testPunctuation [

	self
		assertParts: #( '東京' '都知事' '・' '大阪' '。' );
		assertParts: #( '「' '京都' '」' ' ' '東京' )
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testReadingMarks [
	"ICU cuts before a reading mark of a Vietnamese ideograph when a normalization changes nothing in the run. Else the mark is a part of the ideograph, and the cut goes before both. A halfwidth sign that makes a vowel long changes. But after a Kana repeat mark it is not of the run, unless a boundary of the rules is between them."

	| mark marked |
	mark := self string: #( 16r16FF0 ).
	marked := '都' , mark.
	self
		assertParts: {
				'京都'.
				mark.
				'に' };
		assertParts: {
				'京'.
				marked.
				'に'.
				'㌀' };
		assertParts: {
				'ｶﾞ'.
				'カ'.
				'に'.
				'京'.
				marked.
				'に' };
		assertParts: {
				'〱ｰ京都'.
				mark.
				'に' };
		assertParts: {
				'、'.
				'ｰ'.
				'京'.
				marked.
				'に' };
		assertParts: {
				'〱'.
				'、'.
				'ｰ'.
				'京'.
				marked.
				'に' }
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testUnknownCharacters [
	"A character that no word has is a word."

	self
		assertParts: {
				(self string: #( 16r3400 )).
				(self string: #( 16r3401 )).
				'京都' };
		assertParts: {
				(self string: #( 16r3134A )).
				'京都' }
]

{ #category : 'tests' }
UnicodeChineseJapaneseWordsTest >> testWords [

	self
		assertParts: #( '京都' 'に' '行く' );
		assertParts: #( '東京' '都' 'に' '行く' );
		assertParts: #( '北京' '大学生' );
		assertParts: #( '我' '喜欢' '学习' '中文' );
		assertParts: #( '中华' '人民' '共和国' ).
	self assert: (UnicodeDictionaryWords on: '京都に行く。') words equals: #( '京都' 'に' '行く' )
]
