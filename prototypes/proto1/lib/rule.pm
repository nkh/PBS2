
package PBS2::Rules ;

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

use PBS2 ;
use reh ;
use List::Tuples qw(:all) ;

#-------------------------------------------------------------------------------------------

my @required_elements = qw(NAME REGEX) ;

#-------------------------------------------------------------------------------------------

sub new
{
my ($class, %arguments) = @_ ;

return bless
	({
	RULES => {},
	RULES_ARRAY => {} ,
	%arguments,
	}, __PACKAGE__) ;
}

#-------------------------------------------------------------------------------------------

sub AddRule
{
my ($self, $package, $rule_elements, @elements) = @_ ;

croak "wrong number of arguments!\n" if @elements %2 ;

# make REH names uppercase
@elements = map {uc $_->[0], $_->[1]} tuples[2] => @elements ;

#todo, check that mandatory elements are not defined twice and that values are ok

my %elements = @elements ;

my (undef, $filename, $line) = caller;
push @elements, DEFINED_AT_FILE => $filename unless exists $elements{DEFINED_AT_FILE} ;
push @elements, DEFINED_AT_LINE => $line unless exists $elements{DEFINED_AT_LINE} ;

if(exists $self->{RULES}{$package}{$elements{NAME}})
	{
	my %rule = @{$self->{RULES}{$package}{$elements{NAME}}} ;
	croak "At at $filename:$line: rule '$elements{NAME}' already registred at $rule{DEFINED_AT_FILE}: $rule{DEFINED_AT_LINE}! \n" ;
	}

for my $required_element (@required_elements)
	{
	croak "Missing element '$required_element'!\n" unless exists $elements{$required_element};
	}
	
for(my $i = 0 ; $i < $#elements ; $i += 2)
	{
	my ($element_handler_name, $element_handler_argument) = ($elements[$i], $elements[$i + 1]) ;
	
	my $rule_element = $rule_elements->GetElement($package, $element_handler_name) ;
	
	croak "Unknown element '$element_handler_name'!\n" unless defined $rule_element ;
	
	if(exists $rule_element->{CHECK})
		{
		$rule_element->{CHECK}->
			(
			RULE_ELEMENT_HANDLER => $rule_element,
			RULE_ELEMENT_HANDLER_ARGUMENT => $element_handler_argument,
			RULE => \@elements,
			);
		}
	}

$self->{RULES}{$package}{$elements{NAME}} = \@elements ;
push @{$self->{RULES_ARRAY}{$package}} , \@elements ;
}

#-------------------------------------------------------------------------------------------

sub GetRules
{
my ($self, $package) = @_ ;
confess "ERROR: GetRules called without argument!" unless defined $package ;

return($self->{RULES}{$package}, $self->{RULES_ARRAY}{$package}) ;
}

#-------------------------------------------------------------------------------------------

sub GetRulesArray
{
my ($self, $package) = @_ ;
confess "ERROR: GetRules called without argument!" unless defined $package ;

return($self->{RULES_ARRAY}{$package}) ;
}

#-------------------------------------------------------------------------------------------
1 ;
