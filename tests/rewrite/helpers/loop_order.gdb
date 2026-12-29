# Records the order of the calls of the servicing loop to Requests::service() and to ppoll in a running test program.
# gdb -nx -q -batch -p PID -x loop_order.gdb; records.pl reads the lines that begin with EVENT. A hit of the PLT entry
# names "@plt" after its address. After forty hits of service() the breakpoints are removed and the program goes on.
set pagination off
set confirm off
set breakpoint pending on
set $hits = 0
break snmp3::Requests::service
commands
silent
printf "EVENT service %d ", $_thread
info symbol $pc
set $hits = $hits + 1
if $hits < 40
continue
end
end
break ppoll
commands
silent
printf "EVENT wait %d\n", $_thread
continue
end
continue
delete
detach
