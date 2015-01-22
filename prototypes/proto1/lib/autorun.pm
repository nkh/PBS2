
package autorun ;
use Filter::Simple ;

use PBS2 ;

#-------------------------------------------------------------------------------

FILTER 
{

return if($0 eq 'pbs') ;
	
PBS2::RunPbs(PBSFILE => $0, PACKAGE => 'PBS', ROOT_NODE => $ARGV[0] || 'all',)  ;

$_ = '' ;

return(1) ;
} ;
 
