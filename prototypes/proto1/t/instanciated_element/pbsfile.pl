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
	IMPORT_ELEMENT => ['NOISY_RUN', 'instanciated_element.pl'],
	DEPENDENCIES => ['1', '2'] ;

#-------------------------------------------------------------------------------------------

