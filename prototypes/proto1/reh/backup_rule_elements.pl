use strict ;
use warnings ;

use Carp ;

use lib qw(.) ;
use reh ;
use node ;
#~ use PBS2 ;
use depend ;

#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'PBSFILE',
	TYPE => 'RULE_TRIGGERING',
	HELP => 'Set this element to the pbsfile you want the node to be depended in.',
	CHECK => 
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $rule = $run_time_arguments{RULE} ;
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			croak "'$rule_element_handler->{NAME}' expects a string as argument" unless '' eq ref $rule_element_handler_argument ;
			croak "'$rule_element_handler->{NAME}' expects a string as argument" unless defined $rule_element_handler_argument ;
			
			return(1) ;
			},
	SUB => 
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $node = $run_time_arguments{NODE} ;
			croak "Error: node '" . $node->GetName() . "' is already depended but has a matching subpbs rule!\n" if $node->IsDepended() ;
			
			my $rule = $run_time_arguments{RULE} ;
			my $rule_name = $rule->{NAME} ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			$node->AddMatch
				(
				AT => "$rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}" ,
				RULE => $rule_name,
				ELEMENT => $rule_element_handler->{NAME},
				DATA => $rule_element_handler_argument,
				) ;
				
			print "\n>> Starting subpbs '$rule_element_handler_argument' for node '" . $node->GetName() . "'.\n" ;
			
			$run_time_arguments{PBS}->Depend	
										(
										ROOT_NODE => $node->GetName(),
										PBSFILE => $rule_element_handler_argument,
										PACKAGE => 'P2', 
										) ;
										
			#~ print ">> ending subpbs '$rule_element_handler_argument'.\n\n" ;
			print "<<\n\n" ;
			
			return(1) ;
			},
	) ;

AliasRuleElement('PBSFILE' => 'SUBPBS') ;

#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'ACTIVE',
	TYPE => 'PRE_RULE_TRIGGERING',
	HELP => q{Set this to 0 if you don't want the rule to be active.},
	SUB =>
		sub
			{
			my (%run_time_arguments) = @_ ;
			my $node = $run_time_arguments{NODE} ;
			
			my $rule = $run_time_arguments{RULE} ;
			my $rule_name = $rule->{NAME} ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			$node->AddMatch
				(
				AT => "$rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}" ,
				RULE => $rule->{NAME},
				ELEMENT => $rule_element_handler->{NAME},
				DATA => $rule_element_handler_argument,
				) ;
				
			return($rule_element_handler_argument) ;
			} ,
	) ;

#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'REGEX',
	TYPE => 'pbs',
	HELP => q{Set this element to a qr you want this rule to match.},
	SUB => sub{},
	) ;

#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'NAME',
	TYPE => 'PBS',
	HELP => q{Use this element to name the rule. Names must be unique.},
	SUB => sub{},
	) ;

#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'COMMENT',
	TYPE => 'IGNORE',
	HELP => q{this elementis ignored.},
	SUB => sub{},
	) ;

#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'DEFINED_AT_FILE',
	TYPE => 'PBS',
	HELP => q{Automatically set by PBS},
	SUB => sub{},
	) ;

#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'DEFINED_AT_LINE',
	TYPE => 'PBS',
	HELP => q{Automatically set by PBS},
	SUB => sub{},
	) ;
#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'DISPLAY_DEPENDENCIES',
	TYPE => 'POST_NODE_INSERTION',
	HELP => q{When set, added dependencies are displayed.},
	SUB =>
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $node = $run_time_arguments{NODE} ;
			
			my $rule = $run_time_arguments{RULE} ;
			my $rule_name = $rule->{NAME} ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			$node->GetPbsConfig()->Set(NAME =>'DISPLAY_DEPENDENCY', VALUE => 1) ;
			$node->AddMatch
				(
				AT => "$rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}" ,
				RULE => $rule->{NAME},
				ELEMENT => $rule_element_handler->{NAME},
				DATA => $rule_element_handler_argument,
				) ;
				
			return(1) ;
			} ,
	) ;

