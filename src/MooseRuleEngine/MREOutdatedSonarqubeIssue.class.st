"
I am signaled by MRESonarqubeHelper for each SonarQube issue it skips because its line changed since the analysis. That happens when the SonarQube analysis is older than the code.
I hold the issue (as SonarQube returns it), the file and the rule, so a caller can report the skipped issue. Nobody needs to handle me.
"
Class {
	#name : 'MREOutdatedSonarqubeIssue',
	#superclass : 'Notification',
	#instVars : [
		'issue',
		'file',
		'rule'
	],
	#category : 'MooseRuleEngine',
	#package : 'MooseRuleEngine'
}

{ #category : 'accessing' }
MREOutdatedSonarqubeIssue >> file [

	^ file
]

{ #category : 'accessing' }
MREOutdatedSonarqubeIssue >> file: anObject [

	file := anObject
]

{ #category : 'accessing' }
MREOutdatedSonarqubeIssue >> issue [

	^ issue
]

{ #category : 'accessing' }
MREOutdatedSonarqubeIssue >> issue: anObject [

	issue := anObject
]

{ #category : 'accessing' }
MREOutdatedSonarqubeIssue >> messageText [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'SonarQube analysis is out of date: issue ';
				  nextPutAll: (issue at: #rule);
				  nextPutAll: ' skipped at ';
				  nextPutAll: file path;
				  nextPut: $:;
				  print: (issue at: #line);
				  nextPutAll: ', the line changed since the analysis' ]
]

{ #category : 'accessing' }
MREOutdatedSonarqubeIssue >> rule [

	^ rule
]

{ #category : 'accessing' }
MREOutdatedSonarqubeIssue >> rule: anObject [

	rule := anObject
]
