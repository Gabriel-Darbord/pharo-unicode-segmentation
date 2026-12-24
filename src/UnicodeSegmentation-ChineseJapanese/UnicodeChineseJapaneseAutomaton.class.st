"
I am the tables of `UnicodeChineseJapaneseWordContext`. Its rules ask for the script of some characters, and the properties in `UnicodeSegmentationData` do not say it. I take it from `UnicodeChineseJapaneseCharacters`: a character of the scripts Han and Hiragana has the class #Ideographic for me, and a syllable of Korean the class #Hangul.

```smalltalk
UnicodeChineseJapaneseWordContext automaton classAt: 16r4EAC. ""Ideographic WordLike""
UnicodeDictionaryWordContext automaton classAt: 16r4EAC. ""Other WordLike""
```
"
Class {
	#name : 'UnicodeChineseJapaneseAutomaton',
	#superclass : 'UnicodeBreakAutomaton',
	#category : 'UnicodeSegmentation-ChineseJapanese',
	#package : 'UnicodeSegmentation-ChineseJapanese'
}

{ #category : 'building' }
UnicodeChineseJapaneseAutomaton >> classNumbersFor: aContextClass [

	| numbers property first |
	numbers := super classNumbersFor: aContextClass.
	property := UnicodeChineseJapaneseCharacters default property.
	first := 0.
	property lastCodePointsDo: [ :last |
			| kind known |
			kind := property at: last.
			(#( Ideographic Hangul ) includes: kind) ifTrue: [
					known := Dictionary new.
					first + 1 to: last + 1 do: [ :index |
							numbers
								at: index
								put: (known at: (numbers at: index) ifAbsentPut: [ self numberOfClass: (classes at: (numbers at: index)) named: kind ]) ] ].
			first := last + 1 ].
	^ numbers
]

{ #category : 'building' }
UnicodeChineseJapaneseAutomaton >> numberOfClass: aClass named: aSymbol [
	"Answer the number of the class with this name and the traits of aClass."

	| class number |
	(aClass is: aSymbol) ifTrue: [ ^ classes indexOf: aClass ].
	class := UnicodeBreakClass named: aSymbol traits: aClass traits.
	number := classes indexOf: class.
	number > 0 ifTrue: [ ^ number ].
	classes := classes copyWith: class.
	^ classes size
]