#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'SET_CONFIG',
	TYPE => 'NORMAL',
	HELP => 'Configuration passed to this element will be privately kept in the matching node',
	CHECK => 
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $rule = $run_time_arguments{RULE} ;
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			croak "'$rule_element_handler->{NAME}' expects an array as argument" unless 'ARRAY' eq ref $rule_element_handler_argument ;
			
			# could we use a config object to verify the arguments at definition time?
			return(1) ;
			},
	SUB => 
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $node = $run_time_arguments{NODE} ;
			croak "Error: node '" . $node->GetName() . "' is already depended but has a matching subpbs rule!\n" if $node->IsDepended() ;
			
			my $rule = $run_time_arguments{RULE} ;
			my $rule_name = $rule->{NAME} ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			$node->AddMatch
				(
				AT => "$rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}" ,
				RULE => $rule_name,
				ELEMENT => $rule_element_handler->{NAME},
				) ;
				
			$node->GetConfig()->Set(@{$rule_element_handler_argument}) ;
			
			return(1) ;
			},
	) ;

#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'DEPENDENCIES',
	TYPE => 'NORMAL',
	HELP => q{List one or many dependencies as argument. They will be added as dependencies to the node matching the rule.},
	SUB => 
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $pbs = $run_time_arguments{PBS} ;
			my $node = $run_time_arguments{NODE} ;
			
			my $rule = $run_time_arguments{RULE} ;
			my $rule_name = $rule->{NAME} ;
			my $rule_defined_at = "$rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}" ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			my $node_depending_package = $node->GetDependingPackage() ;
			my $node_name = $node->GetName() ;
			
			 if(defined $node_depending_package && $node_depending_package ne $run_time_arguments{PACKAGE})
				{
				croak "Node '$node_name' depended in '$node_depending_package' can't be dependended again in '$run_time_arguments{PACKAGE}' at rule '$rule_name:$rule_defined_at'!\n" ;
				}
				
			my @dependencies ;
			if('' eq ref $rule_element_handler_argument)
				{
				push @dependencies, $rule_element_handler_argument ;
				}
			elsif('ARRAY' eq ref $rule_element_handler_argument)
				{
				push @dependencies, @{$rule_element_handler_argument} ;
				}
			elsif('CODE' eq ref $rule_element_handler_argument)
				{
				croak "Unimplemented!";
				}
			else
				{
				croak "Unexpected argument to '$rule_element_handler->{NAME}' at rule '$rule_name'!" ;
				}
				
			my %added_dependencies = map {$_, 1} @{$node->GetDependencies()} ;
			
			for my $dependency (@dependencies)
				{
				croak "Circular dependency! at rule '$rule_name'\n" if $dependency eq $node_name ;
				
				# don't add the same dependency twice
				next if exists $added_dependencies{$dependency} ;
				$added_dependencies{$dependency}++ ;
				
				my ($is_new_node, $dependency_node) = $pbs->AddNode($dependency) ;
				
				$node->AddDependency($dependency, "$rule_name:$rule_defined_at") ;
				print "\tLinking '" . $node->GetName() . "' to node '$dependency.\n" unless $is_new_node ;
				}
				
			$node->AddMatch
				(
				AT => "$rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}" ,
				RULE => $rule->{NAME},
				ELEMENT => $rule_element_handler->{NAME},
				DATA => [@dependencies],
				) ;
				
			$node->MarkAsDepended($run_time_arguments{PACKAGE}) ;
				
			return(1) ;
			},
	) ;

#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'NAMED_DEPENDENCIES',
	TYPE => 'NORMAL',
	HELP => <<'EOH',
List one or many dependencies as argument. They will be added as dependencies to the node matching the rule.

ex:

AddRule
	NAME => 'abc',
	REGEX => qr/^abc$/,
	NAMED_DEPENDENCIES => 
		[
		# note that the same dependency can appear have multiple name and be in multiple groups
		C_FILE => '$name.c',
		XYZ    => '$path/xyz/$name',
		GROUP  => ['$name.c', '$path/xyz/$name'],
		] ;
