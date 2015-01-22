
package autorun ;

use Filter::Simple ;

#-------------------------------------------------------------------------------

FILTER 
{
=head2 FILTER

This is automatically called for you by Perl

=cut

#~ use Data::TreeDumper ;
#~ print DumpTree [\$0, \@ARGV] ;

if($0 eq 'loader.pl')
	{
	return ;
	}
	
use lib qw(../../lib) ;

use PBS2 ;
my $pbs = new PBS2 ;

$pbs->Depend
	(
	PBSFILE => $0,
	PACKAGE => 'PBS',
	ROOT_NODE => $ARGV[0] || 'all',
	)  ;


use graph ;

print PBS2::Graph::GetNodeGraph($pbs, $ARGV[0] || 'all') ;

$_ = '' ;

return(1) ;
} ;
 
