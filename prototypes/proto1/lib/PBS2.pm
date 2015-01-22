$|++ ;

package PBS2 ;

use strict ;
use warnings ;
use Carp ;

use lib qw(.) ;
use node ;
use depend ;
use rule ;
use reh ;

BEGIN
{
require Exporter;
our @ISA = qw(Exporter);
our @EXPORT = qw();
our $VERSION = '0.01';
}

#-------------------------------------------------------------------------------------------

sub RunPbs
{

my $pbs = new PBS2() ;

$pbs->Depend(@_) ;

use graph ;
print PBS2::Graph::GetNodeGraph($pbs, 'all') ;

#~ print DumpTree $root_node, 'root', DISPLAY_PERL_SIZE => 1 ;
}

#-------------------------------------------------------------------------------------------

sub new
{
#~ use Data::TreeDumper ;
#~ print DumpTree(\@_, 'args') ;

my ($class, %arguments) = @_ ;

return bless
	({
	PBS_CONFIG => new Config::Hierarchical(),
	NODES => {},
	RULES => new PBS2::Rules(),
	RULE_ELEMENTS => new PBS2::RulesElements(),
	%arguments
	}, __PACKAGE__) ;
}

#-------------------------------------------------------------------------------------------

sub Depend
{
my ($self, %arguments) = @_ ;

if
	(
	   exists $arguments{ROOT_NODE}
	&& exists $arguments{PBSFILE}
	&& exists $arguments{PACKAGE}
	&& 3 == scalar(keys %arguments)
	)
	{
	print "\n-- Starting pbs for node '$arguments{ROOT_NODE}'.\n" ;
	}
else
	{
	croak "Error: 'RunPbs' expects a {ROOT_NODE, PBSFILE, PACKAGE} as argument\n" ;
	}

$self->LoadFileInPackage($arguments{PBSFILE}, $arguments{PACKAGE})  ;

my ($is_new_node, $root_node) = $self->AddNode($arguments{ROOT_NODE}) ;

PBS2::Depend::Depend
	(
	PBS           => $self,
	PACKAGE       => $arguments{PACKAGE},
	NODE          => $root_node,
	RULES_ARRAY   => $self->{RULES}->GetRulesArray($arguments{PACKAGE}),
	RULE_ELEMENTS => $self->{RULE_ELEMENTS}->GetRuleElements($arguments{PACKAGE}),
	) ;

print "**\n\n" ;

return(1) ;
}

#-------------------------------------------------------------------------------------------

sub AddNode
{
my ($self, $node_name) = @_ ;

my($is_new_node, $node) ;

if(exists $self->{NODES}{$node_name})
	{
	$node = $self->{NODES}{$node_name} ;
	$is_new_node = 0 ;
	}
else
	{
	$node = new PBS2::Node(NAME => $node_name) ;
	$is_new_node++ ;
	
	$self->{NODES}{$node_name} = $node
	}

return($is_new_node, $node) ;
}

#-------------------------------------------------------------------------------------------

sub AliasNode
{
my ($self, $node, $node_alias, $origin) = @_ ;

croak unless defined $node && defined $node_alias && defined $origin;
my $already_aliased ;

if(exists $self->{NODES}{$node_alias})
	{
	if($node == $self->{NODES}{$node_alias})
		{
		# already aliased, be silent
		$already_aliased++ ;
		}
	else
		{
		croak "ERROR: trying to alias '$node->{NAME}' to '$node_alias' but node '$self->{NODES}{$node_alias}{NAME}' is already using the alias!\n" ;
		}
	}
else
	{
	# new alias
	$self->{NODES}{$node_alias} = $node ;
	$node->AddAlias($node_alias, $origin) ;
	$already_aliased = 0 ;
	}

return($already_aliased) ;
}

#-------------------------------------------------------------------------------------------

sub AliasNodeTo
{
my ($self, $node, $node_to_alias, $origin) = @_ ;

croak unless defined $node && defined $node_to_alias && defined $origin;

my $already_aliased ;
my $node_name = $node->GetName() ;

if($node->IsDepended())
	{
	croak"Can't alias node '$node_name' to '$node_to_alias' as node is already depended at '$origin'!\n" ;
	}
	
if(exists $self->{NODES}{$node_to_alias})
	{
	if($node == $self->{NODES}{$node_to_alias})
		{
		# already aliased, be silent
		$already_aliased++ ;
		}
	else
		{
		$node = $self->{NODES}{$node_name} = $self->{NODES}{$node_to_alias} ;
		$node->AddAlias($node_name, $origin) ;
		$already_aliased = 0 ;
		}
	}
else
	{
	# new alias
	$self->{NODES}{$node_to_alias} = $node ;
	$node->AddAlias($node_to_alias, $origin) ;
	$already_aliased = 0 ;
	}

return($already_aliased) ;
}

#-------------------------------------------------------------------------------------------

sub GetNode
{
my ($self, $node_name) = @_ ;

#~ croak "Node '$node_name' doesn't exist!\n" unless exists $nodes{$node_name} ;
return($self->{NODES}{$node_name}) ;
}

#-------------------------------------------------------------------------------------------

sub GetAllNodes
{
my ($self) = @_ ;
return($self->{NODES}) ;
}

#-------------------------------------------------------------------------------------------

sub LoadFileInPackage
{
my ($self, $file,$package,$pre_code, $post_code) = @_ ;

croak "ERROR: no file passed to 'LoadFileInPackage'!" unless defined $file ;

$package ||= caller() unless defined $package ;
$pre_code ||= '' ;
$post_code ||= '' ;

#~ print "****          Loading  '$file' in package '$package'               ****\n" ;

unless(exists $self->{LOADED_PACKAGES}{$package})
	{
	for my $sub_definition
		(
		{as   => 'PbsUse', code => sub { my $package = caller()  ; $self->LoadFileInPackage($_[0], $package) ; }},
		{as   => 'RegisterRuleElement', code => sub { $self->{RULE_ELEMENTS}->RegisterRuleElement($package, @_) ; }},
		{as   => 'AliasRuleElement', code => sub { $self->{RULE_ELEMENTS}->AliasRuleElement($package, @_) ; }},
		{as   => 'GetRuleElements', code => sub { $self->{RULE_ELEMENTS}->GetRuleElements($package, @_) ; }},
		{
		as   => 'AddRule',
		code => 
			sub 
			{
			my (undef, $filename, $line) = caller() ;
			$self->{RULES}->AddRule
							(
							$package,
							$self->{RULE_ELEMENTS},
							DEFINED_AT_FILE => $filename, DEFINED_AT_LINE => $line ,
							@_
							) ;
			}
		},
		) 
		{
		Sub::Install::install_sub({ %{$sub_definition}, into => $package,});
		}
		
	$self->{LOADED_PACKAGES}{$package}++ ;
	}
	
use File::Slurp ;
my $file_body = read_file($file) or die "LoadFileInPackage: Error opening $file: $!\n" ;

my $result = eval <<EOS ;
#>>>>> start of file '$file'
#line 0 '$file'
package $package ;

use strict ;
use warnings ;

use Carp ;

use lib qw(.) ;
use PBS2 ;

$pre_code

#line 1 '$file' 
$file_body
$post_code
#<<<<< end of file '$file'
EOS
 
croak $@ if $@ ;

}

#-------------------------------------------------------------------------------------------

1 ;
