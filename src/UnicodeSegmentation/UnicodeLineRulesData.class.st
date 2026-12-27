"
I hold what the line rules of ICU 79.1 change for a locale and a style: which rules a locale has, and which characters have another class in these rules.

ICU has a file for each set of rules. `line` has the rules of UAX #14, and the others change it. I name the rules and the classes as these files do.

```smalltalk
(UnicodeLineRulesData locales at: 'ja') at: #loose. ""#line_loose_cj""
(UnicodeLineRulesData classNamesIn: #line_cj) at: 16r201C. ""#OP""
(UnicodeLineRulesData classNamesIn: #line) size. ""0""
```

`UnicodeLineRulesGenerator`, in the package UnicodeSegmentation-Generator, writes my methods `localeTable` and `classTable` from the files in `data/icu-79.1` and from the Unicode Character Database. The rules that ICU changes are not data: they are in the subclasses of `UnicodeTailoredLineContext`.

The files of ICU are © 2016 and later Unicode, Inc. and others, and © 2002-2016 International Business Machines Corporation and others. They are under the Unicode License V3: see `data/icu-79.1/LICENSE.txt`.
"
Class {
	#name : 'UnicodeLineRulesData',
	#superclass : 'Object',
	#category : 'UnicodeSegmentation-Data',
	#package : 'UnicodeSegmentation',
	#tag : 'Data'
}

