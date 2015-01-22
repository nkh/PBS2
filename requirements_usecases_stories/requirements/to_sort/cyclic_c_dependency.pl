
Jan 2015:
	my understanding is hat we want  to generate a file based on a C file and that the C file 
	should then include the generated file.An example would be a little embeded language in a C comment
	that generates definitions or code text.
	
	the generated code is a dependency to the C file although the file is itself generated from the C file 
	(so the C file is a dependency to the generated code which is a dependency f the C file)
	
	to make things even more fun, the C file needs to be dependended.

=head1 PBSFILE USER HELP

To be used as a subpbs only!

=head2 Top rules

=over 2 

=item * none

=back

=cut

# add a dependency to the generated node, *before* it is listed as a dependency to the node
# including it

# rule must be before built in dependency rule as BuiltIn namespace is first

# note that adding the dependency this way is not good, it should be a dependency to the C file
AddRuleTo 'BuiltIn', 'object depends on trace',
	['*/*.o' => 'world.trace'] ;

#even worse
ExcludeFromDigestGeneration('trace' => qr/trace$/) ;

PbsUse('Configs/Compilers/gcc') ;
PbsUse('Rules/C') ;

# C depender wants to include .trace that is generated in out directory
AddConfigTo('BuiltIn', 'CFLAGS_INCLUDE:LOCAL' => GetConfig('CFLAGS_INCLUDE')  .  ' -I' . GetBuildDirectory() . '/world' ) ;

# use creator to generate the node before it is depended as part of the C file
AddRule [CREATORS], 'trace depends on c', 
	['*/world.trace' => '*.c'] ,
	"echo '#define true 1' > %FILE_TO_BUILD" ;


=pbs2

PbsUse 'Rules/C' ;

AddRule
	TYPE => q{requirement},
UUID => undef,
ORIGINS => [],
CATEGORIES => [],
NAMESPACE          => BUILT_IN,
	TYPE => q{requirement},
UUID => undef,
ORIGINS => [],
CATEGORIES => [],
NAME               => 'c depends on trace',
	REGEX              => '*.c',
	BEFORE_RULE        => 'C_DEPENDER',
	DEPENDENCY         => 'world.trace',
	IMMEDIATE_DEPEND   => 1,
	Config_Add         => 'CFLAGS_INCLUDE => '%DEPENDENCY_BUILD_DIRECTORIES' ;

AddRule 
	TYPE => q{requirement},
UUID => undef,
ORIGINS => [],
CATEGORIES => [],
NAME        => 'trace depends on c', 
	REGEX       => '*/world.trace',
	DEPENDENCY  => ''*.c'',
	CREATORS     => "echo '#define true 1' > %FILE_TO_BUILD",
	BREAK_CYCLE => 1 ;

=cut


