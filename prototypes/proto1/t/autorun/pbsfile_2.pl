#!/usr/bin/perl

use lib qw(.) ;
use autorun ;

#-------------------------------------------------------------------------------------------

PbsUse '../../reh/rule_elements.pl' ;

#-------------------------------------------------------------------------------------------

AddRule
	NAME => 'subpbs config',
	REGEX => qr/^subpbs$/,
	CONDITIONAL =>
		[
		1 ,
		SET_CONFIG => [NAME => 'a_config_variable', VALUE => 'some_value'],
		] ;

AddRule
	NAME => 'subpbs',
	REGEX => qr/^subpbs$/,
	DEPENDENCIES => ['subpbs_a', 'b'] ;

AddRule
	NAME => 'subpbs_a',
	REGEX => qr/^subpbs_a$/,
	DEPENDENCIES => [] ;
