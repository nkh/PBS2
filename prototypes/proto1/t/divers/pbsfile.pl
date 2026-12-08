#!/usr/bin/perl

use lib qw(../../lib) ;
use autorun ;

#-------------------------------------------------------------------------------------------

PbsUse '../../reh/rule_elements.pl' ;

#-------------------------------------------------------------------------------------------

AddRule
	ACTIVE => 1 ,
	COMMENT => '',
	NAME => '-dd',
	REGEX => qr//,
	DISPLAY_DEPENDENCIES => 1 ;
	
AddRule
	NAME => 'subpbs config',
	REGEX => qr/^subpbs$/,
	SET_CONFIG => [NAME => 'a_config_variable', VALUE => 'some_value'] ;

AddRule
	NAME => 'b',
	REGEX => qr/^b$/,
	IMPORT_ELEMENT => ['TRIGGER_DEFINITION', 'instanciated_element.pl'],
	ALIAS => 'Z' ,
	ALIAS_TO => 'T' ;


