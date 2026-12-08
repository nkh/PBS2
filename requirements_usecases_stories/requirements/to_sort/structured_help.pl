use Data::TreeDumper ;
use Tie::IxHash ;

sub ordered
{
use Tie::IxHash ;
tie my %hash, 'Tie::IxHash' => @_ ;
return \%hash ;
}


my $flags_and_help = 
	ordered
	help =>
		ordered
		(
		'-h|help' => 'Displays this help.',
		'-hs|help_switch=s'  => 'Displays help for the given switch.',
		'-hnd|help_narrow_display' => 'Writes the flag name and its explanation on separate lines.',
		'-generate_bash_completion_script' => 'Output a bash completion script and exits.',

		'-pp|pbsfile_pod'  =>  <<'EOH',

Pod declared with "=for PBS =pod_formating title" is extracted when option is set

=for PBS =head1 Targets\n"

=item * all

=item * debug

=cut 
EOH
		pod =>
			{
			'-pbs2pod' => 'Extracts the pod contained in the Pbsfile (except user documentation POD).',
			'-raw_pod' => '-pbsfile_pod or -pbs2pod is dumped in raw pod format.',
			'-d|display_pod_documenation:s' => 'Interactive PBS documentation display and search.',
			},

		wizards =>
			{
			'-w|wizard:s' =>	'Starts a wizard.',
			'-wi|display_wizard_info' => 'Shows Informatin about the found wizards.',
			'-wh|display_wizard_help' => 'Tell the choosen wizards to show help.'
			},
		),
	colors =>
		ordered
		(
		'-no_colorization' => 'Removes colors from output. Usefull when redirecting to a file.',
		'-c|colorize' => <<EOT ,

If Term::AnsiColor is installed on your system, use this switch to 
colorize PBS output.

PBS has default colors but colorization is not turned on by default.

Colors can be defined through switches (try pbs -h | grep color) or 
by setting you colors in the environement variable 'PBS_FLAGS', ex:
	export PBS_FLAGS='-c -ci green -ci2 blink green -cw yellow'

Recognized colors are :
	'bold'   
	'dark'  
	...
Check 'Term::AnsiColor' for more information. 
EOT
		'element colors' =>
			{
			'-ce|color_error=s'  => 'Set the error color.',
			'-cw|color_warning=s' => 'Set the warning color.',
			},
		),
	;


sub color_levels
{
use Term::ANSIColor qw(:constants) ;

my @colors = map
                {
                Term::ANSIColor::color($_) ;
                }
                (
                  'red'
                , 'green'
                , 'yellow'
                , 'blue'
                , 'magenta'
                , 'cyan'
                ) ;

my $level   = shift ;

return Term::ANSIColor::color('blue'), Term::ANSIColor::color('reset') ;
}

sub ColorLabel
{
my ($tree, $level, $path, $nodes_to_display, $setup) = @_ ;

if('HASH' eq ref $tree)
        {
        my @keys_to_dump ;

        for my $key_name (keys %$tree)
                {
		if ($key_name =~ m/^-/)
			{

                	$key_name = [ $key_name, Term::ANSIColor::color('yellow') . $key_name . Term::ANSIColor::color('reset') ] ;
			}
		else
			{

                	$key_name = [ $key_name, Term::ANSIColor::color('green') . $key_name . Term::ANSIColor::color('reset') ] ;
			}

                push @keys_to_dump, $key_name ;
                }

        return ('HASH', undef, @keys_to_dump) ;
        }

return (Data::TreeDumper::DefaultNodesToDisplay($tree)) ;
}

print DumpTree $flags_and_help, 'options',
	DISPLAY_ADDRESS => 0,
	USE_ASCII => 0,
	COLOR_LEVELS => \&color_levels,
	REPLACEMENT_LIST => [],
	FILTER => \&ColorLabel
	;


