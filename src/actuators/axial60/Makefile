OPENSCAD ?= openscad
PYTHON ?= python3
SCAD := assembly.scad parameters.scad motor.scad cycloid.scad
PIECES := rotor cage coil support bobbin_base bobbin_flange cycloid crown crown_cover output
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
	$(OPENSCAD) --hardwarnings -D 'explode=0' -D 'gear_explode=0' -o build/assembly.csg assembly.scad
	$(OPENSCAD) --hardwarnings -D 'piece="motor"' -D 'vented=false' -o build/motor_ref.csg assembly.scad
	$(OPENSCAD) --hardwarnings -D 'piece="gearbox"' -D 'gear_explode=0' -D 'input_angle=90' -o build/gearbox.csg assembly.scad
	$(OPENSCAD) --hardwarnings -D 'piece="gearbox"' -D 'gear_explode=0' -D 'ring_rollers=true' -o build/gearbox_rollers.csg assembly.scad
	$(OPENSCAD) --hardwarnings -D 'piece="support"' -D 'support_slit=true' -o build/support_slit.csg assembly.scad
	test -s build/assembly.csg && test -s build/motor_ref.csg && test -s build/gearbox.csg && test -s build/gearbox_rollers.csg && test -s build/support_slit.csg
	$(PYTHON) check.py
clean:
	rm -rf build
