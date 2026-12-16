OPENSCAD ?= openscad
PYTHON ?= python3
SCAD := assembly.scad parameters.scad motor.scad cycloid.scad
PIECES := rotor cage coil support winding_base winding_flange cycloid crown output
STL := $(addprefix build/,$(addsuffix .stl,$(PIECES)))
.PHONY: all stl check clean
all: stl
stl: $(STL) build/rotor_ref.stl
build:
	mkdir -p $@
build/%.stl: $(SCAD) Makefile | build
	$(OPENSCAD) --hardwarnings --export-format asciistl -D 'piece="$*"' -o $@ assembly.scad
	test -s $@
build/rotor_ref.stl: $(SCAD) Makefile | build
	$(OPENSCAD) --hardwarnings --export-format asciistl -D 'piece="rotor"' -D 'vented=false' -o $@ assembly.scad
	test -s $@
check: stl
	$(OPENSCAD) --hardwarnings -D 'explode=0' -o build/assembly.csg assembly.scad
	$(OPENSCAD) --hardwarnings -D 'piece="motor"' -D 'vented=false' -o build/motor_ref.csg assembly.scad
	test -s build/assembly.csg && test -s build/motor_ref.csg
	$(PYTHON) check.py
clean:
	rm -rf build
