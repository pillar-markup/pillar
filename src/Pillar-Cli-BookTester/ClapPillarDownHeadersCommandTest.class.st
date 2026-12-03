"
I check `ClapPillarDownHeadersCommand` on a book written in a memory file system: the headers of the files of the book go one level down, a file the book does not use is kept, the report lists the changed files and the headers kept, and a missing main file is an error of the author.
"
Class {
	#name : 'ClapPillarDownHeadersCommandTest',
	#superclass : 'TestCase',
	#instVars : [
		'book',
		'output'
	],
	#category : 'Pillar-Cli-BookTester',
	#package : 'Pillar-Cli-BookTester'
}

{ #category : 'helpers' }
ClapPillarDownHeadersCommandTest >> downHeadersFrom: aFile [

	ClapPillarDownHeadersCommand new downHeadersFrom: aFile on: output
]

{ #category : 'running' }
ClapPillarDownHeadersCommandTest >> setUp [

	super setUp.
	book := FileSystem memory root.
	output := WriteStream on: String new
]

{ #category : 'tests' }
ClapPillarDownHeadersCommandTest >> testChangedFilesAreListed [

	self writeBook.
	self downHeadersFrom: book / 'index.md'.
	self assert: (output contents includesSubstring: 'index.md').
	self assert: (output contents includesSubstring: 'chapter.md').
	self deny: (output contents includesSubstring: 'junk.md')
]

{ #category : 'tests' }
ClapPillarDownHeadersCommandTest >> testCommandIsReachedFromTheCommandLine [

	self
		assert: (ClapPillarCommand commandSpecification activationWith: #( pillar downHeaders 'index.md' )) command class
		equals: ClapPillarDownHeadersCommand
]

{ #category : 'tests' }
ClapPillarDownHeadersCommandTest >> testFileNotUsedByTheBookIsKept [

	self writeBook.
	self downHeadersFrom: book / 'index.md'.
	self assert: (book / 'junk.md') contents equals: '# Junk'
]

{ #category : 'tests' }
ClapPillarDownHeadersCommandTest >> testHeaderInEnvironmentIsListedAsKept [

	self writeFile: 'index.md' lines: #( '<!note' '# In a note' '!>' ).
	self downHeadersFrom: book / 'index.md'.
	self assert: (output contents includesSubstring: 'In a note')
]

{ #category : 'tests' }
ClapPillarDownHeadersCommandTest >> testHeadersOfTheFilesOfTheBookGoDown [

	self writeBook.
	self downHeadersFrom: book / 'index.md'.
	self assert: (book / 'index.md') contents equals: (String lf join: #( '## Book' '<!inputFile|path=chapter.md!>' )).
	self assert: (book / 'chapter.md') contents equals: (String lf join: #( '### Chapter' 'text' ))
]

{ #category : 'tests - errors' }
ClapPillarDownHeadersCommandTest >> testMissingMainFileRaisesError [

	self should: [ self downHeadersFrom: book / 'nosuch.md' ] raise: PRCommandError
]

{ #category : 'helpers' }
ClapPillarDownHeadersCommandTest >> writeBook [
	"A book whose index includes chapter.md; junk.md lies next to them but the book does not use it."

	self writeFile: 'index.md' lines: #( '# Book' '<!inputFile|path=chapter.md!>' ).
	self writeFile: 'chapter.md' lines: #( '## Chapter' 'text' ).
	self writeFile: 'junk.md' lines: #( '# Junk' )
]

{ #category : 'helpers' }
ClapPillarDownHeadersCommandTest >> writeFile: aName lines: lines [

	| file |
	file := book / aName.
	file writeStreamDo: [ :stream | stream nextPutAll: (String lf join: lines) ].
	^ file
]
