"
I am the rules `line_normal` of ICU. A line can break before a small Kana and before the prolonged sound mark, as before any other Kana.

ICU uses me for the style normal of most locales, and also for Japanese and Korean when no style is asked for.
"
Class {
	#name : 'UnicodeNormalLineContext',
	#superclass : 'UnicodeTailoredLineContext',
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
UnicodeNormalLineContext class >> rulesName [

	^ #line_normal
]
