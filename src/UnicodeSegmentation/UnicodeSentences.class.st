"
I am the sentences of a string. My rules are the default ones of UAX #29, in `UnicodeSentenceContext`.

```smalltalk
(UnicodeSentences on: 'Is it 3.5? Yes. Good!') asArray. ""#('Is it 3.5? ' 'Yes. ' 'Good!')""
```

A sentence keeps the closing marks, the spaces and the line end that follow it.

I look only at the characters, not at the language. So I take the full stop of an abbreviation for the end of a sentence when a capital letter follows:

```smalltalk
(UnicodeSentences on: 'Mr. Smith left.') asArray. ""#('Mr. ' 'Smith left.')""
```
"
Class {
	#name : 'UnicodeSentences',
	#superclass : 'UnicodeSegmentation',
	#category : 'UnicodeSegmentation-Segments',
	#package : 'UnicodeSegmentation',
	#tag : 'Segments'
}

{ #category : 'accessing' }
UnicodeSentences class >> contextClass [

	^ UnicodeSentenceContext
]
