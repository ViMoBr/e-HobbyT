AVR ?= avr-
CCAVR := $(AVR)gcc
MCU := atmega328p
PORT ?= /dev/ttyACM0
BAUD_FLASH ?= 115200
RTS ?= rts
FLAGS := -mmcu=$(MCU) -gnat83 -gnatp -gnatn -O2 -fwrapv -ffunction-sections -fdata-sections -nostdinc -I$(RTS)
.PHONY: all clean flash demo
all: voix.hex
	$(AVR)size -A voix.elf | head -6
voix.o: ../voix.ads ../voix.adb $(RTS)/system.ads
	$(CCAVR) $(FLAGS) -I.. -c ../voix.adb
voix.elf: voix.o
	$(CCAVR) -mmcu=$(MCU) -Wl,--gc-sections,-Map,voix.map -o $@ $<
	$(AVR)objdump -d $@ > voix.lst
	grep -q '<__vector_11>:' voix.lst && grep -q 'reti' voix.lst
voix.hex: voix.elf
	$(AVR)objcopy -O ihex -R .eeprom $< $@
.PHONY: flash-hex
flash: voix.hex
	$(MAKE) flash-hex
flash-hex:
	avrdude -p m328p -c arduino -P $(PORT) -b $(BAUD_FLASH) -D -U flash:w:voix.hex:i
demo:
	python3 ../diphones_fr/parler.py --port $(PORT) exemples/voyelles.txt
clean:
	rm -f voix.o voix.ali voix.elf voix.hex voix.lst voix.map tests/simuler

.PHONY: test test-port
test-port:
	PYTHONPATH=../diphones_fr python3 tests/port.py
test: voix.hex test-port
	$(CC) -O2 -Wall tests/simuler.c -o tests/simuler -lsimavr -lelf
	PYTHONPATH=../diphones_fr python3 tests/verifier.py
	PYTHONPATH=../diphones_fr python3 tests/verifier_durees.py