EOH
	SUB => 
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $pbs = $run_time_arguments{PBS} ;
			my $node = $run_time_arguments{NODE} ;
			
			my $rule = $run_time_arguments{RULE} ;
			my $rule_name = $rule->{NAME} ;
			my $rule_defined_at = "$rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}" ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			croak "Invalid arguments, expecting array reference!\n" if 'ARRAY' ne ref $rule_element_handler_argument ;
			croak "Invalid number of arguments at rule '$rule_name' at $rule_defined_at!\n" if scalar(@$rule_element_handler_argument) % 2 ;
			
			my $node_depending_package = $node->GetDependingPackage() ;
			my $node_name = $node->GetName() ;
			
			 if(defined $node_depending_package && $node_depending_package ne $run_time_arguments{PACKAGE})
				{
				croak "Node '$node_name' depended in '$node_depending_package' can't be dependended again in '$run_time_arguments{PACKAGE}' at rule '$rule_name:$rule_defined_at'!\n" ;
				}
				
			my $node_config = $node->GetConfig() ;
			my @dependencies ;
			
			for(my $i = 0 ; $i < $#{$rule_element_handler_argument}; $i += 2)
				{
				my($name, $dependency_definition) = ($rule_element_handler_argument->[$i], $rule_element_handler_argument->[$i + 1]) ;
				
				if('' eq ref $dependency_definition)
					{
					push @dependencies, $dependency_definition;
					
					if($node_config->Exists(NAME => $name))
						{
						my ($attribute, $attribute_exists) = $node_config->GetAttribute(NAME => $name) ;
						
						if($attribute_exists)
							{
							if('HASH' eq ref $attribute && $attribute->{TYPE} eq 'single')
								{
								if($node_config->Get(NAME => $name) eq $dependency_definition)
									{
									# update history
									$node_config->Set
												(
												NAME => $name, VALUE => $dependency_definition,
												FILE => $rule->{DEFINED_AT_FILE}, LINE => $rule->{DEFINED_AT_LINE}
												) ;
									}
								else
									{
									croak "Can't redefine named dependency '$name' at $rule_defined_at! First defined at $attribute->{LOCATION}.\n" ;
									}
								}
							else
								{
								croak "Can't add named dependency '$name' at $rule_defined_at. Config variable exists with a different type!\n"
								}
							}
						else
							{
							croak "Can't add named dependency '$name' at $rule_defined_at. Config variable with the same name already exists!\n" ;
							}
						}
					else
						{
						$node_config->Set
										(
										NAME => $name, VALUE => $dependency_definition,
										ATTRIBUTE => {TYPE => 'single', LOCATION => "$rule_defined_at"},
										FILE => $rule->{DEFINED_AT_FILE}, LINE => $rule->{DEFINED_AT_LINE}
										) ;
						}
					}
				elsif('ARRAY' eq ref $dependency_definition)
					{
					push @dependencies, @{$dependency_definition} ;
					if($node_config->Exists(NAME => $name))
						{
						my ($attribute, $attribute_exists) = $node_config->GetAttribute(NAME => $name) ;
						
						if($attribute_exists)
							{
							if('HASH' eq ref $attribute && $attribute->{TYPE} eq 'group')
								{
								my $new_value = join(' ', $node_config->Get(NAME => $name), @{$dependency_definition}) ;
								
								$node->GetConfig()->Set
													(
													NAME => $name, VALUE => $new_value,
													FILE => $rule->{DEFINED_AT_FILE}, LINE => $rule->{DEFINED_AT_LINE}
													) ;
								}
							else
								{
								croak "Can't add named dependency '$name' at $rule_defined_at. Config already exists with a different type!\n"
								}
							}
						else
							{
							croak "Can't add named dependency '$name' at $rule_defined_at. Config variable with the same name already exists!\n" ;
							}
						}
					else
						{
						$node->GetConfig()->Set
											(
											NAME => $name, VALUE => join(' ', @{$dependency_definition}),
											ATTRIBUTE => {TYPE => 'group', LOCATION => $rule_defined_at},
											FILE => $rule->{DEFINED_AT_FILE}, LINE => $rule->{DEFINED_AT_LINE},
											) ;
						}
					}
				elsif('CODE' eq ref $dependency_definition)
					{
					croak "'$rule_element_handler->{NAME}': code dependers are unimplemented!";
					# call  Dependencies_sub handlers
					}
				else
					{
					croak "Unexpected argument to '$rule_element_handler->{NAME}' at rule '$rule_name'!" ;
					}
				}
				
			my %added_dependencies = map {$_, 1} @{$node->GetDependencies()} ;
			
			for my $dependency (@dependencies)
				{
				croak "Circular dependency! at rule '$rule_name'\n" if $dependency eq $node_name ;
				
				# don't add the same dependency twice
				next if exists $added_dependencies{$dependency} ;
				$added_dependencies{$dependency}++ ;
				
				my ($is_new_node, $dependency_node) = $pbs->AddNode($dependency) ;
				
				$node->AddDependency($dependency, "$rule_name:$rule_defined_at") ;
				print "\tLinking '" . $node->GetName() . "' to node '$dependency.\n" unless $is_new_node ;
				}
				
			$node->AddMatch
				(
				AT => "$rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}" ,
				RULE => $rule->{NAME},
				ELEMENT => $rule_element_handler->{NAME},
				DATA => [@dependencies],
				) ;
				
			$node->MarkAsDepended($run_time_arguments{PACKAGE}) ;
			
			return(1) ;
			},
	) ;
	
