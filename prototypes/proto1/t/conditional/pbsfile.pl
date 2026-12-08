#!/usr/bin/env perl

use lib qw(../../lib) ;
use autorun ;

#-------------------------------------------------------------------------------------------

PbsUse '../../reh/rule_elements.pl' ;

#-------------------------------------------------------------------------------------------

AddRule
	NAME => '-dd',
	REGEX => qr//,
	DISPLAY_DEPENDENCIES => 1 ;
	
AddRule
	NAME => 'all',
	REGEX => qr/^all$/,
	Conditional => 
		[
		1, 
		
		Conditional => 
			[
			0, 
			Conditional => [1, DEPENDENCIES => 'A'],
			] ,
			
		Conditional => [ 1, DEPENDENCIES => 'B'],
		],
		
	Conditional => [1, DEPENDENCIES => 'C'] ;
