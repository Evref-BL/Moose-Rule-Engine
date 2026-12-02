Class {
	#name : 'MooseRuleEngine',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'files',
		'helpers',
		'model',
		'presets'
	],
	#category : 'MooseRuleEngine',
	#package : 'MooseRuleEngine'
}

{ #category : 'adding' }
MooseRuleEngine >> addHelper: helper [

	helpers add: helper
]

{ #category : 'adding' }
MooseRuleEngine >> addPreset: preset [

	presets add: preset
]

{ #category : 'as yet unclassified' }
MooseRuleEngine >> detect [

	| violations allRules allRulesClasses |
	allRulesClasses := MRERulePresetResolver new
		                   resolveWithPresets: presets
		                   andRules: rules.
	allRules := allRulesClasses collect: [ :ruleClass |
			            | rule |
			            rule := ruleClass new.
			            rule helpers: helpers ].

	violations := allRules collect: [ :rule |
			              (files select: [ :file | rule appliesToFile: file ])
				              collect: [ :file | rule analyse: file ] ].

	^ violations flattened
]

{ #category : 'as yet unclassified' }
MooseRuleEngine >> detectAndFix [

	| violations |
	violations := self detect.

	^ self fix: violations
]

{ #category : 'accessing' }
MooseRuleEngine >> files [

	^ files
]

{ #category : 'accessing' }
MooseRuleEngine >> files: anObject [

	files := anObject
]

{ #category : 'fix - static' }
MooseRuleEngine >> fix: violations [
	"A fix that fails costs the fixes of its violation, not the run: its remediation keeps the violation and the error, without fixes"

	^ violations collect: [ :violation |
			  | remediation |
			  remediation := MRERemediation new violation: violation.
			  [ remediation fixes: (violation rule fix: violation) ]
				  on: Error
				  do: [ :error | remediation fixError: error ].
			  remediation ]
]

{ #category : 'accessing' }
MooseRuleEngine >> helpers [

	^ helpers
]

{ #category : 'initialization' }
MooseRuleEngine >> initialize [

	super initialize.
	rules := OrderedCollection new.
	presets := OrderedCollection new.
	files := OrderedCollection new.
	helpers := OrderedCollection new
]

{ #category : 'accessing' }
MooseRuleEngine >> model [

	^ model
]

{ #category : 'accessing' }
MooseRuleEngine >> model: aModel [

	model := aModel
]

{ #category : 'accessing' }
MooseRuleEngine >> presets [

	^ presets
]

{ #category : 'accessing' }
MooseRuleEngine >> rules [

	^ rules
]

{ #category : 'accessing' }
MooseRuleEngine >> rules: anObject [

	rules := anObject
]

{ #category : 'initialization' }
MooseRuleEngine >> setFiles: mreFiles [

	files := mreFiles
]

{ #category : 'initialization' }
MooseRuleEngine >> setHelpers: mreHelpers [

	helpers := helpers removeAll.
	mreHelpers do: [ :helper | self addHelper: helper ]
]

{ #category : 'initialization' }
MooseRuleEngine >> setModel: mooseModel [

	model := mooseModel
]

{ #category : 'initialization' }
MooseRuleEngine >> setPresets: presetClasses [

	presets := presetClasses
]

{ #category : 'initialization' }
MooseRuleEngine >> setRules: mreRules [

	rules := mreRules
]
