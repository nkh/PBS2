$|++ ;

#-------------------------------------------------------------------------------------------

package PBS2::Node ;

use strict ;
use warnings ;
use Carp ;

use Config::Hierarchical ;

#-------------------------------------------------------------------------------------------

sub new
{
#~ use Data::TreeDumper ;
#~ print DumpTree(\@_, 'args') ;

my ($class, %arguments) = @_ ;

return bless
	({
	PBS_CONFIG => new Config::Hierarchical(),
	DEPENDENCIES_BY_NAME => {},
	DEPENDENCIES => [],
	%arguments
	}, __PACKAGE__) ;
}

#-------------------------------------------------------------------------------------------

sub GetName
{
return $_[0]->{NAME} ;
}

#-------------------------------------------------------------------------------------------

sub AddAlias
{
my ($self, $alias, $origin) = @ _ ;

push @{$self->{ALIAS}}, {ALIAS => $alias, ORIGIN => $origin} ;
}

#-------------------------------------------------------------------------------------------

sub AddMatch
{
my ($self, %match_data) = @ _ ;

push @{$self->{MATCH}}, {"$match_data{RULE}::$match_data{ELEMENT} [$match_data{AT}]" => $match_data{DATA}} ;
}

#-------------------------------------------------------------------------------------------

sub MarkAsDepended
{
my ($self, $depending_package) = @ _ ;
$self->{DEPENDED} = $depending_package ;

return(1) ;
}

#-------------------------------------------------------------------------------------------

sub GetDependingPackage
{
return $_[0]->{DEPENDED} ;
}

#-------------------------------------------------------------------------------------------

sub IsDepended
{
return defined $_[0]->{DEPENDED} ;
}

#-------------------------------------------------------------------------------------------

sub AddDependency
{
my ($self, $dependency, $location) = @ _ ;
my $at_location = defined $location ? " [$location]" : '' ;

my $display_dependencies = $self->{PBS_CONFIG}->Get(NAME => 'DISPLAY_DEPENDENCY', SILENT_NOT_EXISTS => 1) ; 

if(exists $self->{DEPENDENCIES_BY_NAME}{$dependency})
	{
	print "node '$self->{NAME}': Ignoring duplicate dependency '$dependency'$at_location!\n" if $display_dependencies ;
	}
else
	{
	print "node '$self->{NAME}': Adding dependency '$dependency'$at_location.\n" if $display_dependencies;
	
	$self->{DEPENDENCIES_BY_NAME}{$dependency}++ ;
	push @{$self->{DEPENDENCIES}}, $dependency ;	
	}
}

#-------------------------------------------------------------------------------------------

sub GetDependencies
{
my ($self) = @ _ ;

return($self->{DEPENDENCIES}) ;
}

#-------------------------------------------------------------------------------------------

sub GetConfig
{
my ($self) = @ _ ;

unless(defined $self->{CONFIG})
	{
	$self->{CONFIG} = new Config::Hierarchical() ;
	}

$self->{CONFIG} ;
}

#-------------------------------------------------------------------------------------------

sub GetPbsConfig
{
my ($self, @configuration_data) = @ _ ;

$self->{PBS_CONFIG} ;
}

#-------------------------------------------------------------------------------------------

sub GetDump
{
use Data::TreeDumper ;
my ($self, @data_treedumper_arguments) = @_ ;

DumpTree
	(
	$self, $self->GetName(),
	DISPLAY_ADDRESS => 0,
	TYPE_FILTERS => 
		{
		'Config::Hierarchical' => sub {'HASH', undef, qw(CATEGORIES) },
		'PBS2::Node' => GetCompactDumpFilter() ,
		},
	@data_treedumper_arguments,
	) ;
}

sub GetCompactDumpFilter
{
sub
	{
	my($s) = @_ ;

	my $compact = {MATCH => [ map{my ($key) = keys %{$_};   $key } @{$s->{MATCH}} ],} ;
	$compact->{ALIAS} = $s->{ALIAS} if defined $s->{ALIAS} ;
	$compact->{CONFIG} = $s->{CONFIG}{CATEGORIES}{CURRENT} if defined $s->{CONFIG} ;
	$compact->{DEPENDENCIES} = $s->{DEPENDENCIES}if defined $s->{DEPENDENCIES} ;
		
	'HASH', $compact, keys %$compact ;
	}

#~ 'PBS2::Node' => sub {'HASH', undef, qw(ALIAS CONFIG DEPENDENCIES MATCH) },
}

#-------------------------------------------------------------------------------------------

1 ;
