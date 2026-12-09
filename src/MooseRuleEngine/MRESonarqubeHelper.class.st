Class {
	#name : 'MRESonarqubeHelper',
	#superclass : 'MREHelper',
	#instVars : [
		'projectKey',
		'sonarqubeApi',
		'type',
		'mergeRequestId',
		'sourcePath'
	],
	#category : 'MooseRuleEngine',
	#package : 'MooseRuleEngine'
}

{ #category : 'as yet unclassified' }
MRESonarqubeHelper >> allViolationsOf: rule inFile: file usingRuleId: ruleId [

	| params issues filePath |
	filePath := sourcePath
		            ifNotNil: [ file path removePrefix: sourcePath , '/' ]
		            ifNil: [ file path ].

	params := {
		          (#componentKeys -> (projectKey , ':' , filePath)).
		          (#rules -> ruleId) } asDictionary.

	issues := sonarqubeApi issues searchWithParams: params.
	issues := issues select: [ :issue | (issue at: #status) = 'OPEN' ].
	issues := self rejectOutOfDate: issues ofRule: rule inFile: file.

	^ issues collect: [ :issue |
		  self parseIssueIntoViolation: issue ofRule: rule inFile: file ]
]

{ #category : 'testing' }
MRESonarqubeHelper >> isOutOfDate: issue inFile: file [
	"The issue's line no longer holds the code SonarQube analysed. SonarQube gives each issue the hash of its line: the MD5 of the line without its whitespace. An issue without hash is kept"

	| hash lines lineNumber |
	hash := issue at: #hash ifAbsent: [ ^ false ].
	lines := file content lines.
	lineNumber := issue at: #line.
	^ lineNumber > lines size or: [
			  (MD5 hashMessage:
				   ((lines at: lineNumber) reject: [ :character |
					    character isSeparator ]) utf8Encoded) hex ~= hash ]
]

{ #category : 'accessing' }
MRESonarqubeHelper >> mergeRequestId: anObject [

	mergeRequestId := anObject
]

{ #category : 'accessing' }
MRESonarqubeHelper >> name [

	^ 'sonarqube'
]

{ #category : 'parsing' }
MRESonarqubeHelper >> parseIssueIntoViolation: issue ofRule: rule inFile: file [

	| textRange violation flows |
	textRange := issue at: #textRange.

	violation := MREViolation new rule: rule class new.
	violation addEntity:
		(self parseTextRangeIntoEntity: textRange ofFile: file).

	flows := issue at: #flows.
	flows ifNotEmpty: [
			flows do: [ :flow |
					| location |
					location := (flow at: #locations) first.
					textRange := location at: #textRange.
					violation addEntity:
						(self parseTextRangeIntoEntity: textRange ofFile: file) ] ].

	violation rule description: (issue at: #message).

	^ violation
]

{ #category : 'parsing' }
MRESonarqubeHelper >> parseTextRangeIntoEntity: textRange ofFile: file [

	| indexesStartLine indexesEndLine entityStartPos entityEndPos |
	indexesStartLine := file content indexesOfLine:
		                    (textRange at: #startLine).
	indexesEndLine := file content indexesOfLine:
		                  (textRange at: #endLine).

	entityStartPos := (indexesStartLine at: #start)
	                  + (textRange at: #startOffset).
	entityEndPos := (indexesEndLine at: #start)
	                + (textRange at: #endOffset) - 1.


	^ MREEntity new
		  file: file;
		  startPos: entityStartPos;
		  endPos: entityEndPos
]

{ #category : 'accessing' }
MRESonarqubeHelper >> projectKey: anObject [

	projectKey := anObject
]

{ #category : 'filtering' }
MRESonarqubeHelper >> rejectOutOfDate: issues ofRule: rule inFile: file [
	"Leave out each issue whose line changed since the analysis, which happens when the analysis is older than the code. Say so in the Transcript and with a MREOutdatedSonarqubeIssue"

	| outOfDate |
	outOfDate := issues select: [ :issue |
		             self isOutOfDate: issue inFile: file ].
	outOfDate do: [ :issue |
			| notification |
			notification := MREOutdatedSonarqubeIssue new
				                issue: issue;
				                file: file;
				                rule: rule;
				                yourself.
			Transcript
				show: notification messageText;
				cr.
			notification signal ].
	^ issues reject: [ :issue | outOfDate includes: issue ]
]

{ #category : 'accessing' }
MRESonarqubeHelper >> sonarqubeApi: anObject [

	sonarqubeApi := anObject
]

{ #category : 'accessing' }
MRESonarqubeHelper >> sourcePath: anObject [

	sourcePath := anObject
]

{ #category : 'accessing' }
MRESonarqubeHelper >> type: anObject [

	type := anObject
]

{ #category : 'as yet unclassified' }
MRESonarqubeHelper >> violationsInMergeRequestOf: rule inFile: file usingRuleId: ruleId [

	| params issues |
	params := {
		          (#componentKeys -> (projectKey , ':' , file path)).
		          (#pullRequest -> mergeRequestId).
		          (#rules -> ruleId) } asDictionary.

	issues := sonarqubeApi issues searchWithParams: params.

	issues := issues select: [ :issue | (issue at: #status) = 'OPEN' ].
	issues := self rejectOutOfDate: issues ofRule: rule inFile: file.

	^ issues collect: [ :issue |
		  self parseIssueIntoViolation: issue ofRule: rule inFile: file ]
]

{ #category : 'as yet unclassified' }
MRESonarqubeHelper >> violationsOf: rule inFile: file usingRuleId: ruleId [

	type = 'mergeRequest' ifTrue: [
			^ self
				  violationsInMergeRequestOf: rule
				  inFile: file
				  usingRuleId: ruleId ].

	type = 'all' ifTrue: [
		^ self allViolationsOf: rule inFile: file usingRuleId: ruleId ].

	self error:
		('Unknown SonarQube analyse type: {1} (expected ''all'' or ''mergeRequest'')'
			 format: { type printString })
]
