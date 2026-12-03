"
I am the command `pillar downHeaders [mainFile]`: I move every header of the book one level down (`#` becomes `##`), in the main file (`index.md` by default) and the files it includes. The author runs me once, e.g. to turn a book whose chapters are `#` headers into one whose chapters are `##` headers; I do not change `pillar.conf`.

I find the files with `MicFileCollector`, so files the book does not use are not touched, and I change them with `MicHeaderLevelShifter`, which keeps the rest of the text as written. I print the files I changed, then the headers I could not move (e.g. inside an environment) for the author to move by hand.

## Examples

```
ClapPillarDownHeadersCommand instanceForIndex
```

See `ClapPillarCommand` for how the commands are run and their errors reported.
"
Class {
	#name : 'ClapPillarDownHeadersCommand',
	#superclass : 'ClapPillarCommand',
	#category : 'Pillar-Cli-BookTester-Command',
	#package : 'Pillar-Cli-BookTester',
	#tag : 'Command'
}

{ #category : 'accessing' }
ClapPillarDownHeadersCommand class >> commandName [

	^ 'downHeaders'
]

{ #category : 'command line' }
ClapPillarDownHeadersCommand class >> commandSpecification [

	<commandline>
	^ (ClapCommandSpec id: self commandName asSymbol)
		  commandClass: self;
		  description:
			  'Move every header of the book one level down (# becomes ##), in the main file and the files it includes. The rest of the text is kept as written. Files that the book does not use are not touched.';
		  addPositional: #requestedFile spec: [ :positional |
				  positional
					  description: 'The main file of the book, index.md by default';
					  defaultValue: [ 'index.md' ] ];
		  addHelp;
		  yourself
]

{ #category : 'instances' }
ClapPillarDownHeadersCommand class >> instanceForIndex [

	<sampleInstance>
	^ (ClapPillarCommand commandSpecification activationWith: #( pillar downHeaders 'index.md' )) command
]

{ #category : 'execution' }
ClapPillarDownHeadersCommand >> downHeadersFrom: aMainFile on: aStream [
	"Move the headers of the book whose main file is aMainFile one level down, in aMainFile and the files it includes (found by MicFileCollector, so that files the book does not use are kept), and write on aStream the files changed and the headers kept. Raise a PRCommandError when aMainFile does not exist."

	| collector shifter |
	aMainFile exists ifFalse: [ PRCommandError signal: ('The file {1} does not exist.' format: { aMainFile basename }) ].
	collector := MicFileCollector new.
	collector
		rootDirectory: aMainFile parent;
		visit: (Microdown parseFile: aMainFile).
	shifter := MicHeaderLevelShifter new.
	shifter transformDocuments: collector visitedFiles.
	self report: shifter from: aMainFile parent on: aStream
]

{ #category : 'execution' }
ClapPillarDownHeadersCommand >> execute [

	self outputStreamDo: [ :stream |
		self downHeadersFrom: (FileSystem workingDirectory resolve: self requestedFile asString) on: stream ]
]

{ #category : 'printing' }
ClapPillarDownHeadersCommand >> report: aShifter from: aDirectory on: aStream [
	"Write the files aShifter changed, then the headers it kept because their line is unknown (e.g. inside an environment), for the author to move by hand."

	aShifter changedFiles
		ifEmpty: [
				aStream
					nextPutAll: 'No header to move.';
					lf ]
		ifNotEmpty: [ :files |
				aStream
					nextPutAll: 'Headers moved one level down in:';
					lf.
				files do: [ :each |
						aStream
							nextPutAll: '  ';
							nextPutAll: (each relativeTo: aDirectory) pathString;
							lf ] ].
	aShifter skippedElements ifEmpty: [ ^ self ].
	aStream
		nextPutAll: 'Headers kept as they are, to move by hand:';
		lf.
	aShifter skippedElements do: [ :each |
			aStream
				nextPutAll: '  ';
				nextPutAll: (each fromFile relativeTo: aDirectory) pathString;
				nextPutAll: ': ';
				nextPutAll: (String new: each level withAll: $#);
				space;
				nextPutAll: each header;
				lf ]
]

{ #category : 'accessing' }
ClapPillarDownHeadersCommand >> requestedFile [

	^ self positional: #requestedFile
]