{ #category : 'accessing' }
UnicodeLineRulesData class >> classNamesIn: rulesName [
	"Answer the class of each character that these rules treat in another way than `line` does, by code point."

	| names |
	names := Dictionary new.
	(Dictionary newFromPairs: self classTable) at: rulesName ifPresent: [ :classes |
			classes pairsDo: [ :className :runs |
				runs pairsDo: [ :first :last | first to: last do: [ :codePoint | names at: codePoint put: className ] ] ] ].
	^ names
]

{ #category : 'generated data' }
UnicodeLineRulesData class >> classTable [
	"UnicodeLineRulesGenerator writes this method from files of ICU, © Unicode, Inc. and others, under the Unicode License V3: see data/icu-79.1/LICENSE.txt."

	^ #(
		line_cj #( CL #( 16r201D 16r201D ) OP #( 16r201C 16r201C ) )
		line_loose #( ID #( 16r3041 16r3041 16r3043 16r3043 16r3045 16r3045 16r3047 16r3047 16r3049 16r3049 16r3063 16r3063 16r3083 16r3083 16r3085 16r3085 16r3087 16r3087 16r308E 16r308E 16r3095 16r3096 16r30A1 16r30A1 16r30A3 16r30A3 16r30A5 16r30A5 16r30A7 16r30A7 16r30A9 16r30A9 16r30C3 16r30C3 16r30E3 16r30E3 16r30E5 16r30E5 16r30E7 16r30E7 16r30EE 16r30EE 16r30F5 16r30F6 16r30FC 16r30FC 16r31F0 16r31FF 16rFF67 16rFF70 16r1B132 16r1B132 16r1B150 16r1B152 16r1B155 16r1B155 16r1B164 16r1B168 ) NSX #( 16r3005 16r3005 16r303B 16r303B 16r309D 16r309E 16r30FD 16r30FE ) )
		line_loose_cj #( CL #( 16r201D 16r201D ) EXX #( 16rFF01 16rFF01 16rFF1F 16rFF1F ) ID #( 16r3041 16r3041 16r3043 16r3043 16r3045 16r3045 16r3047 16r3047 16r3049 16r3049 16r3063 16r3063 16r3083 16r3083 16r3085 16r3085 16r3087 16r3087 16r308E 16r308E 16r3095 16r3096 16r30A1 16r30A1 16r30A3 16r30A3 16r30A5 16r30A5 16r30A7 16r30A7 16r30A9 16r30A9 16r30C3 16r30C3 16r30E3 16r30E3 16r30E5 16r30E5 16r30E7 16r30E7 16r30EE 16r30EE 16r30F5 16r30F6 16r30FC 16r30FC 16r31F0 16r31FF 16rFF67 16rFF70 16r1B132 16r1B132 16r1B150 16r1B152 16r1B155 16r1B155 16r1B164 16r1B168 ) NSX #( 16r203C 16r203C 16r2047 16r2049 16r3005 16r3005 16r301C 16r301C 16r303B 16r303B 16r309D 16r309E 16r30A0 16r30A0 16r30FB 16r30FB 16r30FD 16r30FE 16rFF1A 16rFF1B 16rFF65 16rFF65 ) OP #( 16r201C 16r201C ) POX #( 16rB0 16rB0 16r2030 16r2030 16r2032 16r2033 16r2035 16r2035 16r2103 16r2103 16r2109 16r2109 16rFE6A 16rFE6A 16rFF05 16rFF05 16rFFE0 16rFFE0 ) PRX #( 16rA4 16rA4 16rB1 16rB1 16r20AC 16r20AC 16r2116 16r2116 16rFE69 16rFE69 16rFF04 16rFF04 16rFFE1 16rFFE1 16rFFE5 16rFFE6 ) )
		line_normal #( ID #( 16r3041 16r3041 16r3043 16r3043 16r3045 16r3045 16r3047 16r3047 16r3049 16r3049 16r3063 16r3063 16r3083 16r3083 16r3085 16r3085 16r3087 16r3087 16r308E 16r308E 16r3095 16r3096 16r30A1 16r30A1 16r30A3 16r30A3 16r30A5 16r30A5 16r30A7 16r30A7 16r30A9 16r30A9 16r30C3 16r30C3 16r30E3 16r30E3 16r30E5 16r30E5 16r30E7 16r30E7 16r30EE 16r30EE 16r30F5 16r30F6 16r30FC 16r30FC 16r31F0 16r31FF 16rFF67 16rFF70 16r1B132 16r1B132 16r1B150 16r1B152 16r1B155 16r1B155 16r1B164 16r1B168 ) )
		line_normal_cj #( CL #( 16r201D 16r201D ) ID #( 16r3041 16r3041 16r3043 16r3043 16r3045 16r3045 16r3047 16r3047 16r3049 16r3049 16r3063 16r3063 16r3083 16r3083 16r3085 16r3085 16r3087 16r3087 16r308E 16r308E 16r3095 16r3096 16r30A1 16r30A1 16r30A3 16r30A3 16r30A5 16r30A5 16r30A7 16r30A7 16r30A9 16r30A9 16r30C3 16r30C3 16r30E3 16r30E3 16r30E5 16r30E5 16r30E7 16r30E7 16r30EE 16r30EE 16r30F5 16r30F6 16r30FC 16r30FC 16r31F0 16r31FF 16rFF67 16rFF70 16r1B132 16r1B132 16r1B150 16r1B152 16r1B155 16r1B155 16r1B164 16r1B168 ) NSX #( 16r301C 16r301C 16r30A0 16r30A0 ) OP #( 16r201C 16r201C ) ) )
]

{ #category : 'generated data' }
UnicodeLineRulesData class >> icuVersion [
	"UnicodeLineRulesGenerator writes this method from files of ICU, © Unicode, Inc. and others, under the Unicode License V3: see data/icu-79.1/LICENSE.txt."

	^ '79.1'
]

{ #category : 'generated data' }
UnicodeLineRulesData class >> localeTable [
	"UnicodeLineRulesGenerator writes this method from files of ICU, © Unicode, Inc. and others, under the Unicode License V3: see data/icu-79.1/LICENSE.txt."

	^ #(
		ja #( default line_normal loose line_loose_cj normal line_normal_cj strict line_cj )
		ko #( default line_normal loose line_loose_cj normal line_normal_cj strict line_cj )
		root #( default line loose line_loose normal line_normal strict line )
		zh #( default line_cj loose line_loose_cj normal line_normal_cj strict line_cj )
		zh_Hant #( default line_cj loose line_loose_cj normal line_normal_cj strict line_cj ) )
]

{ #category : 'accessing' }
UnicodeLineRulesData class >> locales [
	"Answer the locales that have rules of their own in ICU, by name. Each one is a dictionary with the name of the rules for each style."

	| locales |
	locales := Dictionary new.
	self localeTable pairsDo: [ :locale :styles | locales at: locale asString put: (Dictionary newFromPairs: styles) ].
	^ locales
]
