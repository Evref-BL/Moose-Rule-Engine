"
A MRESonarqubeHelperTest is a test class for testing the behavior of MRESonarqubeHelper
"
Class {
	#name : 'MRESonarqubeHelperTest',
	#superclass : 'TestCase',
	#instVars : [
		'textRange'
	],
	#category : 'MooseRuleEngine-Tests',
	#package : 'MooseRuleEngine-Tests'
}

{ #category : 'running' }
MRESonarqubeHelperTest >> helperReturning: issues [

	| sonarqubeApi |
	sonarqubeApi := SonarAPIMock new.
	(sonarqubeApi issues stub searchWithParams: Any) willReturn: issues.
	^ MRESonarqubeHelper new
		  sonarqubeApi: sonarqubeApi;
		  projectKey: 'projectKey';
		  mergeRequestId: 1;
		  type: 'mergeRequest';
		  yourself
]

{ #category : 'running' }
MRESonarqubeHelperTest >> issueAtLine: line hash: hash [
	"SonarQube's hash of a line is the MD5 of the line without its whitespace"

	^ {
		  (#rule -> 'typescript:S2933').
		  (#status -> 'OPEN').
		  (#line -> line).
		  (#hash -> hash).
		  (#textRange -> {
			   (#startLine -> line).
			   (#endLine -> line).
			   (#startOffset -> 2).
			   (#endOffset -> 6) } asDictionary).
		  (#flows -> {  }).
		  (#message -> 'Make name readonly') } asDictionary
]

{ #category : 'running' }
MRESonarqubeHelperTest >> setUp [

	super setUp.

	textRange := {
		             (#startLine -> 1).
		             (#startOffset -> 0).
		             (#endLine -> 1).
		             (#endOffset -> 10) } asDictionary
]

{ #category : 'tests' }
MRESonarqubeHelperTest >> testAllViolationsOfInFileUsingRuleId [

	| mergeRequestId rule file ruleId helper violations projectKey sonarqubeApi issue1 issue2 params expectedEntity |
	mergeRequestId := 1.
	rule := MRERule new.
	file := MREFile new
		        path: 'test.ts';
		        content: 'class Java {}'.
	ruleId := 'java:1111'.
	projectKey := 'projectKey'.

	sonarqubeApi := SonarAPIMock new.

	issue1 := {
		          (#textRange -> textRange).
		          (#status -> 'OPEN').
		          (#flows -> {  }).

		          (#message -> 'message') } asDictionary.




	issue2 := {
		          (#textRange -> textRange).
		          (#status -> 'CLOSE').
		          (#flows -> {  }).

		          (#message -> 'message') } asDictionary.

	params := {
		          (#componentKeys -> (projectKey , ':' , file path)).
		          (#rules -> ruleId) } asDictionary.

	(sonarqubeApi issues stub searchWithParams: params) willReturn: {
			issue1.
			issue2 }.

	helper := MRESonarqubeHelper new
		          mergeRequestId: 1;
		          type: 'all';
		          projectKey: projectKey;
		          sonarqubeApi: sonarqubeApi.

	violations := helper
		              allViolationsOf: rule
		              inFile: file
		              usingRuleId: ruleId.

	self assert: violations size equals: 1.
	self assert: violations first rule name equals: rule name.

	expectedEntity := helper
		                  parseTextRangeIntoEntity: textRange
		                  ofFile: file.

	violations first entities do: [ :entity |
			self assert: entity file equals: expectedEntity file.
			self assert: entity startPos equals: expectedEntity startPos.
			self assert: entity endPos equals: expectedEntity endPos.
			self assert: entity model equals: expectedEntity model ]
]

{ #category : 'tests' }
MRESonarqubeHelperTest >> testAllViolationsOfInFileUsingRuleIdWithFilePath [

	| mergeRequestId rule file ruleId helper violations projectKey sonarqubeApi issue1 issue2 params expectedEntity path paramPath |
	mergeRequestId := 1.
	rule := MRERule new.
	file := MREFile new
		        path: 'test/test.ts';
		        content: 'class Java {}'.
	ruleId := 'java:1111'.
	projectKey := 'projectKey'.
	path := 'test'.

	sonarqubeApi := SonarAPIMock new.

	issue1 := {
		          (#textRange -> textRange).
		          (#status -> 'OPEN').
		          (#flows -> {  }).

		          (#message -> 'message') } asDictionary.




	issue2 := {
		          (#textRange -> textRange).
		          (#status -> 'CLOSE').
		          (#flows -> {  }).

		          (#message -> 'message') } asDictionary.

	paramPath := file path removePrefix: path , '/'.
	params := {
		          (#componentKeys -> (projectKey , ':' , paramPath)).
		          (#rules -> ruleId) } asDictionary.

	(sonarqubeApi issues stub searchWithParams: params) willReturn: {
			issue1.
			issue2 }.


	helper := MRESonarqubeHelper new
		          mergeRequestId: 1;
		          type: 'all';
		          projectKey: projectKey;
		          sonarqubeApi: sonarqubeApi;
		          sourcePath: path.

	violations := helper
		              allViolationsOf: rule
		              inFile: file
		              usingRuleId: ruleId.

	self assert: violations size equals: 1.
	self assert: violations first rule name equals: rule name.

	expectedEntity := helper
		                  parseTextRangeIntoEntity: textRange
		                  ofFile: file.

	violations first entities do: [ :entity |
			self assert: entity file equals: expectedEntity file.
			self assert: entity startPos equals: expectedEntity startPos.
			self assert: entity endPos equals: expectedEntity endPos.
			self assert: entity model equals: expectedEntity model ]
]

{ #category : 'tests' }
MRESonarqubeHelperTest >> testKeepsTheIssuesWhoseLineIsUnchanged [

	| helper |
	helper := self helperReturning:
		          { (self
			           issueAtLine: 2
			           hash: '6b81bb63a44e2d987b4977b4003853e5') }.

	self
		assert: (helper
				 violationsOf: MRERule new
				 inFile: self userFile
				 usingRuleId: 'typescript:S2933') size
		equals: 1
]

{ #category : 'tests' }
MRESonarqubeHelperTest >> testParseIssueIntoViolationOfRuleInFile [

	| issue sonarHelper violation rule location1 location2 fileContent file expectedEntity message |
	rule := MRERule new.
	message := 'message'.

	fileContent := 'class Java {}'.
	file := MREFile new
		        path: 'test.java';
		        content: fileContent.

	location1 := { (#textRange -> textRange) } asDictionary.
	location2 := { (#textRange -> textRange) } asDictionary.

	issue := {
		         (#textRange -> textRange).

		         (#flows -> {
			          { (#locations -> { location1 }) } asDictionary.
			          { (#locations -> { location2 }) } asDictionary }).
		         (#message -> message) } asDictionary.

	sonarHelper := MRESonarqubeHelper new.

	violation := sonarHelper
		             parseIssueIntoViolation: issue
		             ofRule: rule
		             inFile: file.

	self assert: violation rule description equals: message.

	expectedEntity := sonarHelper
		                  parseTextRangeIntoEntity: textRange
		                  ofFile: file.

	violation entities do: [ :entity |
			self assert: entity file equals: expectedEntity file.
			self assert: entity startPos equals: expectedEntity startPos.
			self assert: entity endPos equals: expectedEntity endPos.
			self assert: entity model equals: expectedEntity model ]
]

{ #category : 'tests' }
MRESonarqubeHelperTest >> testParseTextRangeIntoEntityOfFile [

	| sonarqubeHelper file entity fileContent textRangeClass |
	sonarqubeHelper := MRESonarqubeHelper new.

	fileContent := 'class Java {}'.
	file := MREFile new
		        path: 'test.java';
		        content: fileContent.

	textRangeClass := {
		                  (#startLine -> 1).
		                  (#startOffset -> 0).
		                  (#endLine -> 1).
		                  (#endOffset -> fileContent size) } asDictionary.

	entity := sonarqubeHelper
		          parseTextRangeIntoEntity: textRangeClass
		          ofFile: file.

	self assert: entity file equals: file.
	self
		assert: entity startPos
		equals: (textRangeClass at: #startOffset) + 1.
	self assert: entity endPos equals: (textRangeClass at: #endOffset)
]

{ #category : 'tests' }
MRESonarqubeHelperTest >> testSkipsTheIssuesWhoseLineChangedOrIsGone [
	"The issues of an analysis older than the code"

	| changed gone helper file rule violations notifications |
	changed := self
		           issueAtLine: 2
		           hash: 'f293113fec560f9a3d4b8cdbbf6dc2f1'.
	gone := self issueAtLine: 40 hash: '6b81bb63a44e2d987b4977b4003853e5'.
	helper := self helperReturning: {
			          changed.
			          gone }.
	file := self userFile.
	rule := MRERule new.
	notifications := OrderedCollection new.

	violations := [
	              helper
		              violationsOf: rule
		              inFile: file
		              usingRuleId: 'typescript:S2933' ]
		              on: MREOutdatedSonarqubeIssue
		              do: [ :notification |
				              notifications add: notification.
				              notification resume ].

	self assert: violations isEmpty.
	self
		assert: (notifications
				 collect: [ :notification | notification issue ]
				 as: Array)
		equals: {
				changed.
				gone }.
	self assert: notifications first file identicalTo: file.
	self assert: notifications first rule identicalTo: rule.
	self
		assert: notifications first messageText
		equals:
		'SonarQube analysis is out of date: issue typescript:S2933 skipped at user.ts:2, the line changed since the analysis'
]

{ #category : 'tests' }
MRESonarqubeHelperTest >> testViolationsInMergeRequestOfInFileUsingRuleId [

	| mergeRequestId rule file ruleId helper violations projectKey sonarqubeApi issue1 issue2 params expectedEntity |
	mergeRequestId := 1.
	rule := MRERule new.
	file := MREFile new
		        path: 'test.ts';
		        content: 'class Java {}'.
	ruleId := 'java:1111'.
	projectKey := 'projectKey'.

	sonarqubeApi := SonarAPIMock new.

	issue1 := {
		          (#textRange -> textRange).
		          (#status -> 'OPEN').
		          (#flows -> {  }).
		          (#message -> 'message') } asDictionary.

	issue2 := {
		          (#textRange -> textRange).
		          (#status -> 'CLOSE').
		          (#flows -> {  }).
		          (#message -> 'message') } asDictionary.

	params := {
		          (#componentKeys -> (projectKey , ':' , file path)).
		          (#pullRequest -> mergeRequestId).
		          (#rules -> ruleId) } asDictionary.

	(sonarqubeApi issues stub searchWithParams: params) willReturn: {
			issue1.
			issue2 }.

	helper := MRESonarqubeHelper new
		          mergeRequestId: 1;
		          type: 'mergeRequest';
		          projectKey: projectKey;
		          sonarqubeApi: sonarqubeApi.

	violations := helper
		              violationsInMergeRequestOf: rule
		              inFile: file
		              usingRuleId: ruleId.

	self assert: violations size equals: 1.
	self assert: violations first rule name equals: rule name.

	expectedEntity := helper
		                  parseTextRangeIntoEntity: textRange
		                  ofFile: file.

	violations first entities do: [ :entity |
			self assert: entity file equals: expectedEntity file.
			self assert: entity startPos equals: expectedEntity startPos.
			self assert: entity endPos equals: expectedEntity endPos.
			self assert: entity model equals: expectedEntity model ]
]

{ #category : 'tests' }
MRESonarqubeHelperTest >> testViolationsOfInFileUsingRuleId [

	| mergeRequestId rule file ruleId helper violations projectKey violation entity |
	mergeRequestId := 1.
	rule := MRERule new.
	file := MREFile new path: 'test.ts'.
	ruleId := 'java:1111'.
	projectKey := 'projectKey'.



	helper := MRESonarqubeHelper new
		          mergeRequestId: 1;
		          type: 'mergeRequest';
		          projectKey: projectKey.

	entity := MREEntity new
		          file: file;
		          startPos: 1;
		          endPos: 5.

	violation := MREViolation new
		             rule: rule;
		             addEntity: entity.

	(helper stub
		 violationsInMergeRequestOf: rule
		 inFile: file
		 usingRuleId: ruleId) willReturn: { violation }.

	violations := helper
		              violationsOf: rule
		              inFile: file
		              usingRuleId: ruleId.

	self assert: violations size equals: 1.
	self assert: violations first rule equals: rule.

	self
		assertCollection: violations first entities
		hasSameElements: { entity }
]

{ #category : 'tests' }
MRESonarqubeHelperTest >> testViolationsOfInFileUsingRuleIdIfAll [

	| mergeRequestId rule file ruleId helper violations projectKey violation entity |
	mergeRequestId := 1.
	rule := MRERule new.
	file := MREFile new path: 'test.ts'.
	ruleId := 'java:1111'.
	projectKey := 'projectKey'.



	helper := MRESonarqubeHelper new
		          mergeRequestId: 1;
		          type: 'all';
		          projectKey: projectKey.

	entity := MREEntity new
		          file: file;
		          startPos: 1;
		          endPos: 5.

	violation := MREViolation new
		             rule: rule;
		             addEntity: entity.

	(helper stub allViolationsOf: rule inFile: file usingRuleId: ruleId)
		willReturn: { violation }.

	violations := helper
		              violationsOf: rule
		              inFile: file
		              usingRuleId: ruleId.

	self assert: violations size equals: 1.
	self assert: violations first rule equals: rule.

	self
		assertCollection: violations first entities
		hasSameElements: { entity }
]

{ #category : 'tests' }
MRESonarqubeHelperTest >> testViolationsOfInFileUsingRuleIdSignalsAnUnknownType [

	| helper |
	helper := MRESonarqubeHelper new type: 'newCode'.

	self
		should: [
				helper
					violationsOf: MRERule new
					inFile: (MREFile new path: 'test.ts')
					usingRuleId: 'typescript:S1128' ]
		raise: Error
		withExceptionDo: [ :error |
				self
					assert: error messageText
					equals:
					'Unknown SonarQube analyse type: ''newCode'' (expected ''all'' or ''mergeRequest'')' ]
]

{ #category : 'running' }
MRESonarqubeHelperTest >> userFile [

	^ MREFile new
		  path: 'user.ts';
		  content: 'export class User {
  name = user.name;
}'
]
