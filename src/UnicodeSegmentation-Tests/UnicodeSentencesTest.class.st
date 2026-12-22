Class {
	#name : 'UnicodeSentencesTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
UnicodeSentencesTest >> testFullStopInsideOfASentence [

	self assert: (UnicodeSentences on: 'It is 3.5 m, i.e. short, says the U.S. team.') size equals: 1
]

{ #category : 'tests' }
UnicodeSentencesTest >> testParagraphs [

	self assert: (UnicodeSentences on: 'one' , String crlf , 'two' , String lf) asArray equals: {
			('one' , String crlf).
			('two' , String lf) }
]

{ #category : 'tests' }
UnicodeSentencesTest >> testSentences [

	self
		assert: (UnicodeSentences on: 'He said "Go." Then he left! Did he? Yes.') asArray
		equals: #( 'He said "Go." ' 'Then he left! ' 'Did he? ' 'Yes.' )
]
