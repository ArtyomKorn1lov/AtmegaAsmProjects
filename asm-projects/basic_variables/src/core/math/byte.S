#define __SFR_OFFSET 0x00
#include "avr/io.h"

// Математические операции c 1 байтовыми числами

.global div_dividend_adr
.global div_divider_adr
.global div_result_adr
.global mod_result_adr
.global byteExecuteDiv

// Количество бит в 1 байтовом числе
.equ byteDigitBitCount, 8

.section .data
div_dividend_adr: .space 1
div_divider_adr: .space 1
div_result_adr: .space 1
mod_result_adr: .space 1

.section .text

// ========================================
// Целочисленное деление 1-байтового числа без знака
// ========================================

byteExecuteDiv:
    // Загружаем операнды
    lds r16, div_dividend_adr
    lds r17, div_divider_adr
    // Проверяем деление на ноль
    tst r17
    breq byteDivByZero
    // Делимое постепенно превращается в частное
    mov r18, r16
    // Остаток
    clr r19
    // Счётчик итераций
    ldi r20, byteDigitBitCount
byteDivLoop:
    // Переносим старший бит делимого в остаток
    lsl r18
    rol r19
    // Сравниваем остаток с делителем
    cp r19, r17
    brlo byteDivNext
    // Вычитаем делитель из остатка
    sub r19, r17
    // Устанавливаем младший бит частного
    ori r18, 1
byteDivNext:
    dec r20
    brne byteDivLoop
    // Сохраняем результаты
    sts div_result_adr, r18
    sts mod_result_adr, r19
    clc
    ret

byteDivByZero:
    sec
    ret