"
I read the word lists of ICU and write the packed tables of the subclasses of `UnicodeDictionary`.

`directory` holds the files `thaidict.txt`, `laodict.txt` and `khmerdict.txt`. The repository has them in `data/icu-79.1`. This makes the tables again:

```smalltalk
(UnicodeDictionaryGenerator on: 'data/icu-79.1' asFileReference) generate
```

`scripts/fetch-dictionaries.sh` downloads the files and checks them.
"
Class {
	#name : 'UnicodeDictionaryGenerator',
	#superclass : 'Object',
	#instVars : [
		'directory'
	],
	#category : 'UnicodeSegmentation-DictionaryGenerator',
	#package : 'UnicodeSegmentation-DictionaryGenerator'
}

{ #category : 'instance creation' }
UnicodeDictionaryGenerator class >> on: aFileReference [

	^ self new setDirectory: aFileReference
]

{ #category : 'accessing' }
UnicodeDictionaryGenerator >> bytesFor: aDictionaryClass [
	"Answer the table before it is compressed. It depends only on the file."

	^ (UnicodeWordListBuilder firstCodePoint: aDictionaryClass firstCodePoint words: (self wordsFor: aDictionaryClass)) bytes
]

{ #category : 'reading' }
UnicodeDictionaryGenerator >> checksumFor: aDictionaryClass [
	"Answer the SHA-256 of the source file."

	^ (SHA256 new hashMessage: (directory / aDictionaryClass sourceName) binaryReadStream upToEnd) hex
]

{ #category : 'generating' }
UnicodeDictionaryGenerator >> compile: selector value: anObject in: aDictionaryClass [

	aDictionaryClass class
		compile: (String streamContents: [ :stream |
					 stream
						 nextPutAll: selector;
						 cr;
						 tab;
						 nextPutAll: '"UnicodeDictionaryGenerator writes this method."';
						 cr;
						 cr;
						 tab;
						 nextPutAll: '^ ';
						 print: anObject ])
		classified: 'generated data'
]

{ #category : 'generating' }
UnicodeDictionaryGenerator >> generate [
	"Write the table of each language that is loaded in the image and has a list of words without costs."

	UnicodeDictionary allSubclassesDo: [ :each | (each isAbstract or: [ each hasCosts ]) ifFalse: [ self generate: each ] ].
	UnicodeDictionary reset
]

{ #category : 'generating' }
UnicodeDictionaryGenerator >> generate: aDictionaryClass [

	self
		compile: #packed value: (self packed: (self bytesFor: aDictionaryClass)) in: aDictionaryClass;
		compile: #sourceChecksum value: (self checksumFor: aDictionaryClass) in: aDictionaryClass;
		compile: #wordCount value: (self wordsFor: aDictionaryClass) size in: aDictionaryClass
]

{ #category : 'generating' }
UnicodeDictionaryGenerator >> packed: aByteArray [
	"The gzip of another version of Pharo may write the same bytes in another way."

	^ (ByteArray streamContents: [ :stream |
			   (GZipWriteStream on: stream)
				   nextPutAll: aByteArray;
				   close ]) base64Encoded
]

{ #category : 'initialization' }
UnicodeDictionaryGenerator >> setDirectory: aFileReference [

	directory := aFileReference
]

{ #category : 'reading' }
UnicodeDictionaryGenerator >> wordsFor: aDictionaryClass [
	"Answer the words of the source file, in its order: the lines that are not empty and not a comment. The file begins with a byte order mark."

	| contents |
	contents := directory / aDictionaryClass sourceName readStreamDo: [ :stream | stream contents ].
	contents first codePoint = 16rFEFF ifTrue: [ contents := contents allButFirst ].
	^ (contents lines collect: [ :each | each trimBoth ]) reject: [ :each | each isEmpty or: [ each first = $# ] ]
]
