"
I am the rules `line_normal_cj` of ICU, for the style normal in Chinese, Japanese and Korean.

The quotation marks “ and ” are brackets for me, as for the style strict. A line can break before a small Kana, and before 〜 and ゠, which have the class NSX.
"
Class {
	#name : 'UnicodeChineseJapaneseNormalLineContext',
	#superclass : 'UnicodeTailoredLineContext',
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
UnicodeChineseJapaneseNormalLineContext class >> rulesName [

	^ #line_normal_cj
]
