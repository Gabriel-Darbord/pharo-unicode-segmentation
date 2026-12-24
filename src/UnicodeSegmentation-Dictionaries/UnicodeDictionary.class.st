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

My characters are those of my script that have the class SA in Line_Break. `kinds` has a byte for each code point of the block of 128 at `firstCodePoint`, with a bit for each of `includes:`, `canStartWord:`, `canEndWord:` and `isMark:`.

A subclass answers `firstCodePoint`, `startsOfWords`, `neverEndsWords` and `minimumRunSize`. `UnicodeDictionaryGenerator` writes its methods `packed`, `wordCount` and `sourceChecksum`.
"
Class {
	#name : 'UnicodeDictionary',
	#superclass : 'Object',
	#instVars : [
		'words',
		'kinds'
	],
	#classInstVars : [
		'default'
	],
	#category : 'UnicodeSegmentation-Dictionaries-Words',
	#package : 'UnicodeSegmentation-Dictionaries',
	#tag : 'Words'
}

{ #category : 'accessing' }
UnicodeDictionary class >> default [
	"Answer the instance that every segmentation shares."

	^ default ifNil: [ default := self new ]
]

{ #category : 'accessing' }
UnicodeDictionary class >> firstCodePoint [
	"Answer the start of the block of 128 code points that holds the characters of the script."

	^ self subclassResponsibility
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

{ #category : 'characters' }
UnicodeDictionary >> canStartWord: codePoint [
	"Tell whether a word can start with this character, when I look for the end of a part that I do not know."

	^ self is: codePoint of: 2
]

{ #category : 'accessing' }
UnicodeDictionary >> firstCodePoint [

	^ self class firstCodePoint
]

{ #category : 'characters' }
UnicodeDictionary >> includes: codePoint [
	"Tell whether this is one of the characters that I cut into words."

	^ self is: codePoint of: 1
]

{ #category : 'private' }
UnicodeDictionary >> is: codePoint of: aKind [

	| index |
	index := codePoint - self firstCodePoint + 1.
	^ (index between: 1 and: 128) and: [ (self kinds at: index) anyMask: aKind ]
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

	^ self firstCodePoint + 127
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
	^ (self firstCodePoint to: self lastCodePoint)
		  collect: [ :codePoint |
				  (lineBreaks at: codePoint) == #SA
					  ifTrue: [ self kindOf: codePoint category: (categories at: codePoint) ]
					  ifFalse: [ 0 ] ]
		  as: ByteArray
]

{ #category : 'private' }
UnicodeDictionary >> newWords [

	| list |
	list := UnicodeWordList firstCodePoint: self firstCodePoint bytes: self class unpackedBytes.
	list size = self class wordCount ifFalse: [ self error: 'The table does not have all the words' ].
	^ list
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
UnicodeDictionary >> words [
	"Answer my UnicodeWordList. The first text that needs it has it unpacked, and it is kept."

	^ words ifNil: [ words := self newWords ]
]
