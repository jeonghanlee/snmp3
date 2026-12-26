# Independent application build on EPICS Base 7.0.10 or a later 7.0 release.
TOP = .
include $(TOP)/configure/CONFIG

DIRS += configure snmp3App
snmp3App_DEPEND_DIRS += configure

include $(TOP)/configure/RULES_TOP

# The mibs and iocsh directories are installed by snmp3App/mibs and snmp3App/iocsh and removed with the other
# install directories.
UNINSTALL_DIRS += $(INSTALL_LOCATION)/mibs $(INSTALL_LOCATION)/iocsh
