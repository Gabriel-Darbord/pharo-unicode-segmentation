Extension { #name : 'UnicodeBreakAutomaton' }

{ #category : '*UnicodeSegmentation-Tests' }
UnicodeBreakAutomaton >> sizeOfTables [
	"In bytes. The contexts, the classes and the lookaheads are some hundreds of small objects more."

	^ blockStarts sizeInMemory + blocks sizeInMemory + transitions sizeInMemory + resets sizeInMemory
]