#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'CONDITIONAL',
	TYPE => 'NORMAL',
	HELP => <<'EOH',
Take a condition and a list of rule elements to be activated if the condition is true.

AddRule
	NAME => 'abc',
	REGEX => qr/^abc$/,
	
	Conditional => 
		[
		1, 
		Conditional => 
			[
			0, 
			DEPENDENCIES => 'A',
			] ,
			
		DEPENDENCIES => 'B',
		],
EOH
	CHECK => 
		sub
			{
			my (%run_time_arguments) = @_ ;
			#~ use Data::TreeDumper ;
			#~ print DumpTree \%run_time_arguments ;
			
			my $rule = $run_time_arguments{RULE} ;
			my %rule = @$rule ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			croak "'$rule_element_handler->{NAME}' expects array as argument" unless 'ARRAY' eq ref $rule_element_handler_argument ;
			croak "'$rule_element_handler->{NAME}' expects condition and REHs" if scalar(@$rule_element_handler_argument) < 3 ;
			croak "'$rule_element_handler->{NAME}' expects condition and REHs" unless scalar(@$rule_element_handler_argument) % 2 ;
			
			my $rule_elements = GetRuleElements() ;
			#~ use Data::TreeDumper ;
			#~ print DumpTree $rule_elements ;
			
			for(my $i = 1 ; $i < $#{$rule_element_handler_argument} ; $i += 2)
				{
				my ($element_handler_name, $element_handler_argument) 
					= (uc $rule_element_handler_argument->[$i], $rule_element_handler_argument->[$i + 1]) ;
					
				croak "'$rule_element_handler->{NAME}': unknown rule element handler '$element_handler_name'!\n" unless exists $rule_elements->{$element_handler_name} ;
				
				if( $rule_elements->{$element_handler_name}{TYPE_INDEX} < $rule_elements->{$rule_element_handler->{NAME}}{TYPE_INDEX})
					{
					croak "Rule element '$element_handler_name' has earlier run time than element '$rule_element_handler->{NAME}' in rule '$rule{NAME}' at $rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}!\n" ;
					}
				
				if(exists $rule_elements->{$element_handler_name}{CHECK})
					{
					$rule_elements->{$element_handler_name}{CHECK}->
						(
						RULE_ELEMENT_HANDLER => $rule_elements->{$element_handler_name},
						RULE_ELEMENT_HANDLER_ARGUMENT => $element_handler_argument,
						RULE => $rule,
						);
					}
				}
			
			return(1) ;
			},
	SUB => 
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $node = $run_time_arguments{NODE} ;
			
			my $rule = $run_time_arguments{RULE} ;
			my $rule_name = $rule->{NAME} ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			#run the REHs on the node
			
			$node->AddMatch
				(
				AT => "$rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}" ,
				RULE => $rule_name,
				ELEMENT => $rule_element_handler->{NAME},
				DATA => $rule_element_handler_argument->[0],
				) ;
				
			if($rule_element_handler_argument->[0])
				{
				for(my $i = 1 ; $i < $#{$rule_element_handler_argument} ; $i += 2)
					{
					my ($element_handler_name, $element_handler_argument) 
						= (uc $rule_element_handler_argument->[$i], $rule_element_handler_argument->[$i + 1]) ;
						
					my $result = PBS2::Depend::RunRuleElementHandler
								(
								$run_time_arguments{PBS},
								$run_time_arguments{PACKAGE},
								$run_time_arguments{RULE_ELEMENTS},
								$element_handler_name,
								$element_handler_argument,
								$node,
								$rule,
								) ;
					
					unless($result)
						{
						carp "'$element_handler_name' stopped rule '$rule_name'!\n" ;
						last ;
						}
					}
				}
				
			return(1) ;
			},
	) ;

