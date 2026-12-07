TOP = ../..
include $(TOP)/configure/CONFIG

NET_SNMP_CONFIG ?= net-snmp-config
NATIVE_CFLAGS = $(shell $(NET_SNMP_CONFIG) --cflags)
NATIVE_LIBS = $(shell $(NET_SNMP_CONFIG) --libs)
USR_INCLUDES += -I$(TOP)/snmp3App/src

# ABI number of the module's shared libraries: the real file is lib<name>.so.<number>, that name is its SONAME,
# and lib<name>.so is a link to it. It is raised only for an incompatible change of a promised interface.
SHRLIB_VERSION = 1
LIBRARY_HOST += snmp3Native
snmp3Native_SRCS += Capabilities.cpp Native.cpp Worker.cpp
Capabilities_CPPFLAGS += $(NATIVE_CFLAGS)
Native_CPPFLAGS += $(NATIVE_CFLAGS)
Worker_CPPFLAGS += $(NATIVE_CFLAGS)
snmp3Native_LDFLAGS += $(filter-out -l%,$(NATIVE_LIBS))
snmp3Native_SYS_LIBS += $(patsubst -l%,%,$(filter -l%,$(NATIVE_LIBS)))

PROD_HOST += snmp3NativeProbe
snmp3NativeProbe_SRCS += NativeProbe.cpp
NativeProbe_CPPFLAGS += $(NATIVE_CFLAGS)
# Net-SNMP before 5.9 declares add_mibfile with a third argument, the stream of an index file.
NativeProbe_CPPFLAGS += $(shell $(NET_SNMP_CONFIG) --version | awk -F. '$$1 < 5 || ($$1 == 5 && $$2 + 0 < 9) { print "-DSNMP3_ADD_MIBFILE_STREAM" }')
snmp3NativeProbe_LDFLAGS += $(filter-out -l%,$(NATIVE_LIBS))
snmp3NativeProbe_SYS_LIBS += $(patsubst -l%,%,$(filter -l%,$(NATIVE_LIBS)))
snmp3NativeProbe_LIBS += snmp3Native Com

PROD_HOST += snmp3Worker
snmp3Worker_SRCS += WorkerMain.cpp
snmp3Worker_LIBS += snmp3Native snmp3Wire Com

include $(TOP)/configure/RULES
