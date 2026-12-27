"
I load the packages of UnicodeSegmentation. None of them needs another project.

- `Core`: the segmentation, without any method added to a class of Pharo;
- `Extensions`: Core, and some methods on `String` that open it;
- `Normalization`: the four normalization forms of Unicode, alone, without Core;
- `Thai`, `Lao`, `Khmer`, `Burmese`: Core, the segmentation with dictionaries, and the dictionary of the language;
- `ChineseJapanese`: the same for Chinese and Japanese, which share one dictionary, and Normalization;
- `Dictionaries`: Thai, Lao and Khmer;
- `Generator`: Core, and the reader of the files of the Unicode Character Database that writes the tables of Core;
- `NormalizationGenerator`: Normalization, and the reader of the files that writes its tables;
- `DictionaryGenerator`: Dictionaries, and the reader of the word lists of ICU that writes their tables;
- `ChineseJapaneseGenerator`: ChineseJapanese, and the reader of the files that its tables are made from;
- `Tests`: all of it, and the tests;
- `default`: Extensions.

```smalltalk
Metacello new
	baseline: 'UnicodeSegmentation';
	repository: 'github://Gabriel-Darbord/pharo-unicode-segmentation:main/src';
	load
```

"
Class {
	#name : 'BaselineOfUnicodeSegmentation',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfUnicodeSegmentation',
	#package : 'BaselineOfUnicodeSegmentation'
}

{ #category : 'baselines' }
BaselineOfUnicodeSegmentation >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				package: 'UnicodeSegmentation' with: [ spec postLoadDoIt: #resetAutomata ];
				package: 'UnicodeSegmentation-Normalization' with: [ spec postLoadDoIt: #resetNormalization ];
				package: 'UnicodeSegmentation-NormalizationGenerator' with: [ spec requires: #( 'UnicodeSegmentation-Normalization' ) ];
				package: 'UnicodeSegmentation-Extensions' with: [ spec requires: #( 'UnicodeSegmentation' ) ];
				package: 'UnicodeSegmentation-Generator' with: [ spec requires: #( 'UnicodeSegmentation' ) ];
				package: 'UnicodeSegmentation-Dictionaries' with: [ spec requires: #( 'UnicodeSegmentation' ) ].
			#( 'UnicodeSegmentation-Thai' 'UnicodeSegmentation-Lao' 'UnicodeSegmentation-Khmer' 'UnicodeSegmentation-Burmese' ) do: [
				:language |
					spec package: language with: [
							spec
								requires: #( 'UnicodeSegmentation-Dictionaries' );
								postLoadDoIt: #resetDictionaries ] ].
			spec
				package: 'UnicodeSegmentation-ChineseJapanese' with: [
						spec
							requires: #( 'UnicodeSegmentation-Dictionaries' 'UnicodeSegmentation-Normalization' );
							postLoadDoIt: #resetDictionaries ];
				package: 'UnicodeSegmentation-DictionaryGenerator' with: [ spec requires: #( 'UnicodeSegmentation-Dictionaries' ) ];
				package: 'UnicodeSegmentation-ChineseJapaneseGenerator'
				with: [ spec requires: #( 'UnicodeSegmentation-ChineseJapanese' 'UnicodeSegmentation-DictionaryGenerator'
						   'UnicodeSegmentation-Generator' ) ];
				package: 'UnicodeSegmentation-Tests'
				with: [ spec requires: #( 'UnicodeSegmentation-Extensions' 'UnicodeSegmentation-Generator'
						   'UnicodeSegmentation-NormalizationGenerator' ) ];
				package: 'UnicodeSegmentation-DictionaryTests'
				with: [ spec requires: #( 'UnicodeSegmentation-Tests' 'UnicodeSegmentation-DictionaryGenerator'
						   'UnicodeSegmentation-ChineseJapaneseGenerator' 'Dictionaries' 'Burmese' ) ].
			spec
				group: 'Core' with: #( 'UnicodeSegmentation' );
				group: 'Extensions' with: #( 'UnicodeSegmentation-Extensions' );
				group: 'Normalization' with: #( 'UnicodeSegmentation-Normalization' );
				group: 'Thai' with: #( 'UnicodeSegmentation-Thai' );
				group: 'Lao' with: #( 'UnicodeSegmentation-Lao' );
				group: 'Khmer' with: #( 'UnicodeSegmentation-Khmer' );
				group: 'Burmese' with: #( 'UnicodeSegmentation-Burmese' );
				group: 'ChineseJapanese' with: #( 'UnicodeSegmentation-ChineseJapanese' );
				group: 'Dictionaries' with: #( 'Thai' 'Lao' 'Khmer' );
				group: 'Generator' with: #( 'UnicodeSegmentation-Generator' );
				group: 'NormalizationGenerator' with: #( 'UnicodeSegmentation-NormalizationGenerator' );
				group: 'DictionaryGenerator' with: #( 'UnicodeSegmentation-DictionaryGenerator' 'Dictionaries' );
				group: 'ChineseJapaneseGenerator' with: #( 'UnicodeSegmentation-ChineseJapaneseGenerator' );
				group: 'Tests' with: #( 'UnicodeSegmentation-Tests' 'UnicodeSegmentation-DictionaryTests' );
				group: 'default' with: #( 'Extensions' ) ]
]

{ #category : 'actions' }
BaselineOfUnicodeSegmentation >> resetAutomata [
	"An image that has used an older version keeps the tables made from its rules and its data. Metacello sends this after it loads the package UnicodeSegmentation."

	self class environment at: #UnicodeBreakContext ifPresent: [ :contextClass | contextClass resetAutomata ]
]

{ #category : 'actions' }
BaselineOfUnicodeSegmentation >> resetDictionaries [
	"An image that has used an older version keeps its tables. Metacello sends this after it loads the package of a language."

	self class environment at: #UnicodeDictionary ifPresent: [ :dictionaryClass | dictionaryClass reset ]
]

{ #category : 'actions' }
BaselineOfUnicodeSegmentation >> resetNormalization [
	"An image that has used an older version keeps its tables. Metacello sends this after it loads the package UnicodeSegmentation-Normalization."

	self class environment at: #UnicodeNormalizationForm ifPresent: [ :formClass | formClass reset ]
]
