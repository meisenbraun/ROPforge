# ROPforge build
#
# Two artifacts:
#   ropforge      - the gadget finder (main.cpp), linked against Zydis
#   test_target   - the test input binary, assembled from test.s
#
# Zydis comes from Conan. Run `make deps` once (or after editing conanfile.txt)
# to fetch/build it and generate the pkg-config files this Makefile reads.

CXX       ?= g++
CC        ?= gcc
CXXSTD    ?= c++20
CXXFLAGS  ?= -std=$(CXXSTD) -Wall -Wextra -O2 -g
BUILD     ?= build

# Conan's PkgConfigDeps generator drops zydis.pc / zycore.pc into $(BUILD).
export PKG_CONFIG_PATH := $(CURDIR)/$(BUILD):$(PKG_CONFIG_PATH)
ZYDIS_CFLAGS := $(shell pkg-config --cflags zydis 2>/dev/null)
ZYDIS_LIBS   := $(shell pkg-config --libs zydis 2>/dev/null)

FINDER  := ropforge
TESTBIN := test_target

# The test target is built freestanding, static, and non-PIE so its gadget
# addresses are fixed and hand-checkable against objdump (no relocation math).
TESTFLAGS := -nostdlib -static -no-pie

.PHONY: all deps clean

all: $(FINDER)

# Fetch/build dependencies (Zydis) and generate pkg-config files under $(BUILD).
deps:
	conan install . --output-folder=$(BUILD) --build=missing

$(FINDER): main.cpp
	$(CXX) $(CXXFLAGS) $(ZYDIS_CFLAGS) $< $(ZYDIS_LIBS) -o $@

$(TESTBIN): test.s
	$(CC) $(TESTFLAGS) $< -o $@

clean:
	rm -f $(FINDER) $(TESTBIN)
	rm -rf $(BUILD)
