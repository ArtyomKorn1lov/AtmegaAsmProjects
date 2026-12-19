#define __SFR_OFFSET 0x00
#include "avr/io.h"

// Математические операции с типом данных integer 
// Число занимает 4 байта, старший двоичный разряд может использоваться как знак числа

.global int_first_operand_adr
.global int_second_operand_adr
.global int_result_adr
.global int_mod_result_adr

.global intExecuteAdd
.global intExecuteSub
.global intMakeNegativeDigit
.global intExecuteMul
.global intExecuteDiv
.global intExecuteSignedDiv

// Количество бит в 4 байтовом числе
.equ intDigitBitCount, 32

.section .data
int_first_operand_adr: .space 4
int_second_operand_adr: .space 4
int_result_adr: .space 4
int_mod_result_adr: .space 4

.section .text

// ========================================
// Сложение 4-байтового числа
// ========================================

intExecuteAdd:
    lds r16, int_first_operand_adr
    lds r17, int_second_operand_adr
    add r16, r17
    sts int_result_adr, r16
    lds r16, int_first_operand_adr + 1
    lds r17, int_second_operand_adr + 1
    adc r16, r17
    sts int_result_adr + 1, r16
    lds r16, int_first_operand_adr + 2
    lds r17, int_second_operand_adr + 2
    adc r16, r17
    sts int_result_adr + 2, r16
    lds r16, int_first_operand_adr + 3
    lds r17, int_second_operand_adr + 3
    adc r16, r17
    sts int_result_adr + 3, r16
    ret

// ========================================
// Вычитание из 4-байтового числа
// ========================================

intExecuteSub:
    lds r16, int_first_operand_adr
    lds r17, int_second_operand_adr
    sub r16, r17
    sts int_result_adr, r16
    lds r16, int_first_operand_adr + 1
    lds r17, int_second_operand_adr + 1
    sbc r16, r17
    sts int_result_adr + 1, r16
    lds r16, int_first_operand_adr + 2
    lds r17, int_second_operand_adr + 2
    sbc r16, r17
    sts int_result_adr + 2, r16
    lds r16, int_first_operand_adr + 3
    lds r17, int_second_operand_adr + 3
    sbc r16, r17
    sts int_result_adr + 3, r16
    ret

// ========================================
// Целочисленное умножение 4-байтового числа со знаком и без
// ========================================

intExecuteMul:
    // Разделим числа на следующие разряды A3:A2:A1:A0 * B3:B2:B1:B0
    // Работа будет осуществляться через регистры, для экономии памяти
    // r19:r18:r17:r16 * r23:r22:r21:r20 = r27:r26:r25:r24

    lds r16, int_first_operand_adr
    lds r17, int_first_operand_adr + 1
    lds r18, int_first_operand_adr + 2
    lds r19, int_first_operand_adr + 3

    lds r20, int_second_operand_adr
    lds r21, int_second_operand_adr + 1
    lds r22, int_second_operand_adr + 2
    lds r23, int_second_operand_adr + 3

    // Регистр для хранения нуля, когда выполняется ADC, нужно чтобы перенос перешёл в следующий разряд в корректном виде
    clr r28

    // Умножение со сдвигом 0 байт:

    mul r16, r20
    // Команда movw копирует регистровую пару, например r1:r0 соответственно в r25:r24
    movw r24, r0
    clr r26
    clr r27

    // Умножение со сдвигом 1 байт:

    mul r16, r21
    add r25, r0
    adc r26, r1
    adc r27, r28

    mul r17, r20
    add r25, r0
    adc r26, r1
    adc r27, r28

    // Умножение со сдвигом 2 байта:

    mul r16, r22
    add r26, r0
    adc r27, r1

    mul r17, r21
    add r26, r0
    adc r27, r1

    mul r18, r20
    add r26, r0
    adc r27, r1

    // Умножение со сдвигом 3 байта:

    mul r16, r23
    add r27, r0

    mul r17, r22
    add r27, r0

    mul r18, r21
    add r27, r0

    mul r19, r20
    add r27, r0

    // Запись результата:

    sts int_result_adr, r24
    sts int_result_adr + 1, r25
    sts int_result_adr + 2, r26
    sts int_result_adr + 3, r27

    // Восстанавливаем нулевой регистр
    clr r1
    
    ret

// ========================================
// Целочисленное деление 4-байтового числа со знаком и без
// ========================================

// Макрос изменения знака 32-битного числа
.macro NEG32 b0, b1, b2, b3
    // Инвертируем все 32 бита
    com \b0
    com \b1
    com \b2
    com \b3

    // Прибавляем единицу с переносом
    clr r30
    sec

    adc \b0, r30
    adc \b1, r30
    adc \b2, r30
    adc \b3, r30
.endm

// Изменение знака 32-битного числа
// Вход и выход: r19:r18:r17:r16
intExecuteNeg:
    NEG32 r16, r17, r18, r19
    ret

