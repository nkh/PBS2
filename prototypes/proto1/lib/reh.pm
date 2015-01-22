
package PBS2::RulesElements ;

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

#-------------------------------------------------------------------------------------------

my $reh_level = 1 ;

my %valid_reh_types =
	map {$reh_level++; $_, $reh_level}
		qw(
			IGNORE
			PBS
			PRE_RULE_TRIGGERING
			RULE_TRIGGERING
			PRE_NODE_INSERTION
			POST_NODE_INSERTION
			NORMAL
			TRIGGER_CHECK
			PRE_BUILD
			BUILD
			EVALUATE_SHELL_COMMAND
			POST_BUILD
		) ;

#-------------------------------------------------------------------------------------------

sub new
{
#~ use Data::TreeDumper ;
#~ print DumpTree(\@_, 'args') ;

my ($class, %arguments) = @_ ;

return bless
	({
	REGISTERED_RULE_ELEMENTS => {},
	%arguments,
	}, __PACKAGE__) ;
}

#-------------------------------------------------------------------------------------------

#todo: rule element registration should be per package
#todo: handle override
#todo: fix file and line. we get PBS2 as the call is redirected

sub RegisterRuleElement
{
my ($self, $package, %rule_definition) = @_ ;

my (undef, $filename, $line) = caller;

# verify definition
croak "Error: rule element handler missing 'NAME' !\n" unless exists $rule_definition{NAME} ;

my $error_header = "Error: rule element handler '$rule_definition{NAME}'" ;

croak "$error_header missing 'HELP'!\n" unless exists $rule_definition{HELP} ;
croak "$error_header, not much of a 'HELP'!\n" if length($rule_definition{HELP}) < 20 ;

croak "$error_header missing 'TYPE'!\n" unless exists $rule_definition{TYPE} ;
croak "$error_header, invalid type '$rule_definition{TYPE}'!\n" unless exists $valid_reh_types{uc $rule_definition{TYPE}} ;
$rule_definition{TYPE} = uc $rule_definition{TYPE} ;
$rule_definition{TYPE_INDEX} =  $valid_reh_types{$rule_definition{TYPE}} ;

croak "$error_header missing 'SUB'!\n" unless exists $rule_definition{SUB} ;
croak "$error_header missing 'SUB'!\n" unless exists $rule_definition{SUB} ;
croak "$error_header, SUB is node a code reference!\n" unless 'CODE' eq ref  $rule_definition{SUB} ;

if(exists $rule_definition{CHECK})
	{
	croak "$error_header, CHECK is not a code reference!\n" unless 'CODE' eq ref  $rule_definition{CHECK} ;
	}

#~ print "Registrating rule element '$rule_definition{NAME}'.\n" ;

#~ if(exists $self->{REGISTERED_RULE_ELEMENTS}{uc $rule_definition{NAME}})
	#~ {
	#~ print "Overriding '$rule_definition{NAME}' at '$filename, $line'.\n"
	#~ }

$self->{REGISTERED_RULE_ELEMENTS}{uc $rule_definition{NAME}} = \%rule_definition ;
}

#-------------------------------------------------------------------------------------------

sub GetRuleElements
{
my ($self, $package) = @_ ;

return($self->{REGISTERED_RULE_ELEMENTS}) ;
}

#-------------------------------------------------------------------------------------------

sub GetElement
{
my ($self, $package, $name) = @_ ;

return($self->{REGISTERED_RULE_ELEMENTS}) ;
}

#-------------------------------------------------------------------------------------------

sub AliasRuleElement
{
my ($self, $package, $original_name, $alias_name) = @_ ;

if(exists $self->{REGISTERED_RULE_ELEMENTS}{uc $original_name})
	{
	$self->{REGISTERED_RULE_ELEMENTS}{uc $alias_name} = $self->{REGISTERED_RULE_ELEMENTS}{uc $original_name} ;
	}
else
	{
	croak "AliasRuleElements: element '$original_name' doesn't exist!\n" ;
	}
	
return 1 ;
}

#-------------------------------------------------------------------------------------------

1 ;
