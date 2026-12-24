"
I find the files that come from ICU 79.1, and the answers of ICU4J 79.1, for the tests. They are in the `data` directory of the repository, which `UnicodeDataFiles` finds.

```smalltalk
UnicodeDictionaryFiles icu / 'thaidict.txt'
```
"
Class {
	#name : 'UnicodeDictionaryFiles',
	#superclass : 'Object',
	#category : 'UnicodeSegmentation-DictionaryTests-Support',
	#package : 'UnicodeSegmentation-DictionaryTests',
	#tag : 'Support'
}

{ #category : 'accessing' }
UnicodeDictionaryFiles class >> comparison [
	"Answer the directory of the texts of the fixed comparison, and of the answers of ICU4J to them."

	^ UnicodeDataFiles repositoryDirectory / 'data' / 'icu4j-79.1'
]

{ #category : 'accessing' }
UnicodeDictionaryFiles class >> icu [
	"Answer the directory of the files that come from ICU."

	^ UnicodeDataFiles repositoryDirectory / 'data' / 'icu-79.1'
]
