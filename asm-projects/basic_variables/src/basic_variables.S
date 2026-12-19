#define __SFR_OFFSET 0x00
#include "avr/io.h"

.global onSetup
.global onLoop

.section .data
.org 0x0100
ready_flag_adr: .space 1

.section .text

onSetup:
    ldi r16, 103
    sts uart_exchange_speed_adr, r16
    ldi r16, 0
    sts uart_exchange_speed_adr + 1, r16
    rcall setupSerialPrint

    ldi r16, 0
    sts ready_flag_adr, r16
    ret

onLoop:
    lds r16, ready_flag_adr
    cpi r16, 1
    breq onLoop

    rcall calculateByteDigits
    rcall calculateIntDigits

    ldi r16, 1
    sts ready_flag_adr, r16
    ret