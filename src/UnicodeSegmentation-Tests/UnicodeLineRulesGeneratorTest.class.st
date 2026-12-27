"
I check that the tables of `UnicodeLineRulesData` are those that the files of ICU give, and that ICU changes only the rules that we know. When ICU changes another rule, `testRulesThatIcuChanges` fails, and the subclasses of `UnicodeTailoredLineContext` need work.
"
Class {
	#name : 'UnicodeLineRulesGeneratorTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeLineRulesGeneratorTest >> generator [

	^ UnicodeLineRulesGenerator on: UnicodeDataFiles repositoryDirectory / 'data' / 'icu-79.1' unicode: UnicodeDataFiles directory
]

{ #category : 'tests' }
UnicodeLineRulesGeneratorTest >> testCharacterWithoutAClassIsFound [
	"A file that takes a character out of a class must put it in another one."

	| directory generator |
	directory := FileSystem memory root.
	(directory / 'rules') ensureCreateDirectory.
	directory / 'rules' / 'line.txt' writeStreamDo: [ :stream | stream nextPutAll: '$NS = [:LineBreak = Nonstarter:];' ].
	directory / 'rules' / 'other.txt' writeStreamDo: [ :stream |
		stream nextPutAll: '$NS = [[:LineBreak = Nonstarter:] - [\u3005]]; # a comment' ].
	generator := UnicodeLineRulesGenerator on: directory unicode: UnicodeDataFiles directory.
	self
		should: [ generator classChangesIn: 'other' ]
		raise: Error
		whoseDescriptionIncludes: 'without a class'
		description: 'U+3005 is in no class'
]

{ #category : 'tests' }
UnicodeLineRulesGeneratorTest >> testEveryFileHasAContext [

	self
		assertCollection: (UnicodeLineRulesComparison new contextClasses collect: [ :each | each rulesName ])
		hasSameElements: (self generator ruleNames collect: [ :each | each asSymbol ]) , #( line )
]

{ #category : 'tests' }
UnicodeLineRulesGeneratorTest >> testRulesThatIcuChanges [
	"The files for strict and normal change classes only."

	| generator changes |
	generator := self generator.
	#( 'line_cj' 'line_normal' 'line_normal_cj' ) do: [ :name |
		self assert: (generator ruleChangesIn: name) equals: #( #(  ) #(  ) ) ].
	self assert: (generator ruleChangesIn: 'line_loose') first equals: #( '[$LB20NonBreaks - $IN] $CM* $IN' ).
	changes := (generator ruleChangesIn: 'line_loose_cj') first.
	self assert: (changes first beginsWith: '$AL_FOLLOW = ').
	self
		assert: changes allButFirst
		equals: #( '[$LB20NonBreaks - $ID] $CM* ($BA | $HH | $HY | $NS)' '$ID $CM* ([$BA-[\u2013]] | $HY | $NS)'
			   '[$LB20NonBreaks - $IN] $CM* $IN' '($PR | $PO | $POX) $CM* ($ALPlus | $HL)' '($ALPlus | $HL) $CM* ($PR | $PO | $POX)'
			   '^$CM+ ($PR | $PO | $POX)' '(($PR | $PO | $POX) $CM*)? (($OP | $HY) $CM*)? ($IS $CM*)? $NU ($CM* ($NU | $SY | $IS))* ($CM* ($CL | $CP))? ($CM* ($PR | $PRX | $PO))?' )
]

{ #category : 'tests' }
UnicodeLineRulesGeneratorTest >> testSmallKanaAreTheClassCJ [
	"What the style normal changes is the class CJ of the Unicode Character Database, and nothing else."

	| lineBreak names |
	lineBreak := UnicodeSegmentationData propertyNamed: #Line_Break.
	names := UnicodeLineRulesData classNamesIn: #line_normal.
	0 to: 16r3FFFF do: [ :codePoint |
			(lineBreak at: codePoint) == #CJ
				ifTrue: [ self assert: (names at: codePoint) equals: #ID ]
				ifFalse: [ self deny: (names includesKey: codePoint) ] ]
]

{ #category : 'tests' }
UnicodeLineRulesGeneratorTest >> testTablesAreThoseOfTheFiles [

	| generator |
	generator := self generator.
	self assert: (self class compiler evaluate: generator classTable) equals: UnicodeLineRulesData classTable.
	self assert: (self class compiler evaluate: generator localeTable) equals: UnicodeLineRulesData localeTable.
	self assert: UnicodeLineRulesData icuVersion equals: '79.1'
]
