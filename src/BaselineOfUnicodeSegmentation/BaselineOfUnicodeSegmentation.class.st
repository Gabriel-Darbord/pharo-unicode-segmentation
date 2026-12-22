"
I load the packages of UnicodeSegmentation. None of them needs another project.

- `Core`: the segmentation, without any method added to a class of Pharo;
- `Extensions`: Core, and some methods on `String` that open it;
- `Generator`: Core, and the reader of the files of the Unicode Character Database that writes the tables of Core;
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
				package: 'UnicodeSegmentation-Extensions' with: [ spec requires: #( 'UnicodeSegmentation' ) ];
				package: 'UnicodeSegmentation-Generator' with: [ spec requires: #( 'UnicodeSegmentation' ) ];
				package: 'UnicodeSegmentation-Tests'
				with: [ spec requires: #( 'UnicodeSegmentation-Extensions' 'UnicodeSegmentation-Generator' ) ].
			spec
				group: 'Core' with: #( 'UnicodeSegmentation' );
				group: 'Extensions' with: #( 'UnicodeSegmentation-Extensions' );
				group: 'Generator' with: #( 'UnicodeSegmentation-Generator' );
				group: 'Tests' with: #( 'UnicodeSegmentation-Tests' );
				group: 'default' with: #( 'Extensions' ) ]
]

{ #category : 'actions' }
BaselineOfUnicodeSegmentation >> resetAutomata [
	"An image that has used an older version keeps the tables made from its rules and its data. Metacello sends this after it loads the package UnicodeSegmentation."

	self class environment at: #UnicodeBreakContext ifPresent: [ :contextClass | contextClass resetAutomata ]
]