RegisterRuleElement
	(
	NAME => 'ALIAS',
	TYPE => 'NORMAL',
	HELP => q{Allows you to acces the node with another name.},
	CHECK =>
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $rule = $run_time_arguments{RULE} ;
			my %rule = @$rule ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			croak "'$rule_element_handler->{NAME}' expects a string as argument" unless defined $rule_element_handler_argument ;
			croak "'$rule_element_handler->{NAME}' expects a string as argument" unless '' eq ref $rule_element_handler_argument ;
			
			return(1) ;
			},
	SUB =>
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $pbs = $run_time_arguments{PBS} ;
			my $node = $run_time_arguments{NODE} ;
			
			my $rule = $run_time_arguments{RULE} ;
			my $rule_name = $rule->{NAME} ;
			my $rule_defined_at = "$rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}" ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			my ($already_aliased) = $pbs->AliasNode($node, $rule_element_handler_argument, $rule_defined_at) ;
			
			print  "'$node->{NAME}' has alias '$rule_element_handler_argument'\n" unless $already_aliased ;
			
			return(1) ;
			} ,
	) ;

#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'ALIAS_TO',
	TYPE => 'NORMAL',
	HELP => q{make the node point to another node.},
	CHECK =>
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $rule = $run_time_arguments{RULE} ;
			my %rule = @$rule ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			croak "'$rule_element_handler->{NAME}' expects a string as argument" unless defined $rule_element_handler_argument ;
			croak "'$rule_element_handler->{NAME}' expects a string as argument" unless '' eq ref $rule_element_handler_argument ;
			
			return(1) ;
			},
	SUB =>
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $pbs = $run_time_arguments{PBS} ;
			my $node = $run_time_arguments{NODE} ;
			
			my $rule = $run_time_arguments{RULE} ;
			my $rule_name = $rule->{NAME} ;
			my $rule_defined_at = "$rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}" ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			my ($already_aliased) = $pbs->AliasNodeTo($node, $rule_element_handler_argument, $rule_defined_at) ;
			
			print  "'$rule_element_handler_argument' has alias '$node->{NAME}'\n" unless $already_aliased ;
			
			#~ print GetNode($rule_element_handler_argument) . ' <=> ' . GetNode($node->{NAME}) . "\n\n" ;
			
			return(1) ;
			} ,
	) ;
	
#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'TRIGGER',
	TYPE => 'NORMAL',
	HELP => q{starts another build.},
	CHECK =>
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $rule = $run_time_arguments{RULE} ;
			my %rule = @$rule ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			if
				(
				   defined $rule_element_handler_argument
				&& 'HASH' eq ref $rule_element_handler_argument
				&& exists $rule_element_handler_argument->{ROOT_NODE}
				&& exists $rule_element_handler_argument->{PBSFILE}
				&& exists $rule_element_handler_argument->{PACKAGE}
				)
				{
					#OK
				}
			else
				{
				croak "'$rule_element_handler->{NAME}' expects a {ROOT_NODE, PBSFILE, PACKAGE, PBS_CONFIG} as argument\n" ;
				}
				
			return(1) ;
			},
	SUB =>
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $pbs = $run_time_arguments{PBS} ;
			my $node = $run_time_arguments{NODE} ;
			
			my $rule = $run_time_arguments{RULE} ;
			my $rule_name = $rule->{NAME} ;
			my $rule_defined_at = "$rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}" ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			#~ ##my ($already_aliased) = AliasNode($node, $rule_element_handler_argument, $rule_defined_at) ;
			
			#~ ##print  "Aliasing '$node->{NAME}' to '$rule_element_handler_argument'\n" unless $already_aliased ;
			
			my $root_node = $pbs->GetNode($rule_element_handler_argument->{ROOT_NODE}) ;
			
			if(! defined $root_node || ! $root_node->IsDepended())
				{
				$pbs->Depend
					(
					PBSFILE => $rule_element_handler_argument->{PBSFILE},
					PACKAGE => $rule_element_handler_argument->{PACKAGE},
					ROOT_NODE => $rule_element_handler_argument->{ROOT_NODE},
					)  ;
				}
				
			return(1) ;
			} ,
	) ;

