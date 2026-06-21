# Makefile - Mini-C Compiler
# AI Tool used: Claude (Anthropic)
# Targets: all, clean, test

# ────── Compiler & Flags ──────
CXX      := g++
CXXFLAGS := -std=c++17 -Wall -Wextra -g

# Auto-detect LLVM version (tries 14, 15, 16, 17)
LLVM_CONFIG := $(shell command -v llvm-config-17 2>/dev/null || \
                        command -v llvm-config-16 2>/dev/null || \
                        command -v llvm-config-15 2>/dev/null || \
                        command -v llvm-config-14 2>/dev/null || \
                        command -v llvm-config    2>/dev/null)

ifeq ($(LLVM_CONFIG),)
  $(error "No llvm-config found. Run: sudo apt install llvm-dev")
endif

LLVM_CXXFLAGS := $(shell $(LLVM_CONFIG) --cxxflags)
LLVM_LDFLAGS  := $(shell $(LLVM_CONFIG) --ldflags)
LLVM_LIBS     := $(shell $(LLVM_CONFIG) --libs core support irreader)
LLVM_SYSLIBS  := $(shell $(LLVM_CONFIG) --system-libs)

# ────── Source & Build ──────
SRCDIR   := src
BUILDDIR := build
TARGET   := minic

SRCS := $(BUILDDIR)/parser.tab.cpp \
        $(BUILDDIR)/lexer.yy.cpp   \
        $(SRCDIR)/ast.cpp          \
        $(SRCDIR)/codegen.cpp      \
        $(SRCDIR)/main.cpp

OBJS := $(patsubst %.cpp,$(BUILDDIR)/%.o,$(notdir $(SRCS)))

# ────── Rules ──────
.PHONY: all clean test check-deps

all: check-deps $(TARGET)

check-deps:
	@echo "=== Environment Check ==="
	@echo -n "gcc:    "; gcc --version | head -1
	@echo -n "flex:   "; flex --version
	@echo -n "bison:  "; bison --version | head -1
	@echo -n "clang:  "; clang --version | head -1
	@echo -n "llvm:   "; $(LLVM_CONFIG) --version
	@echo -n "nasm:   "; nasm -v 2>/dev/null || echo "not found (optional)"
	@echo "========================="

$(BUILDDIR):
	mkdir -p $(BUILDDIR)

# Bison: generate parser
$(BUILDDIR)/parser.tab.cpp $(BUILDDIR)/parser.tab.h: $(SRCDIR)/parser.y | $(BUILDDIR)
	bison -d -o $(BUILDDIR)/parser.tab.cpp --defines=$(BUILDDIR)/parser.tab.h $<

# Flex: generate lexer
$(BUILDDIR)/lexer.yy.cpp: $(SRCDIR)/lexer.l $(BUILDDIR)/parser.tab.h | $(BUILDDIR)
	flex -o $(BUILDDIR)/lexer.yy.cpp $<

# Compile each .cpp
$(BUILDDIR)/parser.tab.o: $(BUILDDIR)/parser.tab.cpp
	$(CXX) $(CXXFLAGS) $(LLVM_CXXFLAGS) -fexceptions -I$(SRCDIR) -I$(BUILDDIR) -c $< -o $@

$(BUILDDIR)/lexer.yy.o: $(BUILDDIR)/lexer.yy.cpp
	$(CXX) $(CXXFLAGS) $(LLVM_CXXFLAGS) -fexceptions -I$(SRCDIR) -I$(BUILDDIR) -c $< -o $@

$(BUILDDIR)/ast.o: $(SRCDIR)/ast.cpp
	$(CXX) $(CXXFLAGS) $(LLVM_CXXFLAGS) -fexceptions -I$(SRCDIR) -I$(BUILDDIR) -c $< -o $@

$(BUILDDIR)/codegen.o: $(SRCDIR)/codegen.cpp
	$(CXX) $(CXXFLAGS) $(LLVM_CXXFLAGS) -fexceptions -I$(SRCDIR) -I$(BUILDDIR) -c $< -o $@

$(BUILDDIR)/main.o: $(SRCDIR)/main.cpp
	$(CXX) $(CXXFLAGS) $(LLVM_CXXFLAGS) -fexceptions -I$(SRCDIR) -I$(BUILDDIR) -c $< -o $@

# Link
$(TARGET): $(BUILDDIR)/parser.tab.o $(BUILDDIR)/lexer.yy.o \
           $(BUILDDIR)/ast.o $(BUILDDIR)/codegen.o $(BUILDDIR)/main.o
	$(CXX) $^ $(LLVM_LDFLAGS) $(LLVM_LIBS) $(LLVM_SYSLIBS) -o $@
	@echo "Build successful: ./$(TARGET)"

# Run all tests
test: all
	@bash scripts/run_tests.sh

clean:
	rm -rf $(BUILDDIR) $(TARGET) tests/*.out tests/*.ll tests/*.o
