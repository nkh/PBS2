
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

