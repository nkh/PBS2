
package PBS2::Depend ;

use strict ;
use warnings ;
use Carp ;

BEGIN
{
require Exporter;
our @ISA = qw(Exporter);
our @EXPORT = qw();
our $VERSION = '0.01';

}

use lib qw(.) ;
use reh ;
use PBS2 ;
use rule ;

#-------------------------------------------------------------------------------------------

sub Depend
{
my (%arguments) = @_ ;

my ($node, $pbs, $pbs_config, $package, $rules_array, $rule_elements) =  @arguments{qw/NODE PBS PBS_CONFIG PACKAGE RULES_ARRAY RULE_ELEMENTS/} ;

return if($node->IsDepended()) ;

my $node_name = $node->GetName() ;
my @dependencies ;

# TODO: sort rules elements in AddRule

RULE:
for my $rule (@{$rules_array})
	{
	my %rule = @{$rule} ;
	
	if($node_name =~ $rule{REGEX})
		{
		my $rule_information = "$rule{DEFINED_AT_FILE}:$rule{DEFINED_AT_LINE}";
		print "** '$node_name'  applying rule '$rule{NAME}' @ $rule_information\n" ;
		
		# sort the rules  by type and run through them once
		my %rule_elements_by_type ;
		for(my $i = 0 ; $i < $#{$rule}; $i += 2)
			{
			my($rule_element_handler_name, $rule_element_handler_argument) = ($rule->[$i], $rule->[$i + 1]) ;
			
			push @{$rule_elements_by_type{$rule_elements->{$rule_element_handler_name}{TYPE}}}, [$rule_element_handler_name, $rule_element_handler_argument] ;
			}
		
		$node = $pbs->GetNode($node_name) ; # node can be aliased by a rule
		my $node_depending_package = $node->GetDependingPackage() ;
		
		for my $rule_element_name_and_argument (@{$rule_elements_by_type{'PRE_RULE_TRIGGERING'}})
			{
			RunRuleElementHandler($pbs, $package, $rule_elements, @{$rule_element_name_and_argument}, $node, \%rule)  or 
				do
					{
					my($rule_element_handler_name, $rule_element_handler_argument) = @{$rule_element_name_and_argument} ;
					print "'$rule_element_handler_name' stopped rule '$rule{NAME}'!\n" ;
					next RULE ;
					}
			}
		
		#$node->MarkAsDepended($package) ;
		
		if(defined  $node_depending_package  && $node_depending_package  ne $package)
			{
			my $rule_information = "$rule{DEFINED_AT_FILE}:$rule{DEFINED_AT_LINE}";
			croak "Error depending: node: '$node_name', package: '$package', rule: '$rule{NAME}' $rule_information, node was depended in package: '$node_depending_package'!\n"
					. $node->GetDump(DISPLAY_OBJECT_TYPE => 0, INDENTATION => "\t") ;
			}
			
		for my $rule_element_type (qw/PRE_NODE_INSERTION RULE_TRIGGERING POST_NODE_INSERTION NORMAL/)
			{
			for my $rule_element_name_and_argument (@{$rule_elements_by_type{$rule_element_type}})
				{
				RunRuleElementHandler($pbs, $package, $rule_elements, @{$rule_element_name_and_argument}, $node, \%rule)  or 
					do
						{
						my($rule_element_handler_name, $rule_element_handler_argument) = @{$rule_element_name_and_argument} ;
						carp "'$rule_element_handler_name' stopped rule '$rule{NAME}'!\n" ;
						next RULE ;
						}
				}
			}
		}
	}

for my $dependency_name (@{$pbs->GetNode($node_name)->GetDependencies()})
	{
	PBS2::Depend::Depend
		(
		PBS           => $pbs,
		PACKAGE       => $package,
		NODE          => $pbs->GetNode($dependency_name),
		RULES_ARRAY   => $rules_array,
		RULE_ELEMENTS => $rule_elements,
		) ;
	}
}

#-------------------------------------------------------------------------------------------

sub RunRuleElementHandler
{
my ($pbs, $package, $rule_elements, $rule_element_handler_name, $rule_element_handler_argument, $node, $rule) = @_ ;
	
my $rule_element_handler = $rule_elements->{$rule_element_handler_name}->{SUB} ;

$rule_element_handler->
	(
	PBS => $pbs,
	PACKAGE => $package,
	RULE_ELEMENTS => $rule_elements,
	RULE_ELEMENT_HANDLER => $rule_elements->{$rule_element_handler_name},
	RULE_ELEMENT_HANDLER_ARGUMENT => $rule_element_handler_argument,
	NODE => $node,
	RULE => $rule,
	RULE_NAME => $rule->{NAME},
	);
}

#-------------------------------------------------------------------------------------------

1 ;
