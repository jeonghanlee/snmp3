TOP = ../..
include $(TOP)/configure/CONFIG

# The iocsh directory of the module: startup files that an IOC loads with iocshLoad, one load per unit.
INSTALL_IOCSH = $(INSTALL_LOCATION)/iocsh
IOCSH += snmp3Unit.iocsh

include $(TOP)/configure/RULES

buildInstall: $(IOCSH:%=$(INSTALL_IOCSH)/%)

$(INSTALL_IOCSH)/%: ../%
	$(ECHO) "Installing iocsh file $@"
	@$(INSTALL) -d -m 644 $< $(@D)
