# tile: build tile-opt against the pinned LLVM/MLIR release and run the lit
# suite. Runs inside the cplay container; ../scripts/build-llvm.sh installs LLVM.
#   make         configure on first use, then build tile-opt, tile-lsp-server and tile-reduce
#   make check   build, then run every lit test under test/
#   make test    build, then run the lit tests showing each one's commands and output;
#                FILTER=<regex> runs only the tests whose path matches
#   make clean   remove the build directory

LLVM_VERSION := 23.1.5
LLVM_ROOT    := /root/llvm
LLVM_PREFIX  := $(LLVM_ROOT)/install-$(LLVM_VERSION)
LLVM_SRC     := $(LLVM_ROOT)/llvm-project-$(LLVM_VERSION).src
BUILD        := build
LIT          := python3 $(LLVM_SRC)/llvm/utils/lit/lit.py

.PHONY: all build check test clean

all: build

$(BUILD)/build.ninja:
	cmake -G Ninja -S . -B $(BUILD) \
	  -DCMAKE_BUILD_TYPE=Debug \
	  -DCMAKE_C_COMPILER=clang \
	  -DCMAKE_CXX_COMPILER=clang++ \
	  -DLLVM_USE_LINKER=lld \
	  -DMLIR_DIR=$(LLVM_PREFIX)/lib/cmake/mlir \
	  -DLLVM_EXTERNAL_LIT=$(LLVM_SRC)/llvm/utils/lit/lit.py
	ln -sf $(BUILD)/compile_commands.json compile_commands.json

build: $(BUILD)/build.ninja
	ninja -C $(BUILD) tile-opt tile-lsp-server tile-reduce

check: $(BUILD)/build.ninja
	ninja -C $(BUILD) check-tile

test: build
	$(LIT) -a $(BUILD)/test $(if $(FILTER),--filter '$(FILTER)')

clean:
	rm -rf $(BUILD) compile_commands.json
