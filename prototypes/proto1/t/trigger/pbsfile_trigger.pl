
PbsUse '../../reh/rule_elements.pl' ;

#-------------------------------------------------------------------------------------------

AddRule
	NAME => '-dd',
	REGEX => qr//,
	DISPLAY_DEPENDENCIES => 1 ;

AddRule
	NAME => 'trigger_all',
	REGEX => qr/^trigger_all$/,
	DEPENDENCIES => ['T'] ;

AddRule
	NAME => 'T',
	REGEX => qr/^T$/,
	DEPENDENCIES => ['t_dep'] ;
