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
	DEPENDENCIES => ['a', 'subpbs'] ;

AddRule
	NAME => 'a',
	REGEX => qr/^a$/,
	DEPENDENCIES => 'a_dep',
	DEPENDENCIES => 'b' ;

AddRule
	NAME => 'b',
	REGEX => qr/^b$/,
	ALIAS => 'Z' ;

AddRule
	NAME => 'subpbs',
	REGEX => qr/^subpbs$/,
	SUBPBS => 'pbsfile_2.pl' ;

AddRule
	COMMENT => 'if activated, "subpbs" would have a matching rule and a matching subpbs.',
	ACTIVE => 0,
	NAME => 'subpbs2',
	REGEX => qr/^subpbs$/,
	PBSFILE => 'pbsfile_2.pl' ;

AddRule
	COMMENT => 'if activated, "subpbs" would have a matching rule and a matching subpbs.',
	ACTIVE => 0,
	NAME => 'subpbs3',
	REGEX => qr/^subpbs$/,
	dependencies => 'xx' ;

