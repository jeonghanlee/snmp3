#!/usr/bin/env perl
# Negative-control runner: each row of tests/rewrite/mutations/controls.json removes one rule from the shipped
# support code. The runner makes the edited copy of the row's sources, builds the defective products with the
# compiler arguments of an identified sanitizer build, runs the row's real-path cell against them and records one
# outcome per row:
#   Killed      the run is admissible and the row's detection holds: its named check failed, or its cell failed for a
#               row without a named check, or for a base row its expected line is in the record diagnostics;
#   Survived    the run is admissible and the detection does not hold;
#   Incomplete  no judgment: a build failure, a time bound, a reference that does not pass the row's check, a
#               defective library that is not the one loaded, or a run that the rules of its group do not admit.
# Other failures of an admissible run are recorded and not judged. An Incomplete row runs again once, alone, with
# its reference run again.
#
# Rules of admission by group (the rules of the former harness test_record_controls.py):
#   base      the run loaded the defective library and was not force-cleaned; stale-generation also needs its
#             cleanup event and its required checks passed. No reference run.
#   d7        (component, qualification, lifecycle, record, recovery, wire, configuration, reply-driven and native cells)
#             a reference run per kind, cell and mode on the unchanged products passes the row's check (or its cell
#             for a row without a check), without abort, forced cleanup or a missing stop event; the defective
#             library is the one the test program resolves; the run is not aborted or force-cleaned and shows its
#             stop event; repeat-detach, live-dtype and support-transition add their completion rules.
#   require   a row may name checks of its cell that must pass in its run (the parts of the cell before the
#             removed rule acts); a run in which one does not pass is Incomplete.
#   shutdown, startup
#             the reference passes, loads the shipped library, completes its phases and passes the row's check; the
#             run loads the defective library and completes its phases; Killed needs exit status 1 and the row's
#             check failed exactly once.
#
# usage: controls.pl --build-receipt FILE --output NEW_DIRECTORY [--table FILE] [--phase preflight|thread]
#                    (--id ID ... | --group GROUP | --changed FILE ... | --all)
# --changed takes paths relative to the repository root, or absolute paths inside it.
# exit status: 0 every selected row Killed, or --changed touched no row; 1 a row Survived or Incomplete; 2 usage,
# table or receipt error
# Language level: Perl 5.26, core modules only.
use strict;
use warnings;
use Cwd qw(abs_path);
use Digest::SHA;
use File::Basename qw(basename dirname);
use Getopt::Long qw(GetOptions);
use JSON::PP;
use POSIX qw(WNOHANG);
use Time::HiRes qw(sleep time);

my $ROOT = abs_path(dirname(abs_path(__FILE__)) . '/../..');
my $DEFAULT_TABLE = "$ROOT/tests/rewrite/mutations/controls.json";
my %TIMEOUT = (build => 120, base => 60, d7 => 900, shutdown => 120, startup => 120);
my %TEST_PROGRAM = (component => 'snmp3SchedulerTest', qualification => 'snmp3QualificationTest',
                    record => 'snmp3RecordTest', lifecycle => 'snmp3LifecycleTest', recovery => 'snmp3Ioc',
                    wire => 'snmp3IpcTest', configuration => 'snmp3ConfigTest', 'reply-driven' => 'snmp3Ioc',
                    native => 'snmp3NativeTest');
my %STOP_EVENT = ('stop-queued' => 'stop_queued', 'stop-inflight' => 'stop_inflight',
                  'stop-enqueue-failed' => 'stop_enqueue_failed', 'stop-downstream' => 'stop_downstream',
                  'live-detach' => 'live_detach', 'repeat-detach' => 'repeat_detach', 'live-dtype' => 'dtype',
                  'support-transition' => 'support');
my %ALL_RECEIPTS = map { $_ => 1 } qw(repeat-detach live-dtype support-transition);
# The record cases of d7 rows that test_records.bash runs. The matrix judges them with records.pl, so their rows run
# the same cell; the other record cases run test_records.py.
my %SHELL_RECORD = map { $_ => 1 } qw(deadline-queue live-detach rebuild repeat-detach stop-enqueue-failed stop-inflight
                                      stop-queued wake-loop reply-time);
my @REPEAT_REQUIRED = qw(records:return sanitizer-diagnostics-absent secret-sentinels-absent IOC-native-free
                         repeat-detach-events record-response-drop:normal-stop agent-ipv4-1:normal-stop);
my @STALE_REQUIRED = qw(stale-record-helper-cleanup stale-record-real-frame-fault stale-response:normal-stop
                        agent-ipv4-1:normal-stop secret-sentinels-absent sanitizer-diagnostics-absent);
my @SHUTDOWN_REQUIRED = qw(retained-actual-IOC-ready retained-actual-Base-shutdown-order
    retained-no-watchdog-or-isolated-free retained-all-child-receipts-clean sanitizer-diagnostics-absent
    secret-sentinels-absent retained-IOC-native-free retained-worker-reaped retained-actual-owned-worker
    retained-exit-before-deadlines retained-both-CA-records-active retained-pending-before-exit
    retained-native-retired-before-exit retained-two-queued-before-exit retained-real-GET-SET-responses);