#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'IMPORT_ELEMENT',
	TYPE => 'NORMAL',
	HELP => q{loads a file an run specific elements.},
	CHECK =>
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $rule = $run_time_arguments{RULE} ;
			my %rule = @$rule ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			croak "'$rule_element_handler->{NAME}' expects an array ref with two strings as argument" unless 'ARRAY' eq ref $rule_element_handler_argument ;
			
			croak "'$rule_element_handler->{NAME}' expects a string as argument" unless defined $rule_element_handler_argument->[0] ;
			croak "'$rule_element_handler->{NAME}' expects a string as argument" unless '' eq ref $rule_element_handler_argument->[0] ;
			
			croak "'$rule_element_handler->{NAME}' expects a string as argument" unless defined $rule_element_handler_argument->[1] ;
			croak "'$rule_element_handler->{NAME}' expects a string as argument" unless '' eq ref $rule_element_handler_argument->[1] ;
			
			return(1) ;
			},
	SUB =>
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $node = $run_time_arguments{NODE} ;
			
			my $rule = $run_time_arguments{RULE} ;
			my $rule_name = $rule->{NAME} ;
			my $rule_defined_at = "$rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}" ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			my ($element, $file) = @{$rule_element_handler_argument} ;
			
			$run_time_arguments{PBS}->LoadFileInPackage($file, 'huho') ;
			
			my $result ; # loaded element might stop the rule run
			
			{
			no strict ;
			my $function_name = $rule_element_handler_argument->[0] ;
			
			#Todo: generate temporary package
			
			my ($element, $argument) = eval "huho::->$function_name()" ;
			
			#~ print "huho::$function_name => ($element, $argument)\n" ;
			
			if($@ || !defined $element || ! defined $argument)
				{
				croak "Error: '$rule_element_handler->{NAME}' running '$element' from '$file' at rule '$rule_name' at '$rule_defined_at':\n\t$@\n" ;
				}
			else
				{
				$result = PBS2::Depend::RunRuleElementHandler
							(
							$run_time_arguments{PBS},
							$run_time_arguments{PACKAGE},
							$run_time_arguments{RULE_ELEMENTS},
							$element,
							$argument,
							$node,
							$rule,
							) ;
				}
			}
			
			#Todo: remove the package
			
			return($result) ;
			} ,
	) ;
	
#-------------------------------------------------------------------------------------------

RegisterRuleElement
	(
	NAME => 'NOISY_RUN',
	TYPE => 'NORMAL',
	HELP => q{Makes the rule run noisy. Passing "2" as argument will dump the rule definition.},
	CHECK =>
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $rule = $run_time_arguments{RULE} ;
			my %rule = @$rule ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			croak "'$rule_element_handler->{NAME}' expects a scalar as argument" unless defined $rule_element_handler_argument ;
			croak "'$rule_element_handler->{NAME}' expects a scalar as argument" unless '' eq ref $rule_element_handler_argument ;
			
			return(1) ;
			},
	SUB =>
		sub
			{
			my (%run_time_arguments) = @_ ;
			
			my $node = $run_time_arguments{NODE} ;
			
			my $rule = $run_time_arguments{RULE} ;
			my $rule_name = $rule->{NAME} ;
			my $rule_defined_at = "$rule->{DEFINED_AT_FILE}:$rule->{DEFINED_AT_LINE}" ;
			
			my $rule_element_handler = $run_time_arguments{RULE_ELEMENT_HANDLER} ;
			my $rule_element_handler_argument = $run_time_arguments{RULE_ELEMENT_HANDLER_ARGUMENT} ;
			
			print "**** Running '$rule_name' defined '$rule_defined_at' on node '" . $node->GetName() . "' ****\n" ;
			
			if(2 == $rule_element_handler_argument)
				{
				use Data::TreeDumper ;
				print DumpTree($rule, 'Rule definition:', INDENTATION => "\t") ;
				}
				
			return(1) ;
			} ,
	) ;	
	
#-------------------------------------------------------------------------------------------

