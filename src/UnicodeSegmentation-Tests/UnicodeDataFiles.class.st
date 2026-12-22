"
I find the files of the Unicode Character Database that the repository keeps in its `data` directory, for the tests.

```smalltalk
UnicodeDataFiles directory / 'LineBreak.txt'
```

I look in the repositories this package was loaded from, on disk or by Iceberg. When the files are elsewhere, say where the `data` directory is:

```smalltalk
UnicodeDataFiles directory: 'some/path/data/18.0.0' asFileReference
```

I signal an error when I find nothing: a test without its files must not pass.
"
Class {
	#name : 'UnicodeDataFiles',
	#superclass : 'Object',
	#classInstVars : [
		'directory'
	],
	#category : 'UnicodeSegmentation-Tests-Support',
	#package : 'UnicodeSegmentation-Tests',
	#tag : 'Support'
}

{ #category : 'accessing' }
UnicodeDataFiles class >> directory [
	"Answer the directory of the files for the version of UnicodeSegmentationData."

	directory ifNil: [ directory := self findDirectory ].
	^ directory
]

{ #category : 'accessing' }
UnicodeDataFiles class >> directory: aFileReference [

	directory := aFileReference
]

{ #category : 'private' }
UnicodeDataFiles class >> findDirectory [

	| path |
	path := 'data/' , UnicodeSegmentationData unicodeVersion.
	self sourceDirectories do: [ :each |
			{
				each.
				each parent } do: [ :root | (root / path / 'LineBreak.txt') exists ifTrue: [ ^ root / path ] ] ].
	^ self error:
		  ('No repository of this package has the directory {1}. Give it to UnicodeDataFiles class>>directory:.' format: { path })
]

{ #category : 'accessing' }
UnicodeDataFiles class >> repositoryDirectory [
	"The directory of the version is in data, at the root of the repository."

	^ self directory parent parent
]

{ #category : 'private' }
UnicodeDataFiles class >> sourceDirectories [
	"Answer the directories this package may have been loaded from: those of its Monticello repositories, then those of Iceberg."

	| repositories |
	repositories := self package mcWorkingCopy repositoryGroup repositories select: [ :each | each isKindOf: MCDirectoryRepository ].
	^ (repositories collect: [ :each | each directory asFileReference ]) , (IceRepository registry
		   select: [ :each | each location isNotNil and: [ each includesPackageNamed: self package name ] ]
		   thenCollect: [ :each | each location asFileReference ])
]
