use strict ;
use warnings ;

sub AddRule ;
sub GetConfig { 1 } ;

#--------------------------------------------------------------------------------------------


#~ AddRule
	#~ a => 0,
	#~ grep( 1,  (a => 1)),
	#~ grep( 0,  (b => 0)),
	#~ grep
		#~ (
		#~ 1,  #condition
		#~ (b => 10),
		#~ (b => 11)
		#~ ),
	#~ c => 1;


#--------------------------------------------------------------------------------------------

#~ AddRule
	#~ Name         => 'object builder',
	#~ Regex        => qr/\.o$/,
	
	#~ Dependencies => 'whatever',
	#~ Condition
		#~ (
		#~ 1,  # condition
		#~ Dependencies => 'abc',
		#~ Dependencies => 'def',
		#~ ),
		
	#~ Config => [ CC => 1],
	#~ Condition( 1,  Config => [ CC => 1]),
	#~ Condition( 0,  Config => [ CC => 2]) ;

#--------------------------------------------------------------------------------------------


my $WIN32 = GetConfig('WIN32') ;

AddRule
	Active       => $some_argument,
	
	Name         => 'object builder',
	Regex        => qr/\.o$/,
	
	Creator      => \&object_creator,
	Dependencies => 'whatever',
	Dependencies => \&object_depender,
	
	Named_dependencies => # call Dependencies and Dependencies_sub handlers
		[
		# note that the same dependency can appear have multiple name and be in multiple groups
		C_FILE => '$name.c',
		XYZ    => '$path/xyz/$name',
		GROUP  => ['$name.c', '$path/xyz/$name'],
		GROUP2 => \&object_depender,
		],
	
	Condition => [GetConfig('XYZ'), Dependencies => 'extra_dependency_file'],

	Condition =>
		[
		! $WIN32,
		Config => [ CC => 'gcc'],
		Builder => '%CC %FILE_TO_BUILD %XYZ'
		] ,
		
	Condition =>
		[
		$WIN32,
		Config => [ CC => 'cl'],
		Builder => '%CC /silly-option %FILE_TO_BUILD %XYZ'
		] ,

	Condition =>
		[
		GetConfig('LINT'),
		Builder => '%LINT %FILE_TO_BUILD', # builders are additive
		] ;


# above, Condition is a rule element with CALL_MASK == RULE_CREATION
# ACTIVE registred with CALL_MASK == RULE_ACTIVATION

#--------------------------------------------------------------------------------------------

	#~ ELEMENT => [CALL_MASK, \&Condition, !$WIN32, [ CC => 'gcc']] ,
	
	#~ ELEMENT => 
		#~ [
		#~ CALL_MASK,
		#~ \&NodeConfigCondition, 
		#~ #below are arguments passed to the handler, not demanded by PBS
		#~ TEST_CONFIG  => [ WIN32 => 1],
		#~ CONFIG_TRUE  => [ CC => 'cl'],
		#~ CONFIG_FALSE => [ CC => 'gcc'],
		#~ ] ,


#--------------------------------------------------------------------------------------------

RegisterRuleHandler
	(
	Active             => [\&Activate,          RULE_ACTIVATION],
	Name               => [\&RuleName,          RULE_CREATION|RULE_ACTIVATION],
	Regex              => [\&Regex,             RULE_MATCH],
	Anti_Regex       => [\&Regex,             RULE_ANTI_MATCH],
	Creator            => [\&Creator,           NODE_CREATION],
	Dependencies       => [\&Dependencies       NODE_DEPENDING],
	Depender           => [\&Depender,          NODE_DEPENDING],
	Config             => [\&Config,            NODE_CREATION]
	config_only     => ['cc', 'ld'], #only those are kept in the config (that would mean pbs config is separate)
	Builder            => [\&Builder,           NODE_BUILDING]
	Post_builder       => [\&PostBuilder,       NODE_BUILT]
	Named_dependencies => [\&Named_dependencies, NODE_DEPENDING],
	
	ELEMENT
	Attribute
	IsSource
	Add_ependency
	AddVariableDependency
	Uniq_builder
	Node_grouping
	EvaluateShellCommand
	Synchronize_c_file_cache => POST_BUILD
	Defered_build
	Distributed_at
	Log => EVERY_TIME #can be used for timing too
	Virtual
	FORCED
	Local
	Immediate_build
	No_external_link => linked
	time_builder
	
	all pbs configs
	Internal_dependencies
	user_trigger
	Add_to_digest
	Pbsfile , also adds a dependency to the node as well as all the dependencies the pbsfile has thought if pbsfile is a node it can haldle it's own dependencies
	alias
	installas
	rule_scoping positive and negative
	add to digest
	located_at / source directory
	linking #verify if we can link to a node or not, IE verify the to be linked node config
	
	IMMEDIATE_DEPEND
	BREAK_CYCLE
	config add => [CFLAGS_INCLUDE => 'hi'],
	TYPE => q{requirement},
UUID => undef,
CREATORS => [],
ORIGINS => [],
CATEGORIES => [],
NAMESPACE
	)


sub Condition
{
my ($condition, @elements) = @_ ;

if($condition)
	{
	return @elements ;
	}
else
	{
	return ;
	}
}

#--------------------------------------------------------------------------------------------

sub AddRule
{
while (my ($attribute, $value) = splice(@_, 0, 2))
	{
	# if $attribute eq 'condition', run it to get the real elements
	# or the first thing to do when calling a rule is to call the elements with
	# rule creation mask and generate a run time rule
	
	print "$attribute => $value\n" ;
	}
}

#--------------------------------------------------------------------------------------------

