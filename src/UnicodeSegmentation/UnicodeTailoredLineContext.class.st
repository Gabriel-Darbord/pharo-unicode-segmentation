"
I am the rules of UAX #14 with the changes that ICU makes for a locale and a style. UAX #14 allows such changes, and calls them a tailoring. Each of my subclasses is one file of ICU, which `rulesName` answers.

Most of a tailoring is another class for some characters, which I read from `UnicodeLineRulesData`. For example, the rules `line_normal` give the class ID to a small Kana, and the default rules give it NS, before which no line breaks. My superclass then applies the same rules to other classes. `UnicodeLooseLineContext` and `UnicodeChineseJapaneseLooseLineContext` also change some rules.

ICU makes new classes, and I keep their names: NSX, EXX, POX and PRX have the characters that it takes out of NS, EX, PO and PR. No rule of my superclass names them. So a line can break before and after them, unless a rule about any character forbids it, such as LB14 after an opening bracket.

`UnicodeLineRules` finds the subclass for a locale and a style.

```smalltalk
| ideograph |
ideograph := UnicodeBreakClass named: #ID traits: #( EastAsian ).
UnicodeNormalLineContext automaton classAt: 16r3063. ""ID EastAsian""
UnicodeLineContext automaton classAt: 16r3063. ""NS EastAsian""
(UnicodeNormalLineContext start after: ideograph) verdictBefore: ideograph. ""#break""
```
"
Class {
	#name : 'UnicodeTailoredLineContext',
	#superclass : 'UnicodeLineContext',
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'classes' }
UnicodeTailoredLineContext class >> classesOfSingleCharacters [
	"The characters with another class keep their other properties."

	| classes properties |
	classes := super classesOfSingleCharacters.
	properties := UnicodeSegmentationData propertiesNamed: self propertyNames.
	(UnicodeLineRulesData classNamesIn: self rulesName) keysAndValuesDo: [ :codePoint :className |
		classes at: codePoint put: (self classNamed: className forValues: (properties collect: [ :each | each at: codePoint ])) ].
	^ classes
]

{ #category : 'testing' }
UnicodeTailoredLineContext class >> isAbstract [

	^ self == UnicodeTailoredLineContext
]

{ #category : 'accessing' }
UnicodeTailoredLineContext class >> rulesName [

	^ self subclassResponsibility
]
