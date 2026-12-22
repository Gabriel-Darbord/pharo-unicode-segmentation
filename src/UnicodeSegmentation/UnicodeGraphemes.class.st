"
I am the grapheme clusters of a string: what a reader sees as one character, even when the string has several code points for it. My rules are those of UAX #29 for extended grapheme clusters, in `UnicodeGraphemeContext`.

```smalltalk
| cafe |
cafe := 'cafe' , (String with: 16r301 asCharacter).
cafe size. ""5""
(UnicodeGraphemes on: cafe) size. ""4""
(UnicodeGraphemes on: cafe) last size. ""2""
```

An editor moves its cursor and erases by one of my segments. A label that is too long is cut between two of them:

```smalltalk
((UnicodeGraphemes on: 'Hello world') truncateTo: 5 ellipsis: '...') . ""'He...'""
(UnicodeGraphemes on: 'Hello') truncateTo: 5. ""'Hello'""
```
"
Class {
	#name : 'UnicodeGraphemes',
	#superclass : 'UnicodeSegmentation',
	#category : 'UnicodeSegmentation-Segments',
	#package : 'UnicodeSegmentation',
	#tag : 'Segments'
}

{ #category : 'accessing' }
UnicodeGraphemes class >> contextClass [

	^ UnicodeGraphemeContext
]
