
package PBS2::Graph ;

use strict ;
use warnings ;

use Carp ;
use Data::TreeDumper ;

sub GetNodeGraph
{
# todo mark the nodes that are root so we can find them
# todo show aliases
# todo show linkage
# show where the nodes where inserted
# display only graph for a sub node
# todo move the whole shebang in a visualisation module

my ($pbs, $start_node) = @_ ;

my $nodes = $pbs->GetAllNodes() ;

use Tie::IxHash;

tie my %graph, 'Tie::IxHash' ;
tie my %h, 'Tie::IxHash' ;

if(exists $nodes->{$start_node})
	{
	$graph{$start_node} = \%h ;
	BuildGraph($graph{$start_node}, $start_node, $nodes) ;
	}
	
DumpTree
	(
	\%graph,
	'Dependency graph:',
	FILTER =>
		sub 
		{
		my ($tree) = @_ ;
		
		if('HASH' eq ref $tree)
			{
			return('HASH', undef, keys %$tree) ;
			}
		else
			{
			return(DefaultNodesToDisplay(@_)) ;
			}
		},
	) ;
}

#-----------------------------------------

sub BuildGraph
{
my ($graph, $node_name, $nodes) = @_ ;

for my $dependency_name (@{$nodes->{$node_name}->GetDependencies()})
	{
	#~ print "$node_name => $dependency_name\n" ;
	
	tie my %hash, 'Tie::IxHash'  ;
	$graph->{$dependency_name} = \%hash ;
	
	BuildGraph($graph->{$dependency_name}, $dependency_name, $nodes) ;
	}
}


#-----------------------------------------
sub GetCompactNodesDump
{
my ($pbs) = @_ ;

DumpTree
	(
	$pbs->GetAllNodes(), 'Nodes',
	DISPLAY_ADDRESS => 10,
	TYPE_FILTERS => 
		{
		'Config::Hierarchical' => sub {'HASH', undef, qw(CATEGORIES) },
		'PBS2::Node' => PBS2::Node::GetCompactDumpFilter()
		}
	) ;
}

#-----------------------------------------

1 ;
