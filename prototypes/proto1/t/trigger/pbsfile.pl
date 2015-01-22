#!/usr/bin/perl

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
	DEPENDENCIES => ['a'] ;

AddRule
	NAME => 'a',
	REGEX => qr/^a$/,
	DEPENDENCIES => '3' ;

AddRule
	COMMENT => 'trigger another pbs but use common nodes',
	NAME => '3',
	REGEX => qr/^3$/,
	#~ DEPENDENCIES => 'xyz', # this would generate an error as alias_to can't be depended
	TRIGGER => 
		{
		PBSFILE => 'pbsfile_trigger.pl',
		PACKAGE => 'trigger',
		ROOT_NODE => 'trigger_all'
		},
	#~ DEPENDENCIES => 'xyz', # this would generate an error as alias_to can't be depended
	ALIAS_TO => 'T' ;


AddRule
	COMMENT => 'if activated, this rule would croak as the node is already depended in another package.',
	ACTIVE => 0, 
	NAME => '3 dependencies',
	REGEX => qr/^3$/,
	DEPENDENCIES => 'xyz' ;

