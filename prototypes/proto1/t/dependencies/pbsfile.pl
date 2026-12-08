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
	NAME => 'test1',
	REGEX => qr/^all$/,
	
	DEPENDENCIES => 'a_dep',
	
	NAMED_DEPENDENCIES => ['b' => '1', 'b' => '1'],
	
	NAMED_DEPENDENCIES => ['group' => ['1', '3']],
	NAMED_DEPENDENCIES => ['group' => ['3', '2']],

	DEPENDENCIES => ['x', 'y', 'z'] ;

