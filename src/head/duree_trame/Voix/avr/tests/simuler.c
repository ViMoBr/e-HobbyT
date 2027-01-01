// SPDX-License-Identifier: GPL-2.0-only
// Banc PC uniquement. Charge le .hex, injecte des paquets sur RX et lit OCR2B.
#include <simavr/sim_avr.h>
#include <simavr/sim_hex.h>
#include <simavr/avr_uart.h>
#include <simavr/sim_interrupts.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
static avr_t *cpu;
static uint64_t debut, precedent, cumul, pire;
static int reponse, nb, erreur;
static void emission(struct avr_irq_t *irq, uint32_t v, void *p) {
    if(reponse) erreur++;
    reponse = v;
}
static void mesure(struct avr_irq_t *irq, uint32_t v, void *p) {
    uint64_t c = cpu->cycle;
    if(v) {
        if(precedent && (c-precedent<1994 || c-precedent>2006)) erreur++;
        precedent = debut = c;
    } else {
        uint64_t dt = c-debut+4; // inclure le retour
        if(dt>pire) pire=dt;
        cumul+=dt;
        nb++;
        putchar(cpu->data[0xb4]);
    }
}
static void avancer(uint64_t fin) {
    while (cpu->cycle<fin) {
        int etat=avr_run(cpu);
        if(etat==cpu_Crashed || etat==cpu_Done) exit(3);
    }
}
int main(int argc,char **argv) {
    uint32_t taille,base,flags=0;
    uint8_t *hex=read_ihex_file(argc>1 ? argv[1] : "voix.hex",&taille,&base);
    if(!hex || base) return 2;
    cpu=avr_make_mcu_by_name("atmega328p");
    avr_init(cpu); cpu->frequency=16000000;
    avr_loadcode(cpu,hex,taille,0); free(hex);
    avr_ioctl(cpu,AVR_IOCTL_UART_SET_FLAGS('0'),&flags);
    avr_irq_t *rx=avr_io_getirq(cpu,AVR_IOCTL_UART_GETIRQ('0'),UART_IRQ_INPUT);
    avr_irq_register_notify(avr_io_getirq(cpu,AVR_IOCTL_UART_GETIRQ('0'),UART_IRQ_OUTPUT),emission,NULL);
    avr_irq_register_notify(avr_get_interrupt_irq(cpu,11)+AVR_INT_IRQ_RUNNING,mesure,NULL);
    avancer(60000);
    if(cpu->data[0xb0]!=0x23 || cpu->data[0xb1]!=1 || !(cpu->data[0x2a]&8)
       || cpu->data[0xc4]!=25 || cpu->data[0x88]!=0xcf || cpu->data[0x89]!=7) return 4;
    int n,rep;
    while ((n=getchar())!=EOF) {
        rep=getchar();
        if(n==0){ avancer(cpu->cycle+16000*rep); continue; }
        reponse=0;
        for(int i=0;i<n;i++) {
            avr_raise_irq(rx,getchar());
            avancer(cpu->cycle+4167);
        }
        uint64_t limite=cpu->cycle+4800000;
        while(!reponse && cpu->cycle<limite) avancer(cpu->cycle+80);
        if(reponse!=rep) {
            fprintf(stderr,"UART cycle %lu recu %d attendu %d, IRQ %d\n",
                    (unsigned long)cpu->cycle,reponse,rep,nb);
            return 5;
        }
        avancer(cpu->cycle+5500);
    }
    avancer(cpu->cycle+10000);
    fprintf(stderr,"%d IRQ, moyenne %.1f cycles, maximum %lu, anomalies %d\n",
            nb,nb?(double)cumul/nb:0,(unsigned long)pire,erreur);
    return erreur || !nb || pire>=2000 || cpu->data[0xb4]!=128;
}
