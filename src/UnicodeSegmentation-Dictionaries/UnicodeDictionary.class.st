"
I know the words of a language that does not put spaces between them, and what its characters can do in a word. Each language is a subclass, in a package of its own.

```smalltalk
| thai |
thai := UnicodeThaiDictionary default.
thai includes: 16r0E01. ""true""
thai includes: $a codePoint. ""false""
```

`UnicodeDictionaryWords` and `UnicodeDictionaryLines` take instances of my subclasses. `UnicodeDictionaryRun` asks me what it needs to cut a text.

`words` is the `UnicodeWordList`. I unpack it the first time that a text needs it. `default` is the instance that all segmentations share, and `reset` forgets it and its tables.

In general my characters are those of my script that have the class SA in Line_Break. They are in the blocks of 128 code points that start at the numbers in `blocks`. `kinds` has a byte for each code point of these blocks, with a bit for each of `includes:`, `canStartWord:`, `canEndWord:` and `isMark:`.

A subclass answers `firstCodePoint`, `startsOfWords`, `neverEndsWords` and `minimumRunSize`, and `blocks` when there are several. One whose words have costs, as `UnicodeChineseJapaneseDictionary`, answers its own `newWords`, `is:of:` and `newRunOn:`.

`UnicodeDictionaryGenerator` writes the methods `packed`, `wordCount` and `sourceChecksum`.
"
Class {
	#name : 'UnicodeDictionary',
	#superclass : 'Object',
	#instVars : [
		'words',
		'kinds',
		'blocks'
	],
	#classInstVars : [
		'default'
	],
	#category : 'UnicodeSegmentation-Dictionaries-Words',
	#package : 'UnicodeSegmentation-Dictionaries',
	#tag : 'Words'
}

