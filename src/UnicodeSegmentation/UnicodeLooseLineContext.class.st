"
I am the rules `line_loose` of ICU, for the style loose of most locales.

A line can break before a small Kana and before an iteration mark such as 々, which has the class NSX. It can also break between two ellipses.
"
Class {
	#name : 'UnicodeLooseLineContext',
	#superclass : 'UnicodeTailoredLineContext',
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
UnicodeLooseLineContext class >> rulesName [

	^ #line_loose
]

{ #category : 'rules' }
UnicodeLooseLineContext >> verdictOfHyphensBefore: aClass [
	"LB22 does not keep two characters of the class IN together."

	((previous is: #IN) and: [ aClass is: #IN ]) ifTrue: [ ^ #break ].
	^ super verdictOfHyphensBefore: aClass
]