my @SHUTDOWN_PHASES = qw(prepared queued AtShutdown AfterCloseLinks AfterStopCallback AfterShutdown restart);
my @STARTUP_REQUIRED = qw(startup-phase-inventory startup-two-contexts-before-runtime startup-rejection-diagnostics
    startup-real-shutdown-order startup-no-isolated-cleanup startup-all-child-receipts-clean startup-IOC-native-free
    sanitizer-diagnostics-absent secret-sentinels-absent);
my @STARTUP_THREAD_REQUIRED = qw(startup-trace-complete startup-parent-limit-preserved startup-thread-limit-restored
    startup-real-kernel-thread-refusal);
my $JSON = JSON::PP->new->canonical->pretty;

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "controls: $error";
    $status = 2;
};
exit $status;

sub main {
    my %option = (id => [], changed => []);
    GetOptions(\%option, 'build-receipt=s', 'output=s', 'table=s', 'phase=s', 'id=s@', 'group=s', 'changed=s@',
               'all', 'help') or return usage();
    if ($option{help}) { print usage_text(); return 0; }
    defined $option{'build-receipt'} && defined $option{output} or return usage();
    my $selectors = (@{$option{id}} ? 1 : 0) + (defined $option{group} ? 1 : 0) + (@{$option{changed}} ? 1 : 0)
                    + ($option{all} ? 1 : 0);
    $selectors == 1 or return usage();
    !defined $option{phase} || $option{phase} =~ /^(?:preflight|thread)$/ or return usage();
    my $table_path = abs_path($option{table} // $DEFAULT_TABLE) // die "table not found\n";
    my $rows = read_json($table_path)->{mutations};
    ref $rows eq 'ARRAY' or die "table has no mutations list\n";
    my @selected = select_rows($rows, \%option);
    if (!@selected && @{$option{changed}}) {
        print "no row touches the given files\n";
        return 0;
    }
    @selected or die "no row selected\n";
    my $receipt_path = abs_path($option{'build-receipt'}) // die "build receipt not found\n";
    my $jobs = verify_receipt($receipt_path);
    -e $option{output} and die "output exists: $option{output}\n";
    mkdir $option{output}, 0700 or die "cannot create $option{output}: $!\n";
    my $output = abs_path($option{output});
    my %context = (output => $output, jobs => $jobs, original => dirname($jobs->{'libsnmp3.so'}{argv}[-1]),
                   references => {});
    my @units;
    for my $row (@selected) {
        my @phases = $row->{group} eq 'startup' ? (defined $option{phase} ? ($option{phase}) : qw(preflight thread))
                                                : (undef);
        push @units, map { { row => $row, phase => $_ } } @phases;
    }
    my @results;
    for my $unit (@units) {
        my $result = run_unit(\%context, $unit, 1);
        if ($result->{outcome} eq 'Incomplete') {
            my $again = run_unit(\%context, $unit, 2);
            $again->{first_attempt} = $result;
            $result = $again;
        }
        push @results, $result;
        write_summary($output, \@results, scalar(@units), $table_path, $receipt_path);
        printf "%-10s %s%s\n", $result->{outcome}, $result->{id}, defined $result->{phase} ? " ($result->{phase})" : '';
    }
    my %count;
    $count{$_->{outcome}}++ for @results;
    printf "Killed %d  Survived %d  Incomplete %d  of %d: %s\n", $count{Killed} // 0, $count{Survived} // 0,
           $count{Incomplete} // 0, scalar(@results), "$output/results.json";
    return (($count{Killed} // 0) == @results) ? 0 : 1;
}

sub usage_text {
    return "usage: controls.pl --build-receipt FILE --output NEW_DIRECTORY [--table FILE] [--phase preflight|thread]\n"
         . "                   (--id ID ... | --group GROUP | --changed FILE ... | --all)\n";
}

sub usage { print STDERR usage_text(); return 2; }

sub select_rows {
    my ($rows, $option) = @_;
    my %by_id = map { $_->{id} => $_ } @$rows;
    if (@{$option->{id}}) {
        return map { $by_id{$_} // die "unknown row: $_\n" } @{$option->{id}};
    }
    return grep { $_->{group} eq $option->{group} } @$rows if defined $option->{group};
    if (@{$option->{changed}}) {
        my %changed = map { my $path = $_; $path =~ s{^\Q$ROOT\E/}{}; ($path => 1) } @{$option->{changed}};
        return grep { my $row = $_; grep { $changed{$_->{file}} } all_edits($row) } @$rows;
    }
    return @$rows;
}

sub all_edits {
    my ($row) = @_;
    return @{$row->{edits}}, map { @$_ } values %{$row->{phase_edits} // {}};
}

# The sanitizer build receipt names one job per product; every product and source must still have its recorded
# SHA-256, so a defective product differs from the reference only by the row's edits.
sub verify_receipt {
    my ($path) = @_;
    my $jobs = read_json($path)->{products};
    ref $jobs eq 'ARRAY' or die "build receipt has no products\n";
    my %by_name;
    for my $job (@$jobs) {
        my $product = $job->{argv}[-1];
        $job->{returncode} == 0 && digest($product) eq $job->{product_sha256}
            or die "sanitizer product receipt mismatch: $product\n";
        for my $source (sort keys %{$job->{sources}}) {
            digest($source) eq $job->{sources}{$source} or die "sanitizer source receipt mismatch: $source\n";
        }
        $by_name{basename($product)} = $job;
    }
    $by_name{'libsnmp3.so'} or die "build receipt has no libsnmp3.so\n";
    return \%by_name;
}

sub run_unit {
    my ($context, $unit, $attempt) = @_;
    my ($row, $phase) = @$unit{qw(row phase)};
    my $name = $row->{id} . (defined $phase ? "-$phase" : '') . ($attempt > 1 ? "-attempt$attempt" : '');
    my $item = "$context->{output}/$name";
    mkdir $item, 0700 or die "cannot create $item: $!\n";
    my %result = (id => $row->{id}, phase => $phase, group => $row->{group}, kind => $row->{kind},
                  cell => $row->{cell}, check => $row->{check}, attempt => $attempt);
    my $outcome = eval {
        my $defective = build_defective($context, $row, $phase, $item, \%result);
        judge($context, $row, $phase, $item, $defective, \%result);
    };
    if (!defined $outcome) {
        my $error = $@;
        chomp $error;
        @result{qw(outcome reason)} = ('Incomplete', $error);
    } else {
        @result{qw(outcome reason)} = @$outcome;
    }
    write_json("$item/result.json", \%result);
    return \%result;
}

# Applies the row's edits (the phase overrides replace the edits of their phase), each old text exactly once in
# its file, writes the edited copies and mutation.json, links every unchanged product and builds the products of
# the row with the receipt's compiler arguments. Returns the path of the defective support library.
sub build_defective {
    my ($context, $row, $phase, $item, $result) = @_;
    my $edits = defined $phase && $row->{phase_edits}{$phase} ? $row->{phase_edits}{$phase} : $row->{edits};
    my (%text, @order);
    for my $edit (@$edits) {
        my $path = "$ROOT/$edit->{file}";
        if (!exists $text{$path}) { $text{$path} = read_file($path); push @order, $path; }
        my $count = () = $text{$path} =~ /\Q$edit->{old}\E/g;
        $count == 1 or die "table guard: old text found $count times in $edit->{file} ($row->{id})\n";
        my $at = index($text{$path}, $edit->{old});
        substr($text{$path}, $at, length $edit->{old}) = $edit->{new};
    }
    my (%replacement, @files);
    for my $path (@order) {
        my $copy = "$item/" . basename($path);
        write_file($copy, $text{$path});
        digest($copy) ne digest($path) or die "table guard: the copy of $path equals the source ($row->{id})\n";
        $replacement{$path} = $copy;
        push @files, { source => $path, original_sha256 => digest($path), mutated_sha256 => digest($copy) };
    }
    write_json("$item/mutation.json", { id => $row->{id}, phase => $phase, edits => $edits, files => \@files });
    $result->{files} = \@files;
    my $products = "$item/products";
    mkdir $products, 0700 or die "cannot create $products: $!\n";
    my %rebuilt = map { $_ => 1 } @{$row->{products}};
    opendir(my $directory, $context->{original}) or die "cannot read $context->{original}: $!\n";
    # A shared library is copied, not linked: the supervisor gives its worker the directories of the real paths of
    # the worker's libraries, so a link would put the directory of the unchanged products, with its own copy of a
    # rebuilt library, on the library path of the worker.
    for my $entry (sort grep { !/^\.\.?$/ } readdir $directory) {
        next if $rebuilt{$entry};
        if ($entry =~ /\.so(?:\.|$)/) {
            write_file("$products/$entry", read_file("$context->{original}/$entry"));
            chmod((stat "$context->{original}/$entry")[2] & 07777, "$products/$entry") or die "cannot chmod $entry: $!\n";
        } else {
            symlink("$context->{original}/$entry", "$products/$entry") or die "cannot link $entry: $!\n";
        }
    }
    closedir $directory;
    for my $product (@{$row->{products}}) {
        my $job = $context->{jobs}{$product} // die "build receipt has no job for $product\n";
        compile($job, $context->{original}, $products, \%replacement, $item);
    }
    my $defective = "$products/libsnmp3.so";
    $result->{defective_sha256} = digest($defective);
    return $defective;
}

sub compile {
    my ($job, $original, $products, $replacement, $item) = @_;
    my @argv = map { $_ eq "-L$original" ? "-L$products" : $_ } @{$job->{argv}};
    @argv = map { $replacement->{$_} // $_ } @argv;
    my $product = "$products/" . basename($argv[-1]);
    $argv[-1] = $product;
    my $stem = "$item/" . basename($product) . '.build';
    my $code = run_bounded(\@argv, "$stem.stdout", "$stem.stderr", $TIMEOUT{build}, undef);
    my %receipt = (argv => \@argv, returncode => $code);
    $receipt{product_sha256} = digest($product) if defined $code && $code == 0;
    write_json("$stem.json", \%receipt);
    defined $code or die "build of " . basename($product) . " exceeded its time bound\n";
    $code == 0 or die "build of " . basename($product) . " failed with status $code\n";
    return $product;
}

sub judge {
    my ($context, $row, $phase, $item, $defective, $result) = @_;
    return judge_base($row, $item, $defective, $result) if $row->{group} eq 'base';
    return judge_d7($context, $row, $item, $defective, $result) if $row->{group} eq 'd7';
    return judge_lifecycle($context, $row, $phase, $item, $defective, $result);
}

sub judge_base {
    my ($row, $item, $defective, $result) = @_;
    my $run = "$item/run";
    my $code = run_bounded(['python3', "$ROOT/tests/rewrite/test_records.py", '--case', $row->{cell}, '--products',
                            dirname($defective), '--sanitizers', '--output', $run],
                           "$item/driver.stdout", "$item/driver.stderr", $TIMEOUT{base}, undef);
    $result->{returncode} = $code;
    return ['Incomplete', 'the record driver exceeded its time bound'] if !defined $code;
    -f "$run/records.receipt.json" or return ['Incomplete', 'the record driver left no receipt'];
    my $receipt = read_json("$run/records.receipt.json");
    my $loaded = (($receipt->{loaded_libraries} // {})->{abs_path($defective)} // '') eq digest($defective);
    my $line = index(read_file("$run/records.stderr"), $row->{expect_line}) >= 0;
    my $summary = -f "$run/results.json" ? read_json("$run/results.json") : { checks => [] };
    $result->{failed_checks} = failed_rows($summary->{checks});
    return ['Incomplete', 'the defective library was not the one loaded'] if !$loaded;
    return ['Incomplete', 'the record run was force-cleaned'] if $receipt->{forced_cleanup};
    if ($row->{id} eq 'stale-generation') {
        my @cleanup = grep { ($_->{event} // '') eq 'record_ipc_cleanup' } @{read_json("$run/record-observations.json")};
        my %required = map { $_ => 1 } @STALE_REQUIRED;
        my @rows = grep { $required{$_->{name} // ''} } @{$summary->{checks} // []};
        my $required = !$summary->{aborted} && @cleanup == 1 && json_true($cleanup[0]{passed}) &&
                       @rows == keys %required && !grep { !json_true($_->{passed}) } @rows;
        return ['Incomplete', 'the stale-generation cleanup or its required checks did not pass'] if !$required;
    }
    return ['Killed', 'the expected line is in the record diagnostics']
        if $code == 1 && $receipt->{returncode} == 1 && $line;
    return ['Survived', 'the expected line is not in the record diagnostics'] if !$line;
    return ['Incomplete', "the expected line appeared with driver status $code and record status $receipt->{returncode}"];
}

sub judge_d7 {
    my ($context, $row, $item, $defective, $result) = @_;
    my ($kind, $cell, $mode, $check) = @$row{qw(kind cell mode check)};
    my $key = join '/', $kind, $cell, $mode // '';
    my $suffix = $result->{attempt} > 1 ? "-attempt$result->{attempt}" : '';
    delete $context->{references}{$key} if $suffix;
    my $reference = $context->{references}{$key} //= run_cell($kind, $cell, $mode, $context->{original},
        "$context->{output}/reference-" . join('-', grep { defined } $kind, $cell, $mode) . $suffix);
    my $outcome = run_cell($kind, $cell, $mode, dirname($defective), "$item/cell");
    @$result{qw(returncode failed_checks)} = @$outcome{qw(returncode failed_checks)};
    $result->{reference} = $reference->{directory};
    return ['Incomplete', 'the reference cell exceeded its time bound'] if !defined $reference->{returncode};
    return ['Incomplete', 'the cell exceeded its time bound'] if !defined $outcome->{returncode};
    my $reference_ok = admissible_cell($reference) &&
        (defined $check ? !grep { $_ eq $check } @{$reference->{failed_names}} : $reference->{returncode} == 0);
    if ($ALL_RECEIPTS{$cell}) {
        $reference_ok &&= $reference->{returncode} == 0 && unique_check($reference->{checks}, $check, 1);
    }
    my $program = "$item/products/$TEST_PROGRAM{$kind}";
    my $loaded = resolved_support($program) eq abs_path($defective);
    if ($ALL_RECEIPTS{$cell}) {
        $loaded &&= (($outcome->{loaded_libraries} // {})->{abs_path($defective)} // '') eq digest($defective);
    }
    return ['Incomplete', 'the reference does not pass the check of the row'] if !$reference_ok;
    return ['Incomplete', 'the defective library was not the one loaded'] if !$loaded;
    return ['Incomplete', 'the cell aborted, was force-cleaned or showed no stop event'] if !admissible_cell($outcome);
    for my $name (@{$row->{require} // []}) {
        unique_check($outcome->{checks}, $name, 1) or return ['Incomplete', "the required check $name did not pass"];
    }
    if ($cell eq 'repeat-detach') {
        all_passed($outcome->{checks}, @REPEAT_REQUIRED)
            or return ['Incomplete', 'a required check of repeat-detach did not pass'];
    }
    if ($cell eq 'live-dtype' || $cell eq 'support-transition') {
        my $shipped = "$context->{original}/libsnmp3.so";
        my $reference_loaded = (($reference->{loaded_libraries} // {})->{abs_path($shipped)} // '') eq digest($shipped);
        my $complete = $cell eq 'live-dtype' ? \&dtype_completed : sub { support_completed($_[0], $mode) };
        ($reference_loaded && $complete->($reference) && $complete->($outcome))
            or return ['Incomplete', "the $cell reference or run did not complete"];
        return ['Killed', "$check failed once with status 1"]
            if $outcome->{returncode} == 1 && unique_check($outcome->{checks}, $check, 0);
        return ['Survived', "$check passed"] if unique_check($outcome->{checks}, $check, 1);
        return ['Incomplete', "$check is not one judged row with status 1"];
    }
    if (!defined $check) {
        return ['Killed', "the cell failed with status $outcome->{returncode}"] if $outcome->{returncode} != 0;
        return ['Survived', 'the cell passed'];
    }
    return ['Incomplete', "the cell ended with status $outcome->{returncode}"] if $outcome->{returncode} !~ /^[01]$/;
    my $failed = grep { $_ eq $check } @{$outcome->{failed_names}};
    return ['Killed', "$check failed"] if $failed && $outcome->{returncode} != 0;
    return ['Incomplete', "$check failed in a cell that ended with status 0"] if $failed;
    return ['Survived', "$check passed"];
}

sub admissible_cell {
    my ($outcome) = @_;
    return !$outcome->{aborted} && !$outcome->{forced_cleanup} && $outcome->{observed};
}

# Runs one real-path cell against a product directory and returns its observable outcome.
sub run_cell {
    my ($kind, $cell, $mode, $products, $directory) = @_;
    mkdir $directory, 0700 or die "cannot create $directory: $!\n";
    my @argv;
    if ($kind eq 'component') { @argv = ("$products/snmp3SchedulerTest", $cell); }
    elsif ($kind eq 'lifecycle') { @argv = ("$products/snmp3LifecycleTest", $cell); }
    elsif ($kind eq 'qualification') {
        @argv = ('python3', "$ROOT/tests/rewrite/test_qualification.py", '--cases', $cell, '--products', $products,
                 '--output', "$directory/run", '--sanitizers');
    } elsif ($kind eq 'record' && $SHELL_RECORD{$cell}) {
        @argv = ('bash', "$ROOT/tests/rewrite/test_records.bash", '--case', $cell, '--products', $products,
                 '--output', "$directory/run", '--sanitizers');
    } elsif ($kind eq 'recovery') {
        @argv = ('bash', "$ROOT/tests/rewrite/test_recovery.bash", '--only', $cell, '--products', $products,
                 '--output', "$directory/run");
    } elsif ($kind eq 'wire') { @argv = ("$products/snmp3IpcTest"); }
    elsif ($kind eq 'configuration') {
        @argv = ('bash', "$ROOT/tests/rewrite/test_config.bash", '--base', base_directory(), '--products', $products,
                 '--output', "$directory/run");
    } elsif ($kind eq 'native') {
        @argv = ('python3', "$ROOT/tests/rewrite/test_native.py", '--phase', $cell, '--products', $products,
                 '--output', "$directory/run");
    } elsif ($kind eq 'reply-driven') {
        @argv = ('bash', "$ROOT/tests/rewrite/test_reply_driven.bash", '--only', $cell, '--products', $products,
                 '--output', "$directory/run");
    } else {
        @argv = ('python3', "$ROOT/tests/rewrite/test_records.py", '--case', $cell, '--products', $products,
                 '--output', "$directory/run", '--sanitizers');
    }
    push @argv, '--support-mode', $mode if defined $mode;
    # The recovery and the reply-driven cell start their IOC under stdbuf, whose preloaded library comes before the ASan runtime.
    my %environment = (ASAN_OPTIONS => 'detect_leaks=0:abort_on_error=1' .
                                       ($kind =~ /^(?:recovery|reply-driven)$/ ? ':verify_asan_link_order=0' : ''),
                       UBSAN_OPTIONS => 'halt_on_error=1:print_stacktrace=1');
    my $code = run_bounded(\@argv, "$directory/cell.stdout", "$directory/cell.stderr", $TIMEOUT{d7}, \%environment);
    my %outcome = (directory => $directory, returncode => $code, checks => [], failed_names => [],
                   failed_checks => [], aborted => 0, loaded_libraries => {});
    my $run = "$directory/run";
    if (-f "$run/results.json") {
        my $data = read_json("$run/results.json");
        $outcome{checks} = $data->{checks} // [];
        $outcome{loaded_libraries} = $data->{loaded_libraries} // {};
        $outcome{aborted} = $data->{aborted} ? 1 : 0;
        my @failed = @{failed_rows($outcome{checks})};
        for my $nested (sort glob("$run/*/results.json")) {
            my $inner = read_json($nested);
            push @failed, @{failed_rows($inner->{checks} // [])};
            $outcome{aborted} ||= $inner->{aborted} ? 1 : 0;
        }
        $outcome{failed_checks} = \@failed;
        $outcome{failed_names} = [map { $_->{name} } @failed];
    }
    # The frame test ends at its first failed check and names it; a failure without a name shows nothing about a check.
    if ($kind eq 'wire') {
        $outcome{failed_names} = [read_file("$directory/cell.stderr") =~ /^FAIL (\S+)$/mg];
        $outcome{failed_checks} = [map { { name => $_, passed => JSON::PP::false } } @{$outcome{failed_names}}];
        $outcome{aborted} = 1 if ($code // 1) != 0 && !@{$outcome{failed_names}};
    }
    my $pattern = $ALL_RECEIPTS{$cell} ? '*.receipt.json' : 'records*.receipt.json';
    my @forced = grep { read_json($_)->{forced_cleanup} } sort glob("$run/$pattern");
    # test_records.bash keeps the status and the forced end of the record program in records*.rc, not in a receipt.
    push @forced, grep { (split ' ', read_file($_))[1] } sort glob("$run/records*.rc") if $kind eq 'record';
    $outcome{forced_cleanup} = @forced ? 1 : 0;
    my $event = $kind eq 'record' ? $STOP_EVENT{$cell} : undef;
    $outcome{observed} = !defined $event ? 1 :
        (-f "$run/record-observations.json" &&
         grep { ($_->{event} // '') eq $event } @{read_json("$run/record-observations.json")}) ? 1 : 0;
    return \%outcome;
}

# The EPICS Base of the checkout, which the sanitizer build used as well.
sub base_directory {
    my ($base) = read_file("$ROOT/configure/RELEASE.local") =~ /^\s*EPICS_BASE\s*=\s*(\S+)\s*$/m
        or die "configure/RELEASE.local names no EPICS_BASE\n";
    return $base;
}

sub dtype_completed {
    my ($outcome) = @_;
    my @required = (qw(dtype-events dtype-storage-lifetime sanitizer-diagnostics-absent secret-sentinels-absent
        IOC-native-free dtype-response-delay:normal-stop agent-ipv4-1:normal-stop dtype-shutdown-window
        dtype-active-ai-active-window dtype-active-ao-active-window dtype-restored-ai-active-window
        dtype-restored-ao-active-window dtype-active-external-delay-window dtype-restored-external-delay-window),
        map { "records-$_:return" } qw(idle active restored shutdown));
    return !$outcome->{aborted} && !$outcome->{forced_cleanup} && all_unique_passed($outcome->{checks}, @required);
}

sub support_completed {
    my ($outcome, $mode) = @_;
    my @required = ('support-events', map({ "support-$mode-$_" } qw(fixture base-validation storage-lifetime cleanup
        stop wire captured-SET)), "records-$mode:return", qw(sanitizer-diagnostics-absent secret-sentinels-absent
        IOC-native-free support-response-delay:normal-stop agent-ipv4-1:normal-stop));
    return !$outcome->{aborted} && !$outcome->{forced_cleanup} && all_unique_passed($outcome->{checks}, @required);
}

# Shutdown and startup rows: a reference run per group and phase, then the row's run, both judged on their
# completion before the row's check.
sub judge_lifecycle {
    my ($context, $row, $phase, $item, $defective, $result) = @_;
    my $group = $row->{group};
    my $key = join '/', $group, $phase // '';
    my $suffix = $result->{attempt} > 1 ? "-attempt$result->{attempt}" : '';
    delete $context->{references}{$key} if $suffix;
    my $reference = $context->{references}{$key} //= run_lifecycle($group, $phase, $context->{original},
        "$context->{output}/reference-$group" . (defined $phase ? "-$phase" : '') . $suffix);
    my $outcome = run_lifecycle($group, $phase, dirname($defective), "$item/run");
    $result->{returncode} = $outcome->{runner_returncode};
    $result->{failed_checks} = failed_rows($outcome->{checks} // []);
    return ['Incomplete', 'the reference runner exceeded its time bound or left no result'] if !$reference->{complete};
    return ['Incomplete', 'the runner exceeded its time bound or left no result'] if !$outcome->{complete};
    my $complete = $group eq 'shutdown' ? \&shutdown_completed : sub { startup_completed($_[0], $phase) };
    my $shipped = "$context->{original}/libsnmp3.so";
    my $reference_ok = $reference->{passed} && $reference->{runner_returncode} == 0 &&
        (($reference->{ioc_libraries} // {})->{abs_path($shipped)} // '') eq digest($shipped) &&
        $complete->($reference) && unique_check($reference->{checks}, $row->{check}, 1);
    my $program = dirname($defective) . '/' . $row->{products}[1];
    my $loaded = resolved_support($program) eq abs_path($defective) &&
        (($outcome->{ioc_libraries} // {})->{abs_path($defective)} // '') eq digest($defective);
    return ['Incomplete', 'the reference does not pass the check of the row'] if !$reference_ok;
    return ['Incomplete', 'the defective library was not the one loaded'] if !$loaded;
    return ['Incomplete', 'the run did not complete its phases'] if !$complete->($outcome);
    return ['Killed', "$row->{check} failed once with status 1"]
        if $outcome->{runner_returncode} == 1 && unique_check($outcome->{checks}, $row->{check}, 0);
    return ['Survived', "$row->{check} passed"] if unique_check($outcome->{checks}, $row->{check}, 1);
    return ['Incomplete', "$row->{check} is not one judged row with status 1"];
}

sub run_lifecycle {
    my ($group, $phase, $products, $directory) = @_;
    my ($script, $case) = $group eq 'shutdown' ? ('test_record_shutdown.bash', 'retained')
                        : ('test_record_startup.bash', $phase eq 'thread' ? 'thread-break' : 'failure-break');
    my $code = run_bounded(['bash', "$ROOT/tests/rewrite/$script", '--case', $case, '--products', $products,
                            '--sanitizers', '--output', $directory],
                           "$directory.stdout", "$directory.stderr", $TIMEOUT{$group}, undef);
    my $results = "$directory/$case/results.json";
    return { complete => 0, runner_returncode => $code } if !defined $code || !-f $results;
    my $data = read_json($results);
    return { %$data, complete => 1, runner_returncode => $code };
}

sub shutdown_completed {
    my ($outcome) = @_;
    return !$outcome->{aborted} && $outcome->{cleanup_passed} && shutdown_inventory($outcome->{observations} // []) &&
           all_unique_passed($outcome->{checks}, @SHUTDOWN_REQUIRED);
}

sub startup_completed {
    my ($outcome, $phase) = @_;
    my @required = (@STARTUP_REQUIRED, $phase eq 'thread' ? 'startup-thread-failed-before-processing'
                                                          : 'startup-preflight-failed-before-processing');
    push @required, @STARTUP_THREAD_REQUIRED if $phase eq 'thread';
    return !$outcome->{aborted} && $outcome->{cleanup_passed} && startup_inventory($outcome->{observations} // []) &&
           all_unique_passed($outcome->{checks}, @required);
}

sub integers {
    my ($item, @names) = @_;
    return ref $item eq 'HASH' && !grep { !is_integer($item->{$_}) } @names;
}

sub is_integer {
    my ($value) = @_;
    return defined $value && !ref $value && $value =~ /^-?\d+$/ ? 1 : 0;
}

sub is_number {
    my ($value) = @_;
    return defined $value && !ref $value && $value =~ /^-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?$/ ? 1 : 0;
}

sub ascending {
    my (@phases) = @_;
    return !grep { $phases[$_]{at_us} >= $phases[$_ + 1]{at_us} } 0 .. $#phases - 1;
}

sub shutdown_inventory {
    my ($observed) = @_;
    my @phases = grep { ($_->{event} // '') eq 'shutdown_phase' } @$observed;
    return 0 if join("\n", map { $_->{phase} // '' } @phases) ne join("\n", @SHUTDOWN_PHASES);
    for my $event (@phases) {
        my ($runtime, $requests, $records, $contexts, $reservations) = @$event{qw(runtime requests records contexts reservations)};
        return 0 unless ($event->{case} // '') eq 'retained' && defined $event->{phase} && !ref $event->{phase} &&
            integers($event, qw(at_us ready watchdog before_free restart queue_status queue_size queue_used
                                result_batches retired_batches)) &&
            integers($runtime, qw(admission activation created exited joined)) && defined $runtime->{state} &&
            !ref $runtime->{state} &&
            integers($requests, qw(contexts active pending queued running inert entered enqueueFailures completions
                                   entryOpen drainFailed detachAllowed)) &&
            ref $records eq 'ARRAY' && @$records == 3 &&
            !grep({ !integers($_, qw(dpvt_null attached pact)) || !is_number($_->{value}) } @$records) &&
            ref $contexts eq 'ARRAY' && (@$contexts == 0 || @$contexts == 2) &&
            !grep({ !integers($_, qw(record_null attached published native_success revision activation binding
                                     generation admission terminal sent identity_match outcome)) } @$contexts) &&
            ref $reservations eq 'ARRAY' && @$reservations == 1 &&
            !grep({ !integers($_, qw(address count bytes undelivered retirement_pending)) } @$reservations);
    }
    return ascending(@phases) && !grep { ($_->{event} // '') eq 'shutdown_observer_error' } @$observed;
}

sub startup_inventory {
    my ($observed) = @_;
    my @expected = (qw(initialized started attempted stop1 stop2 AtShutdown AfterCloseLinks AfterStopCallback
                       AfterShutdown restart));
    my @phases = grep { ($_->{event} // '') eq 'startup_phase' } @$observed;
    my @attempts = grep { ($_->{event} // '') eq 'startup_process' } @$observed;
    return 0 if join("\n", map { $_->{phase} // '' } @phases) ne join("\n", @expected);
    for my $item (@phases) {
        return 0 unless integers($item, qw(at_us before_free restart admission activation created exited joined
                inventory active pending queued entered completions entry_open detach_allowed drain_failed)) &&
            defined $item->{state} && !ref $item->{state} &&
            ref $item->{records} eq 'ARRAY' && @{$item->{records}} == 4 &&
            !grep({ !integers($_, qw(dpvt_null attached pact stat sevr)) || !is_number($_->{value}) } @{$item->{records}}) &&
            ref $item->{contexts} eq 'ARRAY' && (@{$item->{contexts}} == 0 || @{$item->{contexts}} == 2) &&
            !grep({ !integers($_, qw(record_null attached handle generation admission published native_success
                                     terminal)) } @{$item->{contexts}}) &&
            ref $item->{reservations} eq 'ARRAY' && @{$item->{reservations}} == 1 &&
            !grep({ !integers($_, qw(count bytes undelivered retirement_pending)) } @{$item->{reservations}});
    }
    return ascending(@phases) && join(',', map { $_->{slot} // '' } @attempts) eq '0,1' &&
           !grep({ !integers($_, 'status') } @attempts) &&
           !grep { ($_->{event} // '') eq 'startup_observer_error' } @$observed;
}

sub unique_check {
    my ($checks, $name, $expected) = @_;
    my @matches = grep { ($_->{name} // '') eq $name } @$checks;
    return @matches == 1 && JSON::PP::is_bool($matches[0]{passed}) && ($matches[0]{passed} ? 1 : 0) == $expected;
}

sub all_unique_passed {
    my ($checks, @names) = @_;
    return !grep { !unique_check($checks, $_, 1) } @names;
}

sub all_passed {
    my ($checks, @names) = @_;
    for my $name (@names) {
        return 0 unless grep { ($_->{name} // '') eq $name && json_true($_->{passed}) } @$checks;
    }
    return 1;
}

sub failed_rows {
    my ($checks) = @_;
    return [grep { !json_true($_->{passed}) } @{$checks // []}];
}

sub json_true {
    my ($value) = @_;
    return JSON::PP::is_bool($value) && $value ? 1 : 0;
}

# Library path that the dynamic loader resolves for libsnmp3.so from the given executable.
sub resolved_support {
    my ($executable) = @_;
    open(my $listing, '-|', 'ldd', $executable) or die "cannot run ldd: $!\n";
    my $resolved = '';
    while (my $line = <$listing>) {
        $resolved = abs_path($1) // $1 if $line =~ /^\s*libsnmp3\.so\s+=>\s+(\S+)/;
    }
    close $listing;
    return $resolved;
}

# Runs one command in its own process group with its output in two files. Returns its exit status, 128 plus the
# signal number for a signalled child, or undef when the time bound ended it (the whole group is killed).
sub run_bounded {
    my ($argv, $stdout, $stderr, $seconds, $environment) = @_;
    my $pid = fork() // die "cannot fork: $!\n";
    if ($pid == 0) {
        setpgrp(0, 0);
        open(STDIN, '<', '/dev/null') or POSIX::_exit(127);
        open(STDOUT, '>', $stdout) or POSIX::_exit(127);
        open(STDERR, '>', $stderr) or POSIX::_exit(127);
        @ENV{keys %$environment} = values %$environment if $environment;
        exec { $argv->[0] } @$argv or POSIX::_exit(127);
    }
    my $deadline = time() + $seconds;
    while (1) {
        my $done = waitpid($pid, WNOHANG);
        if ($done == $pid) {
            return ($? & 127) ? 128 + ($? & 127) : $? >> 8;
        }
        if (time() >= $deadline) {
            kill 'KILL', -$pid;
            waitpid($pid, 0);
            return undef;
        }
        sleep 0.1;
    }
}

sub write_summary {
    my ($output, $results, $selected, $table, $receipt) = @_;
    my %count;
    $count{$_->{outcome}}++ for @$results;
    write_json("$output/results.json", {
        complete => @$results == $selected ? JSON::PP::true : JSON::PP::false,
        killed_all => (($count{Killed} // 0) == $selected) ? JSON::PP::true : JSON::PP::false,
        counts => \%count, rows => $results,
        inputs => { abs_path(__FILE__) => digest(abs_path(__FILE__)), $table => digest($table), $receipt => digest($receipt) },
    });
}

sub digest {
    my ($path) = @_;
    return Digest::SHA->new(256)->addfile($path, 'b')->hexdigest;
}

sub read_file {
    my ($path) = @_;
    open(my $handle, '<:raw', $path) or die "cannot read $path: $!\n";
    local $/;
    my $text = <$handle>;
    close $handle;
    return $text;
}

sub write_file {
    my ($path, $text) = @_;
    open(my $handle, '>:raw', $path) or die "cannot write $path: $!\n";
    print {$handle} $text or die "cannot write $path: $!\n";
    close $handle or die "cannot write $path: $!\n";
    return;
}

sub read_json {
    my ($path) = @_;
    return JSON::PP->new->decode(read_file($path));
}

sub write_json {
    my ($path, $data) = @_;
    write_file($path, $JSON->encode($data));
    return;
}
