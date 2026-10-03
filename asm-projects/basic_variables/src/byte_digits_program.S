#define __SFR_OFFSET 0x00
#include "avr/io.h"

.global calculateByteDigits

.section .data
mod_byte_result_adr: .space 1
calc_res_1_adr: .space 1
calc_res_2_adr: .space 1
calc_res_3_adr: .space 1
calc_res_4_adr: .space 1

.section .text

printResultByteDigit:
    sts value_for_serial_print_adrs, r16
    rcall serialPrintNumber
    ret

printChar:
    sts value_for_serial_print_adrs, r16
    rcall serialPrintChar
    ret

printLineBreak:
    ldi r16, '\n'
    sts value_for_serial_print_adrs, r16
    rcall printChar
    ret

// Простые операции с числами
simpleOperations:
    // 111 + 58
    ldi r16, 111
    ldi r17, 58
    add r16, r17
    rcall printResultByteDigit
    rcall printLineBreak

    // 255 - 187
    ldi r16, 255
    ldi r17, 187
    sub r16, r17
    rcall printResultByteDigit
    rcall printLineBreak

    // 34 * 7
    ldi r16, 34
    ldi r17, 7
    mul r16, r17
    mov r16, r0
    rcall printResultByteDigit
    rcall printLineBreak

    // 243 / 28
    ldi r16, 243
    sts div_dividend_adr, r16
    ldi r16, 28
    sts div_divider_adr, r16
    rcall executeDiv
    lds r16, mod_result_adr
    sts mod_byte_result_adr, r16
    lds r16, div_result_adr
    rcall printResultByteDigit
    rcall printLineBreak

    // 243 % 28
    lds r16, mod_byte_result_adr
    rcall printResultByteDigit
    rcall printLineBreak
    ret

// (12 * 4) / 8
calcultateSimpleExample:
    ldi r16, 12
    ldi r17, 4
    mul r16, r17
    mov r16, r0
    sts div_dividend_adr, r16
    ldi r16, 8
    sts div_divider_adr, r16
    rcall executeDiv
    lds r16, div_result_adr
    rcall printResultByteDigit
    rcall printLineBreak
    ret

// ((17 - 5) * (21 / 2) + 34) / ((11 - 5) * (9 / 1))
calculateMediumExample:
    ldi r16, 17
    ldi r17, 5
    sub r16, r17
    sts calc_res_1_adr, r16
    ldi r16, 21
    sts div_dividend_adr, r16
    ldi r16, 2
    sts div_divider_adr, r16
    rcall executeDiv
    lds r16, div_result_adr
    lds r17, calc_res_1_adr
    mul r16, r17
    mov r16, r0
    ldi r17, 34
    add r16, r17
    sts calc_res_1_adr, r16
    ldi r16, 11
    ldi r17, 5
    sub r16, r17
    sts calc_res_2_adr, r16
    ldi r16, 9
    sts div_dividend_adr, r16
    ldi r16, 1
    sts div_divider_adr, r16
    rcall executeDiv
    lds r16, div_result_adr
    sts calc_res_3_adr, r16
    lds r16, calc_res_2_adr
    lds r17, calc_res_3_adr
    mul r16, r17
    mov r16, r0
    sts calc_res_2_adr, r16
    lds r16, calc_res_1_adr
    sts div_dividend_adr, r16
    lds r16, calc_res_2_adr
    sts div_divider_adr, r16
    rcall executeDiv
    lds r16, div_result_adr
    rcall printResultByteDigit
    rcall printLineBreak
    ret

// ((56 * 2) + (13 * 8 - 8 / 13)) / ((17 + 21 + 7) * 4) - (7 * 7 * 7) / (17 * 17 + 56 * 21 + 13 * 21)
calculateHighExample:
    ldi r16, 56
    ldi r17, 2
    mul r16, r17
    mov r16, r0
    sts calc_res_1_adr, r16
    ldi r16, 13
    ldi r17, 8
    mul r16, r17
    mov r16, r0
    sts calc_res_2_adr, r16
    ldi r16, 8
    sts div_dividend_adr, r16
    ldi r16, 13
    sts div_divider_adr, r16
    rcall executeDiv
    lds r16, div_result_adr
    sts calc_res_3_adr, r16
    lds r16, calc_res_2_adr
    lds r17, calc_res_3_adr
    sub r16, r17
    sts calc_res_2_adr, r16
    lds r16, calc_res_1_adr
    lds r17, calc_res_2_adr
    add r16, r17
    sts calc_res_1_adr, r16
    ldi r16, 17
    ldi r17, 21
    add r16, r17
    ldi r17, 7
    add r16, r17
    ldi r17, 4
    mul r16, r17
    mov r16, r0
    sts calc_res_2_adr, r16
    lds r16, calc_res_1_adr
    sts div_dividend_adr, r16
    lds r16, calc_res_2_adr
    sts div_divider_adr, r16
    rcall executeDiv
    lds r16, div_result_adr
    sts calc_res_1_adr, r16
    ldi r16, 7
    ldi r17, 7
    mul r16, r17
    mov r16, r0
    ldi r17, 7
    mul r16, r17
    mov r16, r0
    sts calc_res_2_adr, r16
    ldi r16, 17
    ldi r17, 16
    mul r16, r17
    mov r16, r0
    sts calc_res_3_adr, r16
    ldi r16, 56
    ldi r17, 21
    mul r16, r17
    mov r16, r0
    sts calc_res_4_adr, r16
    lds r16, calc_res_3_adr
    lds r17, calc_res_4_adr
    add r16, r17
    sts calc_res_3_adr, r16
    ldi r16, 13
    ldi r17, 21
    mul r16, r17
    mov r16, r0
    sts calc_res_4_adr, r16
    lds r16, calc_res_3_adr
    lds r17, calc_res_4_adr
    add r16, r17
    sts calc_res_3_adr, r16
    lds r16, calc_res_2_adr
    sts div_dividend_adr, r16
    lds r16, calc_res_3_adr
    sts div_divider_adr, r16
    rcall executeDiv
    lds r16, div_result_adr
    sts calc_res_2_adr, r16
    lds r16, calc_res_1_adr
    lds r17, calc_res_2_adr
    sub r16, r17
    rcall printResultByteDigit
    rcall printLineBreak
    ret

calculateByteDigits:
    rcall serialPrintLine
    ldi r16, 'B'
    rcall printChar
    ldi r16, 'y'
    rcall printChar
    ldi r16, 't'
    rcall printChar
    ldi r16, 'e'
    rcall printChar
    ldi r16, ' '
    rcall printChar
    ldi r16, 'v'
    rcall printChar
    ldi r16, 'a'
    rcall printChar
    ldi r16, 'l'
    rcall printChar
    ldi r16, 'u'
    rcall printChar
    ldi r16, 'e'
    rcall printChar
    ldi r16, 's'
    rcall printChar
    ldi r16, ':'
    rcall printChar
    rcall printLineBreak
    rcall serialPrintLine
    rcall simpleOperations
    rcall calcultateSimpleExample
    rcall calculateMediumExample
    rcall calculateHighExample
    ret