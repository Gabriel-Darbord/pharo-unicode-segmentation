Class {
	#name : 'UnicodeLinesTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
UnicodeLinesTest >> testChinese [
	"A line can break between ideographs, but not before a full stop."

	self assert: (UnicodeLines on: '中文。中') asArray equals: #( '中' '文。' '中' )
]

{ #category : 'tests' }
UnicodeLinesTest >> testEveryLineEndIsMandatory [
	"LF, VT, FF, CR, NEL, LINE SEPARATOR and PARAGRAPH SEPARATOR."

	#( 16r0A 16r0B 16r0C 16r0D 16r85 16r2028 16r2029 ) do: [ :codePoint |
		self assert: (UnicodeLines on: 'a' , (String with: codePoint asCharacter) , 'b') mandatoryBreaks equals: #( 3 4 ) ]
]

{ #category : 'tests' }
UnicodeLinesTest >> testMandatoryAndAllowedBreaks [

	| lines |
	lines := UnicodeLines on: 'One two' , String crlf , 'three'.
	self assert: lines allowedBreaks equals: #( 5 ).
	self assert: lines mandatoryBreaks equals: #( 10 15 ).
	self assert: (lines isAllowedBreak: 5).
	self deny: (lines isMandatoryBreak: 5).
	self assert: (lines isMandatoryBreak: 10).
	self deny: (lines isAllowedBreak: 10).
	#( 0 1 2 9 16 ) do: [ :index |
			self deny: (lines isBreak: index).
			self deny: (lines isMandatoryBreak: index).
			self deny: (lines isAllowedBreak: index) ]
]

{ #category : 'tests' }
UnicodeLinesTest >> testNoBreaks [

	self assertEmpty: (UnicodeLines on: '') mandatoryBreaks.
	self assertEmpty: (UnicodeLines on: '') allowedBreaks.
	self assert: (UnicodeLines on: 'a') mandatoryBreaks equals: #( 2 )
]

{ #category : 'tests' }
UnicodeLinesTest >> testNumbersAndPunctuation [

	self
		assert: (UnicodeLines on: 'It costs $(12.35), or 5 % less.') asArray
		equals: #( 'It ' 'costs ' '$(12.35), ' 'or ' '5 ' '% ' 'less.' )
]

{ #category : 'tests' }
UnicodeLinesTest >> testThaiNeedsADictionary [
	"The two words 'Thai language' stay together, as nothing tells them apart without one."

	self assert: (UnicodeLines on: 'ภาษาไทย') size equals: 1
]
