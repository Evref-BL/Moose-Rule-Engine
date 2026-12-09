Class {
	#name : 'RuleMockFailingFix',
	#superclass : 'MRERule',
	#category : 'MooseRuleEngine-Tests',
	#package : 'MooseRuleEngine-Tests'
}

{ #category : 'running' }
RuleMockFailingFix >> fix: violation [
	"A fix that does not find what the violation points at"

	^ { #(  ) first }
]
