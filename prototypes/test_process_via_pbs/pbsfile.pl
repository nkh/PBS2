=head1 PBSFILE USER HELP

building a test run framework on top of pbs

some tests run in parallel and maybe on different hardware

=cut

my $process_pid ;

AddRule [VIRTUAL], 'all', [ 'all' => 'need_process_to_be_running', 'need_process_to_be_started', 'wait_for_process_to_end']
	=>BuildOk("all done") ;

AddRule [VIRTUAL, FORCED], 'r1', ['start_process']
	=> StartProcess('./background_process' => \$process_pid) ;

AddRule [VIRTUAL], 'r2', ['wait_for_process_to_end' => 'start_process']
	=> WaitForProcessToEnd(\$process_pid) ;

AddRule [VIRTUAL], 'r3', ['need_process_to_be_started' => 'start_process']
	=> "sleep 2" ;

AddRule [VIRTUAL], 'r4', ['need_process_to_be_running' => 'need_process_to_be_started','start_process']
	=> ProcessIsRunning(\$process_pid) ;


# ----------------------------------------------------------------------------

use POSIX ":sys_wait_h";
use Parallel::Jobs qw(start_job watch_jobs);

sub StartProcess
{
my ($process_name, $process_pid) = @_ ;

return sub
	{
	$$process_pid = Parallel::Jobs::start_job($process_name) or die "error starting '$process_name': $! $@\n";
	PrintDebug "process '$process_name' pid = $$process_pid\n" ;
	return(1, 'process started') ;
	};
}

sub ProcessIsRunning
{
my ($pid) = @_;

return sub
	{
	#PrintDebug "Checking if pid '$$pid' is still running.\n" ;

	my $kid ;
	$kid = waitpid($$pid, WNOHANG);
			
	
	return($kid == 0, 'process is running') ;
	};
}

sub WaitForProcessToEnd
{
my ($pid) = @_;

return sub
	{
	#PrintDebug "wait for pid '$$pid' to end.\n" ;

	my $kid ;
	do {
	$kid = waitpid($$pid, WNOHANG);
	} while $kid <= 0;

	return(1, 'process ended') ;
	};
}

