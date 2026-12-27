"
I run the examples of the class comments, of the README and of the pages in `docs`. An example is a block of code marked `smalltalk`. A line that ends with a comment, after its full stop, says what the expression prints:

    3 + 4. ""7""

A block that has no such line is not run, but it must compile.
"
Class {
	#name : 'UnicodeExamplesTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSegmentation-Tests-Tests',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
UnicodeExamplesTest >> examplesIn: aString [
	"Answer the code of each block marked as smalltalk."

	| blocks lines |
	blocks := OrderedCollection new.
	lines := nil.
	aString lines do: [ :line |
			line = '```smalltalk'
				ifTrue: [ lines := OrderedCollection new ]
				ifFalse: [
						lines ifNotNil: [
								line = '```'
									ifTrue: [
											blocks add: lines.
											lines := nil ]
									ifFalse: [ lines add: line ] ] ] ].
	^ blocks
]

{ #category : 'running' }
UnicodeExamplesTest >> resultIn: aLine [
	"Answer what is between the quotes at the end of the line, or nil."

	| start |
	(aLine endsWith: '"') ifFalse: [ ^ nil ].
	start := aLine indexOfSubCollection: '. "'.
	^ start = 0 ifFalse: [ aLine copyFrom: start + 3 to: aLine size - 1 ]
]

{ #category : 'running' }
UnicodeExamplesTest >> runExample: lines from: aSource [
	"Each result is that of all the lines before it, as a reader would run them."

	| count code |
	count := 0.
	code := ''.
	lines do: [ :line |
			code := code , line , String cr.
			(self resultIn: line) ifNotNil: [ :result |
					count := count + 1.
					self assert: aSource -> line -> (self class compiler evaluate: code) printString equals: aSource -> line -> result ] ].
	self class compiler compile: 'example' , String cr , code.
	^ count
]

{ #category : 'running' }
UnicodeExamplesTest >> runExamplesIn: aString from: aSource [
	"Answer how many results were checked."

	^ (self examplesIn: aString) inject: 0 into: [ :count :lines | count + (self runExample: lines from: aSource) ]
]

{ #category : 'tests' }
UnicodeExamplesTest >> runExamplesInFile: aFileReference [

	^ self runExamplesIn: aFileReference contents from: aFileReference basename
]

{ #category : 'tests' }
UnicodeExamplesTest >> testClassComments [

	| packages count |
	packages := {
		            UnicodeSegmentation.
		            UnicodeSegmentationDataGenerator.
		            UnicodeNormalizationForm.
		            UnicodeNormalizationDataGenerator.
		            self class } flatCollect: [ :class | class package definedClasses asArray ].
	count := packages inject: 0 into: [ :sum :class | sum + (self runExamplesIn: class comment from: class name) ].
	self assert: count > 20
]

{ #category : 'tests' }
UnicodeExamplesTest >> testEverySegmentationHasAnExample [

	UnicodeSegmentation withAllSubclassesDo: [ :class | self assert: (self runExamplesIn: class comment from: class name) > 0 ]
]

{ #category : 'tests' }
UnicodeExamplesTest >> testReadmeAndPages [

	| directory |
	directory := UnicodeDataFiles repositoryDirectory.
	self assert: (self runExamplesInFile: directory / 'README.md') > 0.
	self assert: (self runExamplesInFile: directory / 'docs' / 'usage.md') > 0.
	(directory / 'docs') files do: [ :each | self runExamplesInFile: each ]
]
