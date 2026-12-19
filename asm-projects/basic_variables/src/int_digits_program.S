#define __SFR_OFFSET 0x00
#include "avr/io.h"

.global calculateIntDigits

.section .data
first_operand_adr: .space 4
second_operand_adr: .space 4
result_operand_adr: .space 4

.section .text

printChar:
    sts value_for_serial_print_adrs, r16
    rcall serialPrintChar
    ret

printFormatedInt:
    lds r16, int_result_adr
    sts value_for_serial_print_adrs, r16
    lds r16, int_result_adr + 1
    sts value_for_serial_print_adrs + 1, r16
    lds r16, int_result_adr + 2
    sts value_for_serial_print_adrs + 2, r16
    lds r16, int_result_adr + 3
    sts value_for_serial_print_adrs + 3, r16
    rcall serialPrintInt
    rcall serialPrintLineBreak
    ret

simpleOperations:
    // 1326741 + 417692 = 1744433
    ldi r16, lo8(1326741)
    sts int_first_operand_adr, r16
    ldi r16, hi8(1326741)
    sts int_first_operand_adr + 1, r16
    ldi r16, hh8(1326741)
    sts int_first_operand_adr + 2, r16
    ldi r16, hhi8(1326741)
    sts int_first_operand_adr + 3, r16
    ldi r16, lo8(417692)
    sts int_second_operand_adr, r16
    ldi r16, hi8(417692)
    sts int_second_operand_adr + 1, r16
    ldi r16, hh8(417692)
    sts int_second_operand_adr + 2, r16
    ldi r16, hhi8(417692)
    sts int_second_operand_adr + 3, r16
    rcall intExecuteAdd
    rcall printFormatedInt

    // 1517421 - 1023681 = 493740
    ldi r16, lo8(1517421)
    sts int_first_operand_adr, r16
    ldi r16, hi8(1517421)
    sts int_first_operand_adr + 1, r16
    ldi r16, hh8(1517421)
    sts int_first_operand_adr + 2, r16
    ldi r16, hhi8(1517421)
    sts int_first_operand_adr + 3, r16
    ldi r16, lo8(1023681)
    sts int_second_operand_adr, r16
    ldi r16, hi8(1023681)
    sts int_second_operand_adr + 1, r16
    ldi r16, hh8(1023681)
    sts int_second_operand_adr + 2, r16
    ldi r16, hhi8(1023681)
    sts int_second_operand_adr + 3, r16
    rcall intExecuteSub
    rcall printFormatedInt

    // 3235 * 15 = 48525
    ldi r16, lo8(3235)
    sts int_first_operand_adr, r16
    ldi r16, hi8(3235)
    sts int_first_operand_adr + 1, r16
    ldi r16, hh8(3235)
    sts int_first_operand_adr + 2, r16
    ldi r16, hhi8(3235)
    sts int_first_operand_adr + 3, r16
    ldi r16, lo8(15)
    sts int_second_operand_adr, r16
    ldi r16, hi8(15)
    sts int_second_operand_adr + 1, r16
    ldi r16, hh8(15)
    sts int_second_operand_adr + 2, r16
    ldi r16, hhi8(15)
    sts int_second_operand_adr + 3, r16
    rcall intExecuteMul
    rcall printFormatedInt

    //23534 / 333 = 70
    ldi r16, lo8(23534)
    sts int_first_operand_adr, r16
    ldi r16, hi8(23534)
    sts int_first_operand_adr + 1, r16
    ldi r16, hh8(23534)
    sts int_first_operand_adr + 2, r16
    ldi r16, hhi8(23534)
    sts int_first_operand_adr + 3, r16
    ldi r16, lo8(333)
    sts int_second_operand_adr, r16
    ldi r16, hi8(333)
    sts int_second_operand_adr + 1, r16
    ldi r16, hh8(333)
    sts int_second_operand_adr + 2, r16
    ldi r16, hhi8(333)
    sts int_second_operand_adr + 3, r16
    rcall intExecuteSignedDiv
    rcall printFormatedInt
    ret

calculateIntDigits:
    rcall serialPrintLine
    ldi r16, 'I'
    rcall printChar
    ldi r16, 'n'
    rcall printChar
    ldi r16, 't'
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
    rcall serialPrintLineBreak
    rcall serialPrintLine
    rcall simpleOperations
    ret