# GNU Make, GNAT natif pour check, GCC AVR avec frontal Ada pour la carte.
AVR     ?= avr-
CC_AVR  ?= $(AVR)gcc
GNATMAKE ?= gnatmake
PORT    ?= /dev/ttyACM0
BAUD    ?= 115200
MCU      = -mmcu=atmega328p
ADAFLAGS = $(MCU) -Os -gnat83 -gnatp -gnatn -ffunction-sections -fdata-sections
# Ajouter ici les chemins du runtime si le compilateur en a besoin.
RTSFLAGS ?=

.PHONY: all check flash clean
all: build/oeil.hex

build host:
	mkdir -p $@

build/oeil.o: oeil.adb oeil.ads | build
	$(CC_AVR) $(ADAFLAGS) $(RTSFLAGS) -c $< -o $@

build/essai_oeil.o: essai_oeil.adb oeil.ads | build
	$(CC_AVR) $(ADAFLAGS) $(RTSFLAGS) -c $< -o $@

# Le CRT AVR initialise RAM et pile. Pas d'elaboration dynamique au niveau
# bibliotheque. La procedure principale ne revient jamais.
build/oeil.elf: build/essai_oeil.o build/oeil.o
	$(CC_AVR) $(MCU) -Wl,--defsym=main=_ada_essai_oeil,--gc-sections,-Map=build/oeil.map $^ -o $@
	$(AVR)size -C --mcu=atmega328p $@

build/oeil.hex: build/oeil.elf
	$(AVR)objcopy -O ihex -R .eeprom $< $@

flash: build/oeil.hex
	avrdude -p m328p -c arduino -P $(PORT) -b $(BAUD) -D -U flash:w:$<:i

check: | host
	cd host && $(GNATMAKE) -c -gnat83 -gnatc -I.. ../essai_oeil.adb
	cd host && $(GNATMAKE) -gnat83 -gnato -O2 -I.. ../test_oeil.adb
	cd host && ./test_oeil

clean:
	rm -rf build host