// Загрузка операндов из SRAM
intDivLoadOperands:
    // Делимое
    lds r16, int_first_operand_adr
    lds r17, int_first_operand_adr + 1
    lds r18, int_first_operand_adr + 2
    lds r19, int_first_operand_adr + 3

    // Делитель
    lds r20, int_second_operand_adr
    lds r21, int_second_operand_adr + 1
    lds r22, int_second_operand_adr + 2
    lds r23, int_second_operand_adr + 3

    // Проверяем делитель на равенство нулю
    mov r30, r20
    or r30, r21
    or r30, r22
    or r30, r23

    ret

// Беззнаковое деление
intExecuteDiv:
    rcall intDivLoadOperands
    brne intExecuteDivContinue
    rjmp intDivByZero
intExecuteDivContinue:
    rcall intDivCore
    rjmp intDivSaveResult

// Знаковое деление
intExecuteSignedDiv:
    rcall intDivLoadOperands
    brne intExecuteSignedDivContinue
    rjmp intDivByZero
intExecuteSignedDivContinue:

    // Сохраняем исходный знак делимого
    // в 7-м бите r31
    mov r31, r19

    // Определяем знак будущего частного
    // через XOR знаков операндов
    mov r30, r19
    eor r30, r23

    // Сохраняем знак частного
    // в 6-м бите r31
    bst r30, 7
    bld r31, 6

    // Получаем абсолютную величину делимого
    sbrs r19, 7
    rjmp intSignedDivCheckDivider

    NEG32 r16, r17, r18, r19
// Получаем абсолютную величину делителя
intSignedDivCheckDivider:
    sbrs r23, 7
    rjmp intSignedDivExecute

    NEG32 r20, r21, r22, r23
// Выполняем беззнаковое деление
// абсолютных величин операндов
intSignedDivExecute:
    rcall intDivCore
    // Восстанавливаем знак частного
    // Проверяем сохранённый знак частного
    sbrc r31, 6
    rjmp intSignedDivNegateQuotient

    // Частное должно быть положительным.
    // Если установлен его 31-й бит,
    // произошёл выход за диапазон int32_t
    sbrc r19, 7
    rjmp intDivOverflow

    rjmp intSignedDivCheckRemainder
intSignedDivNegateQuotient:
    NEG32 r16, r17, r18, r19
// Восстанавливаем знак остатка
intSignedDivCheckRemainder:
    // Остаток должен иметь знак делимого
    sbrs r31, 7
    rjmp intDivSaveResult

    NEG32 r24, r25, r26, r27

    rjmp intDivSaveResult

// Основной алгоритм беззнакового деления
// Делимое:  r19:r18:r17:r16
// Делитель: r23:r22:r21:r20
// Частное:  r19:r18:r17:r16
// Остаток:  r27:r26:r25:r24
// Делитель должен быть ненулевым.
// r31 не изменяется.
intDivCore:
    // Обнуляем остаток
    clr r24
    clr r25
    clr r26
    clr r27
    ldi r30, intDigitBitCount
intDivLoop:
    // Сдвигаем делимое / частное
    lsl r16
    rol r17
    rol r18
    rol r19

    // Переносим старший бит делимого
    // в младший бит остатка
    rol r24
    rol r25
    rol r26
    rol r27

    // Сравниваем остаток с делителем
    cp  r24, r20
    cpc r25, r21
    cpc r26, r22
    cpc r27, r23

    // Если остаток меньше делителя,
    // пропускаем вычитание
    brlo intDivNext

    // Вычитаем делитель из остатка
    sub r24, r20
    sbc r25, r21
    sbc r26, r22
    sbc r27, r23

    // Устанавливаем младший бит частного
    ori r16, 1
intDivNext:
    dec r30
    brne intDivLoop

    ret

// Сохранение результатов в SRAM
intDivSaveResult:
    // Частное
    sts int_result_adr, r16
    sts int_result_adr + 1, r17
    sts int_result_adr + 2, r18
    sts int_result_adr + 3, r19

    // Остаток
    sts int_mod_result_adr, r24
    sts int_mod_result_adr + 1, r25
    sts int_mod_result_adr + 2, r26
    sts int_mod_result_adr + 3, r27

    // Код успешного выполнения
    clr r30
    clc
    ret

// Обработка ошибок
intDivByZero:
    ldi r30, 1
    sec
    ret

intDivOverflow:
    ldi r30, 2
    sec
    ret

// ========================================
// Инвертирование 4-байтового числа
// ========================================
intMakeNegativeDigit:
    // Загружаем исходное число
    lds r16, int_first_operand_adr
    lds r17, int_first_operand_adr + 1
    lds r18, int_first_operand_adr + 2
    lds r19, int_first_operand_adr + 3
    // Изменяем знак
    rcall intExecuteNeg
    // Сохраняем результат
    sts int_result_adr, r16
    sts int_result_adr + 1, r17
    sts int_result_adr + 2, r18
    sts int_result_adr + 3, r19
    ret