{ #category : 'accessing' }
UnicodeDictionary class >> blocks [
	"Answer the start of each block of 128 code points that holds characters of the script, the one of firstCodePoint first."

	^ { self firstCodePoint }
]

{ #category : 'accessing' }
UnicodeDictionary class >> default [
	"Answer the instance that every segmentation shares."

	^ default ifNil: [ default := self new ]
]

{ #category : 'accessing' }
UnicodeDictionary class >> firstCodePoint [
	"Answer the start of the first block of 128 code points that holds the characters of the script. The words are made of the characters from there on."

	^ self subclassResponsibility
]

{ #category : 'testing' }
UnicodeDictionary class >> hasCosts [
	"Tell whether each word has a cost. Then the words are not a UnicodeWordList, and another generator writes them."

	^ false
]

{ #category : 'testing' }
UnicodeDictionary class >> isAbstract [

	^ self == UnicodeDictionary
]

{ #category : 'generated data' }
UnicodeDictionary class >> packed [
	"Answer the bytes of the UnicodeWordList, gzipped, then in base64."

	^ self subclassResponsibility
]

{ #category : 'class initialization' }
UnicodeDictionary class >> reset [
	"Forget the unpacked tables of every language. The next segmentation that needs them unpacks them again."

	<script>
	self withAllSubclassesDo: [ :each | each resetDefault ]
]

{ #category : 'class initialization' }
UnicodeDictionary class >> resetDefault [

	default := nil
]

{ #category : 'generated data' }
UnicodeDictionary class >> sourceChecksum [
	"Answer the SHA-256 of the source file, in hexadecimal."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
UnicodeDictionary class >> sourceName [
	"Answer the name of the source file, in the dictionaries of ICU."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
UnicodeDictionary class >> unpackedBytes [

	^ (GZipReadStream on: self packed base64Decoded) upToEnd asByteArray
]

{ #category : 'generated data' }
UnicodeDictionary class >> wordCount [
	"Answer the number of words of the source file."

	^ self subclassResponsibility
]

{ #category : 'characters' }
UnicodeDictionary >> canEndWord: codePoint [
	"Tell whether a word can end with this character, when I look for the end of a part that I do not know."

	^ self is: codePoint of: 4
]

{ #category : 'runs' }
UnicodeDictionary >> canStartAfter: anIndex in: aString [
	"Tell whether a scanner can start after this character of mine, with no need to know what is before it. In general the cuts of a run depend on the whole run."

	^ false
]

{ #category : 'characters' }
UnicodeDictionary >> canStartWord: codePoint [
	"Tell whether a word can start with this character, when I look for the end of a part that I do not know."

	^ self is: codePoint of: 2
]

{ #category : 'runs' }
UnicodeDictionary >> continuesGapAt: codePoint [
	"Tell whether this character goes on with a gap, which is a part of the text that no dictionary cuts, even when I have some of its characters."

	^ false
]

{ #category : 'runs' }
UnicodeDictionary >> continuesRunAt: anIndex in: aString [
	"Tell whether the character at anIndex is of the same run as the one before it, which is one of mine. Only a dictionary that answers true to canStartAfter:in: needs to know."

	^ false
]

{ #category : 'testing' }
UnicodeDictionary >> cutsLines [
	"Tell whether a line can end between two of my words. It cannot when the rules of UAX #14 decide alone."

	^ true
]

{ #category : 'accessing' }
UnicodeDictionary >> firstCodePoint [

	^ blocks min
]

{ #category : 'testing' }
UnicodeDictionary >> hasGaps [
	"Tell whether startsGapAt: can answer true."

	^ false
]

{ #category : 'characters' }
UnicodeDictionary >> includes: codePoint [
	"Tell whether this is one of the characters that I cut into words."

	^ self is: codePoint of: 1
]

{ #category : 'initialization' }
UnicodeDictionary >> initialize [

	super initialize.
	blocks := self class blocks
]

{ #category : 'private' }
UnicodeDictionary >> is: codePoint of: aKind [

	| before |
	before := 0.
	blocks do: [ :first |
			(codePoint between: first and: first + 127) ifTrue: [ ^ (self kinds at: before + codePoint - first + 1) anyMask: aKind ].
			before := before + 128 ].
	^ false
]

{ #category : 'characters' }
UnicodeDictionary >> isMark: codePoint [
	"Tell whether this is a combining mark, which stays with what is before it."

	^ self is: codePoint of: 8
]

{ #category : 'private' }
UnicodeDictionary >> kindOf: codePoint category: aCategory [

	| kind |
	kind := 1.
	(self startsOfWords includes: codePoint) ifTrue: [ kind := kind + 2 ].
	(self neverEndsWords includes: codePoint) ifFalse: [ kind := kind + 4 ].
	(#( Mn Mc Me ) includes: aCategory) ifTrue: [ kind := kind + 8 ].
	^ kind
]

{ #category : 'private' }
UnicodeDictionary >> kinds [

	^ kinds ifNil: [ kinds := self newKinds ]
]

{ #category : 'accessing' }
UnicodeDictionary >> lastCodePoint [

	^ blocks max + 127
]

{ #category : 'language' }
UnicodeDictionary >> minimumRunSize [
	"Answer how many characters a run needs, at least, for me to cut it."

	^ self subclassResponsibility
]

{ #category : 'language' }
UnicodeDictionary >> neverEndsWords [
	"Answer those of my code points that no word ends with."

	^ self subclassResponsibility
]

{ #category : 'private' }
UnicodeDictionary >> newKinds [

	| lineBreaks categories |
	lineBreaks := UnicodeSegmentationData propertyNamed: #Line_Break.
	categories := UnicodeSegmentationData propertyNamed: #General_Category.
	^ (blocks flatCollect: [ :first | first to: first + 127 ])
		  collect: [ :codePoint |
				  (lineBreaks at: codePoint) == #SA
					  ifTrue: [ self kindOf: codePoint category: (categories at: codePoint) ]
					  ifFalse: [ 0 ] ]
		  as: ByteArray
]

{ #category : 'runs' }
UnicodeDictionary >> newRunOn: aString [
	"Answer what cuts the runs of my characters in this string."

	^ UnicodeDictionaryRun on: aString
]

{ #category : 'private' }
UnicodeDictionary >> newWords [

	| list |
	list := UnicodeWordList firstCodePoint: self class firstCodePoint bytes: self class unpackedBytes.
	list size = self class wordCount ifFalse: [ self error: 'The table does not have all the words' ].
	^ list
]

{ #category : 'runs' }
UnicodeDictionary >> startsGapAt: codePoint [
	"Tell whether this character starts a gap."

	^ false
]

{ #category : 'language' }
UnicodeDictionary >> startsOfWords [
	"Answer the code points that a word can start with."

	^ self subclassResponsibility
]

{ #category : 'language' }
UnicodeDictionary >> suffixSizeIn: aString at: anIndex [
	"Answer how many characters at anIndex stay with the word that ends before it. No word of mine starts there."

	^ 0
]

{ #category : 'accessing' }
UnicodeDictionary >> wordContextClass [
	"Answer the rules for words that go with me."

	^ UnicodeDictionaryWordContext
]

{ #category : 'accessing' }
UnicodeDictionary >> words [
	"Answer my UnicodeWordList. The first text that needs it has it unpacked, and it is kept."

	^ words ifNil: [ words := self newWords ]
]
