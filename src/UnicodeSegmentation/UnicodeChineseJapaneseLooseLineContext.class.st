"
I am the rules `line_loose_cj` of ICU, for the style loose in Chinese, Japanese and Korean. They allow the most breaks.

A line can break:

- where the rules `line_loose` allow it, before “ and after ”;
- before 〜, ゠, ・, ：, ；, ‼ and signs like them, which have the class NSX, and before ！ and ？, which have the class EXX;
- between an ideograph, or a Kana, and a hyphen or an en dash;
- before the signs of a unit in POX, such as ％ and ℃, but not after a letter;
- after the signs of a currency in PRX, such as ￥ and €. Such a sign stays with a number before it, and not with one after it.
"
Class {
	#name : 'UnicodeChineseJapaneseLooseLineContext',
	#superclass : 'UnicodeLooseLineContext',
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'classes' }
UnicodeChineseJapaneseLooseLineContext class >> classesOfSingleCharacters [
	"The rules name U+2013 EN DASH, which they treat as a hyphen."

	^ super classesOfSingleCharacters
		  at: 16r2013 put: (UnicodeBreakClass named: #BA traits: #( EnDash ));
		  yourself
]

{ #category : 'accessing' }
UnicodeChineseJapaneseLooseLineContext class >> rulesName [

	^ #line_loose_cj
]

{ #category : 'private' }
UnicodeChineseJapaneseLooseLineContext >> isHyphen: aClass [

	^ (aClass is: #HH) or: [ aClass has: #EnDash ]
]

{ #category : 'notes' }
UnicodeChineseJapaneseLooseLineContext >> noteAfter: aClass [
	"A hyphen that a line can begin with stays with the letter after it (LB20a). After a joiner it cannot begin a line (LB8a)."

	((aClass is: #HH) and: [ (previous is: #ID) and: [ afterJoiner not ] ]) ifTrue: [ ^ #wordInitial ].
	^ super noteAfter: aClass
]

{ #category : 'rules' }
UnicodeChineseJapaneseLooseLineContext >> verdictOfHyphensBefore: aClass [
	"LB21 does not keep a hyphen with an ideograph before it."

	((previous is: #ID) and: [ self isHyphen: aClass ]) ifTrue: [ ^ #break ].
	^ super verdictOfHyphensBefore: aClass
]

{ #category : 'rules' }
UnicodeChineseJapaneseLooseLineContext >> verdictOfNumbersBefore: aClass [
	"LB23a and LB27 do not know POX and PRX. LB24 knows POX only. In LB25, POX can only be before a number, and PRX only after it."

	((self isAlphabetic: previous) and: [ aClass is: #POX ]) ifTrue: [ ^ #join ]. "LB24"
	((previous is: #POX) and: [ (self isAlphabetic: aClass) or: [ aClass is: #NU ] ]) ifTrue: [ ^ #join ]. "LB24, LB25"
	((previous is: #POX) and: [ aClass is: #OP ]) ifTrue: [ ^ self verdictOfOpenNumberBefore: aClass ]. "LB25"
	((self isInNumber or: [ note == #closedNumber ]) and: [ aClass is: #PRX ]) ifTrue: [ ^ #join ]. "LB25"
	^ super verdictOfNumbersBefore: aClass
]
