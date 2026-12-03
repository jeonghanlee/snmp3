TOP = ../..
include $(TOP)/configure/CONFIG

# The Perl programs of the module that run before an IOC is started: the MIB checker and draft program, which work
# on databases and MIB files and find the native probe beside them through their own location, and the localized
# key program, which writes the SNMPv3 keys of a unit from passphrases off the IOC host.
PERL_SCRIPTS += snmp3MibCheck.pl
PERL_SCRIPTS += snmp3MibDraft.pl
PERL_SCRIPTS += snmp3LocalizedKey.pl

include $(TOP)/configure/RULES
