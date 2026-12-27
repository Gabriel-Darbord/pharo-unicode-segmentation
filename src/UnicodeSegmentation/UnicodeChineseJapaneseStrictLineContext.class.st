"
I am the rules `line_cj` of ICU, for the style strict in Chinese, Japanese and Korean, and for Chinese when no style is asked for.

The quotation marks “ and ” are brackets for me. So a line can break before “ and after ”, also beside a Latin letter or a digit, as in 说¦“OK”¦了. The rules of UAX #14 allow this break only between two wide characters. A small Kana stays with the character before it.
"
Class {
	#name : 'UnicodeChineseJapaneseStrictLineContext',
	#superclass : 'UnicodeTailoredLineContext',
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
UnicodeChineseJapaneseStrictLineContext class >> rulesName [

	^ #line_cj
]
