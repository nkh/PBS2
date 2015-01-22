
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

my $node = $arguments{NODE} ;

return if($node->IsDepended()) ;

my $pbs = $arguments{PBS} ;
my $pbs_config = $pbs->{PBS_CONFIG} ;
my $package = $arguments{PACKAGE} ;
my $rules_array= $arguments{RULES_ARRAY} ;
my $rule_elements = $arguments{RULE_ELEMENTS} ;

my $node_name = $node->GetName() ;

my @dependencies ;

# TODO: sort rules elements in AddRule

RULE:
for my $rule (@{$rules_array})
	{
	my %rule = @{$rule} ;
	
	if($node_name=~ $rule{REGEX})
		{
		my $rule_information = "[$rule{DEFINED_AT_FILE}:$rule{DEFINED_AT_LINE}]";
		print "** Depending '$node_name' with rule '$rule{NAME}' at $rule_information\n" ;
		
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
			
		if(defined  $node_depending_package  && $node_depending_package  ne $package)
			{
			my $rule_information = "[$rule{DEFINED_AT_FILE}:$rule{DEFINED_AT_LINE}]";
			croak "Error: node '$node_name' being depended in package '$package' by rule '$rule{NAME}' $rule_information was also depended in package '$node_depending_package'!\n"
					. $node->GetDump(DISPLAY_OBJECT_TYPE => 0, INDENTATION => "\t") ;
			}
			
		for my $rule_element_type ('RULE_TRIGGERING', 'POST_NODE_INSERTION', 'NORMAL')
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

my $result = $rule_element_handler->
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

return($result) ;
}

#-------------------------------------------------------------------------------------------

1 ;
