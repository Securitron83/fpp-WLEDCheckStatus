PLUGIN_NAME := fpp-WLEDCheckStatus
SONAME      := lib$(PLUGIN_NAME).so

# FPP source tree — override with: make FPP_SRC=/path/to/fpp/src
FPP_SRC ?= /opt/fpp/src
SRCDIR  ?= $(FPP_SRC)

# FPP's shared plugin build settings (platform detection, SHLIB_EXT, ...).
# Its full CFLAGS are not used for compiling: they add -O3 and debug info,
# which made GCC crash on a Raspberry Pi. The one flag plugins need from it,
# -fno-gnu-unique (lets fppd unload the plugin cleanly), is added below.
include $(SRCDIR)/makefiles/common/setup.mk
include $(SRCDIR)/makefiles/platform/*.mk

CXX      ?= g++
CXXFLAGS  = -std=gnu++20 -O2 -fPIC -Wall -Wextra
CXXFLAGS += -I$(FPP_SRC) -DNOPCH
# FPP 9.x headers rely on macros (e.g. HTTP_RESPONSE_CONST) defined only in
# fpp-pch.h; force-include it as FPP's own build does. Harmless on 10.x.
CXXFLAGS += -include fpp-pch.h
CXXFLAGS += $(shell pkg-config --cflags jsoncpp 2>/dev/null || echo "-I/usr/include/jsoncpp")
CXXFLAGS += -Wno-unused-parameter -Wno-reorder
ifeq '$(findstring clang,$(CXX))' ''
CXXFLAGS += -fno-gnu-unique
endif

LDFLAGS   = -shared -fPIC
LDFLAGS  += -Wl,-rpath,'$$ORIGIN/../../../../src'
LDFLAGS  += -Wl,-rpath,$(FPP_SRC)
LDLIBS    = -L$(FPP_SRC) -lfpp -ljsoncpp -lcurl

SRCS := src/WLEDCheckStatusPlugin.cpp
OBJS := $(SRCS:.cpp=.o)

.PHONY: all install clean

all: $(SONAME)

$(SONAME): $(OBJS)
	$(CXX) $(LDFLAGS) -o $@ $^ $(LDLIBS)

src/%.o: src/%.cpp
	$(CXX) $(CXXFLAGS) -c -o $@ $<

INSTALL_DIR ?= /home/fpp/media/plugins/$(PLUGIN_NAME)

install: $(SONAME)
	install -m 755 $(SONAME) $(INSTALL_DIR)/

clean:
	rm -f $(OBJS) $(OBJS:.o=.d) $(SONAME)
