OPENSCAD ?= openscad
SCAD := $(shell find src tests -name '*.scad')
.PHONY: all check clean
all: build/mors.stl build/lame.stl

build:
	mkdir -p $@

build/%.stl: $(SCAD) Makefile | build
	$(OPENSCAD) --hardwarnings -D 'piece="$*"' -o $@ tests/E01.scad

check: all
	rm -f build/E01.csg build/leg.csg
	$(OPENSCAD) --hardwarnings -o "$(CURDIR)/build/E01.csg" tests/E01.scad
	$(OPENSCAD) --hardwarnings -o "$(CURDIR)/build/leg.csg" src/assemblies/leg.scad
	test -s build/E01.csg && test -s build/leg.csg
	python3 tools/check.py

clean:
	rm -rf build
