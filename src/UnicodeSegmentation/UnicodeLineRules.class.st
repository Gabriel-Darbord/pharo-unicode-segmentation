"
I am the rules for line breaks in one locale and one style, as ICU 79.1 has them. `UnicodeLines` takes me, and one instance can serve many texts.

```smalltalk
| rules |
rules := UnicodeLineRules locale: 'ja-JP' style: #loose.
rules name. ""#line_loose_cj""
rules foundLocale. ""'ja'""
(UnicodeLines on: 'やっぱり' rules: rules) asArray. ""#('や' 'っ' 'ぱ' 'り')""
```

The locale is a language tag, such as `ja` or `zh-Hant-TW`. I also take the form of ICU, `zh_Hant_TW`. When ICU has no rules for the whole tag, I drop its last part and look again. The last answer is the locale `root`, whose rules are those of UAX #14 when no style is asked for. `foundLocale` says where I found the rules.

The style is #strict, #normal, #loose, or #default for what ICU takes when nobody asks for a style. This is not the same in each locale:

```smalltalk
(UnicodeLineRules locale: 'ja') name. ""#line_normal""
(UnicodeLineRules locale: 'zh') name. ""#line_cj""
(UnicodeLineRules locale: 'fr') name. ""#line""
```

A tag can also have the style in it, as BCP 47 says: `ja-u-lb-strict`. I never look at the locale of the image or of the computer.
"
Class {
	#name : 'UnicodeLineRules',
	#superclass : 'Object',
	#instVars : [
		'locale',
		'style',
		'foundLocale',
		'contextClass'
	],
	#category : 'UnicodeSegmentation-Rules',
	#package : 'UnicodeSegmentation',
	#tag : 'Rules'
}

{ #category : 'instance creation' }
UnicodeLineRules class >> default [
	"Answer the rules of UAX #14, without a tailoring."

	^ self locale: 'root'
]

{ #category : 'instance creation' }
UnicodeLineRules class >> locale: aLanguageTag [
	"Answer the rules of the style that the tag asks for, as ja-u-lb-loose does, or else those that ICU takes without a style. As ICU does, I ignore a style in the tag that does not exist."

	| style |
	style := self styleInTag: aLanguageTag.
	^ self locale: aLanguageTag style: ((self styles includes: style)
			   ifTrue: [ style ]
			   ifFalse: [ #default ])
]

{ #category : 'instance creation' }
UnicodeLineRules class >> locale: aLanguageTag style: aSymbol [
	"aSymbol is one of my styles. It wins over a style in the tag."

	^ self new setLocale: aLanguageTag style: aSymbol
]

{ #category : 'private' }
UnicodeLineRules class >> partsOf: aLanguageTag [
	"Answer the parts of a tag in lowercase. ICU puts _ between them, and BCP 47 puts -."

	| parts |
	parts := (aLanguageTag asLowercase copyReplaceAll: '_' with: '-') splitOn: $-.
	(parts allSatisfy: [ :each |
		 each isNotEmpty and: [ each allSatisfy: [ :character | character isAlphaNumeric and: [ character codePoint < 128 ] ] ] ])
		ifFalse: [ ^ self error: 'Not a language tag: ' , aLanguageTag ].
	^ parts
]

{ #category : 'private' }
UnicodeLineRules class >> styleInTag: aLanguageTag [
	"Answer the value of the key lb in the extension u of BCP 47, or nil. An extension ends where the next part of one letter begins. What comes after x is private."

	| extension |
	extension := nil.
	(self partsOf: aLanguageTag) overlappingPairsDo: [ :part :next |
			part = 'x' ifTrue: [ ^ nil ].
			part size = 1 ifTrue: [ extension := part ].
			(extension = 'u' and: [ part = 'lb' ]) ifTrue: [ ^ next asSymbol ] ].
	^ nil
]

{ #category : 'accessing' }
UnicodeLineRules class >> styles [

	^ #( default strict normal loose )
]

{ #category : 'accessing' }
UnicodeLineRules >> automaton [
	"Answer the tables made from my rules. All the instances with the same rules share them."

	^ contextClass automaton
]

{ #category : 'accessing' }
UnicodeLineRules >> contextClass [
	"Answer the subclass of UnicodeBreakContext that has my rules."

	^ contextClass
]

{ #category : 'private' }
UnicodeLineRules >> contextClassFor: rulesName [

	^ UnicodeLineContext withAllSubclasses detect: [ :each | each isAbstract not and: [ each rulesName == rulesName ] ]
]

{ #category : 'private' }
UnicodeLineRules >> findLocaleIn: names [
	"Drop the last part of the locale until one of the names is left."

	| parts |
	parts := (self class partsOf: locale) asOrderedCollection.
	parts at: 1 put: (self shortLanguage: parts first).
	[ parts isEmpty ] whileFalse: [
			| candidate |
			candidate := '_' join: parts.
			names detect: [ :each | each asLowercase = candidate ] ifFound: [ :found | ^ found ].
			parts removeLast ].
	^ 'root'
]

{ #category : 'accessing' }
UnicodeLineRules >> foundLocale [
	"Answer the locale of ICU that gave the rules: the one asked for, a shorter one, or root."

	^ foundLocale
]

{ #category : 'accessing' }
UnicodeLineRules >> locale [
	"Answer the locale as it was asked for."

	^ locale
]

{ #category : 'accessing' }
UnicodeLineRules >> name [
	"Answer the name that ICU gives to these rules."

	^ contextClass rulesName
]

{ #category : 'printing' }
UnicodeLineRules >> printOn: aStream [

	super printOn: aStream.
	aStream nextPutAll: (' ({1}, {2}: {3} of {4})' format: {
				 locale.
				 style.
				 self name.
				 foundLocale })
]

{ #category : 'initialization' }
UnicodeLineRules >> setLocale: aLanguageTag style: aSymbol [

	| locales |
	(self class styles includes: aSymbol) ifFalse: [
			^ self error: ('Not a style of line breaks: {1}. Use one of {2}.' format: {
						   aSymbol.
						   self class styles }) ].
	locale := aLanguageTag.
	style := aSymbol.
	locales := UnicodeLineRulesData locales.
	foundLocale := self findLocaleIn: locales keys.
	contextClass := self contextClassFor: ((locales at: foundLocale) at: style)
]

{ #category : 'private' }
UnicodeLineRules >> shortLanguage: aString [
	"ICU also takes the codes of three letters of ISO 639-2."

	^ Dictionary new
		  at: 'jpn' put: 'ja';
		  at: 'kor' put: 'ko';
		  at: 'zho' put: 'zh';
		  at: aString ifAbsent: [ aString ]
]

{ #category : 'accessing' }
UnicodeLineRules >> style [
	"Answer the style as it was asked for."

	^ style
]
