"
I check the line rules of a locale and a style, one difference at a time, and all the ways to ask for them. `UnicodeLineRulesComparisonTest` compares many texts with ICU4J.
"
Class {
	#name : 'UnicodeLineRulesTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeLineRulesTest >> assertStrict: strict normal: normal loose: loose [
	"The parts are those of the three styles in Japanese. They must be the same in Chinese."

	| text |
	text := '' join: strict.
	#( 'ja' 'zh' 'zh-Hans' 'zh-Hant' ) do: [ :locale |
			self assert: (UnicodeLines on: text locale: locale style: #strict) asArray equals: strict.
			self assert: (UnicodeLines on: text locale: locale style: #normal) asArray equals: normal.
			self assert: (UnicodeLines on: text locale: locale style: #loose) asArray equals: loose ]
]

{ #category : 'running' }
UnicodeLineRulesTest >> forEachRulesDo: aBlock [
	"The rules of UAX #14 are the first ones."

	#( 'root' 'ja' ) do: [ :locale |
		UnicodeLineRules styles do: [ :style | aBlock value: (UnicodeLineRules locale: locale style: style) ] ]
]

{ #category : 'running' }
UnicodeLineRulesTest >> randomTexts: count [

	^ UnicodeLineRulesComparison new randomTexts: count
]

{ #category : 'tests - rules' }
UnicodeLineRulesTest >> testChineseAndJapaneseInOneParagraph [
	"The locale is that of the paragraph. The rules look at the characters only, so they do not know that a part is in another language."

	| text |
	text := '说“OK”やっぱり'.
	self assert: (UnicodeLines on: text locale: 'zh' style: #default) asArray equals: #( '说' '“OK”' 'やっ' 'ぱ' 'り' ).
	self assert: (UnicodeLines on: text locale: 'ja' style: #default) asArray equals: #( '说“OK”や' 'っ' 'ぱ' 'り' ).
	self assert: (UnicodeLines on: text) asArray equals: #( '说“OK”やっ' 'ぱ' 'り' ).
	UnicodeLineRules styles allButFirst do: [ :style |
			self
				assert: (UnicodeLines on: text locale: 'zh' style: style) asArray
				equals: (UnicodeLines on: text locale: 'ja' style: style) asArray ]
]

{ #category : 'tests - rules' }
UnicodeLineRulesTest >> testCombiningSequences [
	"A mark, a variation selector and a joiner stay with the character before them, which gives them its class."

	| voiced selector joiner |
	voiced := 'っ' , (String with: 16r3099 asCharacter).
	selector := '中' , (String with: 16rE0100 asCharacter).
	joiner := '中' , (String with: 16r2060 asCharacter).
	self
		assertStrict: { ('中' , voiced , 'っ') } normal: {
				'中'.
				voiced.
				'っ' }
		loose: {
				'中'.
				voiced.
				'っ' };
		assertStrict: { (selector , '！') } normal: { (selector , '！') } loose: {
				selector.
				'！' };
		assertStrict: { (joiner , 'っ') } normal: { (joiner , 'っ') } loose: { (joiner , 'っ') }
]

{ #category : 'tests - rules' }
UnicodeLineRulesTest >> testDashesAndEllipses [
	"The hyphen is U+2010. In loose, it can begin a line, and then stays with the letter after it. The two parts of a long dash stay together."

	self
		assertStrict: #( '……' ) normal: #( '……' ) loose: #( '…' '…' );
		assertStrict: #( '中‐' 'a' ) normal: #( '中‐' 'a' ) loose: #( '中' '‐a' );
		assertStrict: #( '中–' 'a–' '中' ) normal: #( '中–' 'a–' '中' ) loose: #( '中' '–' 'a–' '中' );
		assertStrict: #( '中-' '中' ) normal: #( '中-' '中' ) loose: #( '中-' '中' );
		assertStrict: #( '中' '——' '中' ) normal: #( '中' '——' '中' ) loose: #( '中' '——' '中' )
]

{ #category : 'tests - questions' }
UnicodeLineRulesTest >> testDefaultIsUnchanged [
	"Who asks for no rules has the tables of UAX #14, and so has who asks for those of the root locale."

	| lines |
	lines := UnicodeLines on: 'やっ'.
	self assert: lines automaton identicalTo: UnicodeLineContext automaton.
	self assert: lines rules name equals: #line.
	self assert: UnicodeLineRules default automaton identicalTo: UnicodeLineContext automaton.
	self assert: 'やっ' unicodeLines asArray equals: #( 'やっ' )
]

{ #category : 'tests - rules' }
UnicodeLineRulesTest >> testEastAsianWidth [
	"LB30 forbids a break between a letter and a bracket that is not wide. In Chinese and Japanese, “ is such a bracket. A bracket that is wide allows it."

	self
		assertStrict: #( 'a“中”' 'a' ) normal: #( 'a“中”' 'a' ) loose: #( 'a“中”' 'a' );
		assertStrict: #( 'a' '「中」' 'a' ) normal: #( 'a' '「中」' 'a' ) loose: #( 'a' '「中」' 'a' )
]

{ #category : 'tests - questions' }
UnicodeLineRulesTest >> testEveryWayToAsk [
	"Forward, backward, and a question about one index to an object that knows nothing yet."

	self forEachRulesDo: [ :rules |
			(self randomTexts: 150) do: [ :text |
					| forward backward allowed mandatory |
					forward := (UnicodeLines on: text rules: rules) boundaries.
					backward := OrderedCollection with: text size + 1.
					(UnicodeLines on: text rules: rules) reverseStartsAndEndsDo: [ :start :end | backward addFirst: start ].
					self assert: backward asArray equals: forward.
					allowed := (UnicodeLines on: text rules: rules) allowedBreaks.
					mandatory := (UnicodeLines on: text rules: rules) mandatoryBreaks.
					self assert: (allowed , mandatory) sorted equals: forward allButFirst.
					1 to: text size + 1 do: [ :index |
							| lines |
							lines := UnicodeLines on: text rules: rules.
							self assert: (lines isBoundary: index) equals: (forward includes: index).
							self assert: (lines isAllowedBreak: index) equals: (allowed includes: index).
							self assert: (lines isMandatoryBreak: index) equals: (mandatory includes: index) ] ] ]
]

{ #category : 'tests - locales' }
UnicodeLineRulesTest >> testFoundLocale [

	#( 'ja' 'ja' 'ja-JP' 'ja' 'JA_jp' 'ja' 'zh-Hans' 'zh' 'zh-hant-tw' 'zh_Hant' 'fr' 'root' 'root' 'root' 'yue' 'root' ) pairsDo: [
		:tag
		:found | self assert: (UnicodeLineRules locale: tag) foundLocale equals: found ]
]

{ #category : 'tests - rules' }
UnicodeLineRulesTest >> testInsideOfALongRun [
	"The answer is the same as in a short text, whatever is before and after."

	| run |
	run := String new: 3000 withAll: $漢.
	self forEachRulesDo: [ :rules |
			UnicodeLineRulesComparison new witnesses do: [ :text |
					| short long |
					short := UnicodeLines on: '漢' , text , '漢' rules: rules.
					long := UnicodeLines on: run , text , run rules: rules.
					2 to: text size + 2 do: [ :index |
							self assert: (long isAllowedBreak: index + 2999) equals: (short isAllowedBreak: index).
							self assert: (long isMandatoryBreak: index + 2999) equals: (short isMandatoryBreak: index) ] ] ]
]

{ #category : 'tests - locales' }
UnicodeLineRulesTest >> testLocalesOfIcu [
	"Each line of the file has a tag, the locale of ICU that has its rules, and the names of the rules for the styles default, strict, normal and loose."

	| lines |
	lines := (UnicodeDataFiles repositoryDirectory / 'data' / 'icu4j-79.1' / 'line-locales.txt') contents lines.
	self assert: lines size equals: 30.
	lines do: [ :line |
			| fields |
			fields := line substrings.
			self assert: fields first -> (UnicodeLineRules locale: fields first) name equals: fields first -> fields third asSymbol.
			#( strict normal loose ) with: (fields allButFirst: 3) do: [ :style :name |
				self assert: fields first -> (UnicodeLineRules locale: fields first style: style) name equals: fields first -> name asSymbol ] ]
]

{ #category : 'tests - rules' }
UnicodeLineRulesTest >> testMandatoryBreaks [
	"They are the same in all the rules, and are never among the allowed ones."

	| text |
	text := 'や' , String crlf , 'っ' , String lf , '……' , (String with: 16r2028 asCharacter) , 'っ'.
	self forEachRulesDo: [ :rules |
			| lines |
			lines := UnicodeLines on: text rules: rules.
			self assert: lines mandatoryBreaks equals: #( 4 6 9 10 ).
			self assert: lines allowedBreaks equals: (rules style = #loose
					 ifTrue: [ #( 7 ) ]
					 ifFalse: [ #(  ) ]) ]
]

{ #category : 'tests - rules' }
UnicodeLineRulesTest >> testNonstarters [
	"The wave dash is free from normal on, and iteration marks and centered punctuation in loose."

	self
		assertStrict: #( '3〜' '5' ) normal: #( '3' '〜' '5' ) loose: #( '3' '〜' '5' );
		assertStrict: #( '人々' ) normal: #( '人々' ) loose: #( '人' '々' );
		assertStrict: #( '中・' '中' ) normal: #( '中・' '中' ) loose: #( '中' '・' '中' );
		assertStrict: #( '中：' ) normal: #( '中：' ) loose: #( '中' '：' )
]

{ #category : 'tests - rules' }
UnicodeLineRulesTest >> testNumbersWithUnits [
	"In loose, a wide unit can leave the number, and a wide sign of a currency can leave the number after it, but not the one before it."

	self
		assertStrict: #( '100％' ) normal: #( '100％' ) loose: #( '100' '％' );
		assertStrict: #( '￥100' ) normal: #( '￥100' ) loose: #( '￥' '100' );
		assertStrict: #( '100￥' ) normal: #( '100￥' ) loose: #( '100￥' );
		assertStrict: #( '￥(100)' ) normal: #( '￥(100)' ) loose: #( '￥' '(100)' );
		assertStrict: #( 'a％' ) normal: #( 'a％' ) loose: #( 'a％' );
		assertStrict: #( '$100%' ) normal: #( '$100%' ) loose: #( '$100%' )
]

{ #category : 'tests - rules' }
UnicodeLineRulesTest >> testPunctuation [
	"A line never begins with a full stop or a closing bracket, nor ends with an opening one."

	self
		assertStrict: #( '中！' ) normal: #( '中！' ) loose: #( '中' '！' );
		assertStrict: #( '中。' '中，' '中' ) normal: #( '中。' '中，' '中' ) loose: #( '中。' '中，' '中' );
		assertStrict: #( '「中」' '（中）' ) normal: #( '「中」' '（中）' ) loose: #( '「中」' '（中）' )
]

{ #category : 'tests - rules' }
UnicodeLineRulesTest >> testQuotationMarks [
	"They are brackets in all the styles of Chinese and Japanese. Without a style they are so in Chinese only. Between two wide characters, LB19a gives the same breaks in the rules of UAX #14."

	self assertStrict: #( '说' '“OK”' '了' ) normal: #( '说' '“OK”' '了' ) loose: #( '说' '“OK”' '了' ).
	self assert: (UnicodeLines on: '说“OK”了' locale: 'zh' style: #default) asArray equals: #( '说' '“OK”' '了' ).
	self assert: (UnicodeLines on: '说“OK”了' locale: 'ja' style: #default) asArray equals: #( '说“OK”了' ).
	self assert: (UnicodeLines on: '说“OK”了') asArray equals: #( '说“OK”了' ).
	self assert: (UnicodeLines on: '说“你”了') asArray equals: #( '说' '“你”' '了' )
]

{ #category : 'tests - questions' }
UnicodeLineRulesTest >> testReading [
	"A question far in a long text reads only what is near, and going back reads no character many times."

	| text |
	text := String new: 5000 streamContents: [ :stream | 500 timesRepeat: [ stream nextPutAll: 'やっぱり、……100％' ] ].
	self forEachRulesDo: [ :rules |
			| counter lines |
			counter := UnicodeReadCounter on: text.
			(UnicodeLines on: counter rules: rules) isBoundary: 4000.
			self assert: counter reads < 100.
			counter := UnicodeReadCounter on: text.
			lines := UnicodeLines on: counter rules: rules.
			text size to: 2 by: -1 do: [ :index | lines previousBoundaryBefore: index ].
			self assert: counter reads <= (text size * 5) ]
]

{ #category : 'tests - tables' }
UnicodeLineRulesTest >> testResetAutomata [

	| automaton |
	automaton := UnicodeLooseLineContext automaton.
	self assert: UnicodeLooseLineContext automaton identicalTo: automaton.
	UnicodeBreakContext resetAutomata.
	self deny: UnicodeLooseLineContext automaton identicalTo: automaton
]

{ #category : 'tests - rules' }
UnicodeLineRulesTest >> testSmallKana [
	"The class CJ: NS for strict, and ID for the others."

	self
		assertStrict: #( 'やっ' 'ぱ' 'り' ) normal: #( 'や' 'っ' 'ぱ' 'り' ) loose: #( 'や' 'っ' 'ぱ' 'り' );
		assertStrict: #( 'コー' 'ヒー' ) normal: #( 'コ' 'ー' 'ヒ' 'ー' ) loose: #( 'コ' 'ー' 'ヒ' 'ー' );
		assertStrict: #( 'ﾃｨ' ) normal: #( 'ﾃ' 'ｨ' ) loose: #( 'ﾃ' 'ｨ' )
]

{ #category : 'tests - rules' }
UnicodeLineRulesTest >> testSmallKanaBeforeAUnit [
	"LB23a keeps an ideograph with a unit after it, and a small Kana is one in the style normal. So this style forbids a break that strict allows."

	self assertStrict: #( 'っ' '％' ) normal: #( 'っ％' ) loose: #( 'っ' '％' )
]

{ #category : 'tests - locales' }
UnicodeLineRulesTest >> testStyleInTheTag [
	"An unknown style in a tag is ignored, as ICU does. The argument for the style wins over the tag."

	self assert: (UnicodeLineRules locale: 'ja-u-lb-strict') style equals: #strict.
	self assert: (UnicodeLineRules locale: 'ja-JP-u-ca-japanese-lb-loose') style equals: #loose.
	self assert: (UnicodeLineRules locale: 'ja-u-lb-tight') style equals: #default.
	self assert: (UnicodeLineRules locale: 'ja-x-u-lb-strict') style equals: #default.
	self assert: (UnicodeLineRules locale: 'ja-u-lb') style equals: #default.
	self assert: (UnicodeLineRules locale: 'ja-u-lb-strict' style: #loose) name equals: #line_loose_cj.
	self assert: (UnicodeLineRules locale: 'ja-u-lb-strict' style: #default) name equals: #line_normal
]

{ #category : 'tests - tables' }
UnicodeLineRulesTest >> testTables [
	"Each set of rules has tables of its own. The number of what decides later must fit in the four bits that UnicodeBreakAutomaton gives it."

	| contexts |
	contexts := UnicodeLineRulesComparison new contextClasses.
	self assert: (contexts collect: [ :each | each automaton ] as: Set) size equals: 6.
	contexts do: [ :each |
			self assert: each automaton lookaheads size <= 14.
			each automaton classes do: [ :class |
					self deny: (class isAnyOf: #( AI CJ SA SG XX )).
					self assert: (each start verdictBefore: class) equals: #join ] ].
	self assertCollection: contexts hasSameElements: (UnicodeLineContext withAllSubclasses reject: [ :each | each isAbstract ])
]

{ #category : 'tests - questions' }
UnicodeLineRulesTest >> testTwoRulesAtOnce [
	"Questions to two objects take turns, and one does not change the other."

	| text strict loose |
	text := 'やっぱり……'.
	strict := UnicodeLines on: text locale: 'ja' style: #strict.
	loose := text unicodeLinesForLocale: 'ja' style: #loose.
	2 timesRepeat: [
			self assert: ((2 to: 6) select: [ :index | strict isAllowedBreak: index ]) equals: #( 3 4 ).
			self assert: ((2 to: 6) select: [ :index | loose isAllowedBreak: index ]) equals: #( 2 3 4 6 ).
			self assert: (strict nextBoundaryAfter: 1) equals: 3.
			self assert: (loose nextBoundaryAfter: 1) equals: 2.
			self assert: (strict wrapTo: 3 measuredBy: [ :part | part size ]) equals: #( 'やっぱ' 'り……' ).
			self assert: (loose wrapTo: 5 measuredBy: [ :part | part size ]) equals: #( 'やっぱり…' '…' ).
			self assert: (strict wrapTo: 5 measuredBy: [ :part | part size ]) equals: #( 'やっぱ' 'り……' ) ]
]

{ #category : 'tests - locales' }
UnicodeLineRulesTest >> testWrongArguments [

	self
		should: [ UnicodeLineRules locale: 'ja' style: #tight ]
		raise: Error
		whoseDescriptionIncludes: 'Not a style'
		description: 'A style that does not exist'.
	#( '' 'ja@lb=strict' 'ja JP' '日本語' ) do: [ :tag |
			self
				should: [ UnicodeLineRules locale: tag style: #strict ]
				raise: Error
				whoseDescriptionIncludes: 'Not a language tag'
				description: tag ]
]
