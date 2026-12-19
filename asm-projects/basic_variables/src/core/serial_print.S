#define __SFR_OFFSET 0x00
#include "avr/io.h"

// Программа реализующая вывод значения однобайтовой переменной в монитор порта, через протокол UART

.global uart_exchange_speed_adr
.global value_for_serial_print_adrs
.global setupSerialPrint
.global serialPrintChar
.global serialPrintDigit
.global serialPrintByte
.global serialPrintLine
.global serialPrintLineBreak
.global serialPrintInt

// Делители для извлечения цифр из 1-байтового числа
.equ digit_first_divider, 100
.equ digit_second_divider, 10
.equ digit_last_divider, 1
// ! Делители для извлечения цифр из 1-байтового числа
// Ascii код нуля
.equ zero_ascii_code, 48
// Символ линии '-'
.equ line_symbol, '-'
// Маска для определения знака числа
.equ negative_byte_mask, 128
// Максимальный делитель для 4-байтового числа
.equ int_divider, 1000000000
// Количество циклов извлечения остатка для 4-байтового числа
.equ int_loop_count, 10

.section .data
// Адрес в памяти, в котором находится числовое значение для установки скорости обмена данными в UART
// Пример:
// Если скорость обмена 9600 бод, то значение скорости вычиляется U(обмена) = m(частота работы процессора в герцах, 16 Мг)/(16 * 9600) - 1 = 103
uart_exchange_speed_adr: .space 2
// Адрес памяти, в котором находится значение, которое нужно вывести
value_for_serial_print_adrs: .space 4
// Адрес памяти, где хранится флаг, если при делении разряда получили 0
zero_flag_adrs: .space 1

.section .text

// ========================================
// Настройка обмена UART
// ========================================
setupSerialPrint:
    // Установка значения скорости обмена в регистр UART UBRR0
    lds r16, uart_exchange_speed_adr
    sts UBRR0L, r16
    lds r16, uart_exchange_speed_adr + 1
    sts UBRR0H, r16

    // Установка флага разрешения передачи в регистр UCSR0B
    ldi r16, (1 << TXEN0)
    sts UCSR0B, r16

    // Установка размера кадра для UART в регистр UCSR0C, т. е. число 11 для битов UCSZ01 и UCSZ00, это значит что размер кадра 1 байт
    ldi r16, (1 << UCSZ01) | (1 << UCSZ00)
    sts UCSR0C, r16
    ret

// Вывод в мониторе порта 1 байтового значения с помощью UART
serialPrintChar:
    // Получение текущего состояния отправки значения из регистра UCSR0A
    lds r16, UCSR0A
    // Если бит в регистре, соотвествующий биту UDRE0, не установлен в UCSR0A, повторяем цикл
    sbrs r16, UDRE0
    rjmp serialPrintChar
    lds r16, value_for_serial_print_adrs
    // В регистр UDR0 устанавливается однобайтовое значение
    sts UDR0, r16
    ret

// Печать цифры от 0 до 9
serialPrintDigit:
    lds r16, value_for_serial_print_adrs
    // Чтобы корректно вывести число, нужно через таблицу ASCII прибавить код нуля к числу, тогда будет осущствлён сдвиг до нужной цифры
    subi r16, -zero_ascii_code
    sts value_for_serial_print_adrs, r16
    rcall serialPrintChar
    ret

// ========================================
// Печать однобайтового числа (от 0 до 255)
// ========================================
serialPrintByte:
    lds r16, value_for_serial_print_adrs
    cpi r16, 0
    brne serialPrintByteHundreds
    sts value_for_serial_print_adrs, r16
    rcall serialPrintDigit
    ret
// Целочисленное деление на 100, получаемую цифру печатаем    
serialPrintByteHundreds:
    // Инициализация флага - получен ли 0 на шаге целочисленного деления разряда однобайтового числа
    clr r18
    sts zero_flag_adrs, r18
    ldi r17, digit_first_divider
    sts div_dividend_adr, r16
    sts div_divider_adr, r17
    rcall byteExecuteDiv
    lds r16, div_result_adr
    cpi r16, 0
    brne serialPrintByteHundredsContinue
    // Установка флага, если при делении разряда получили 0
    lds r18, zero_flag_adrs
    ldi r18, 1
    sts zero_flag_adrs, r18
    jmp serialPrintByteTens
serialPrintByteHundredsContinue:
    sts value_for_serial_print_adrs, r16
    rcall serialPrintDigit
// Целочисленное деление на 10, получаемую цифру печатаем    
serialPrintByteTens:
    lds r16, mod_result_adr
    ldi r17, digit_second_divider
    sts div_dividend_adr, r16
    sts div_divider_adr, r17
    rcall byteExecuteDiv
    lds r16, div_result_adr
    // Если при целочисленном делении на 10 получился 0, проверяем если в предыдущей итерации тоже 0, то не печатаем число, иначе печатаем число
    cpi r16, 0
    breq serialPrintByteTensCheckZeroFlag
    jmp serialPrintByteTensContinue
serialPrintByteTensCheckZeroFlag:
    lds r18, zero_flag_adrs
    cpi r18, 1
    brne serialPrintByteTensContinue
    jmp serialPrintByteUnits
serialPrintByteTensContinue:    
    sts value_for_serial_print_adrs, r16
    rcall serialPrintDigit
// Целочисленное деление на 1, получаемую цифру печатаем
serialPrintByteUnits:
    lds r16, mod_result_adr
    ldi r17, digit_last_divider
    sts div_dividend_adr, r16
    sts div_divider_adr, r17
    rcall byteExecuteDiv
    lds r16, div_result_adr
    sts value_for_serial_print_adrs, r16
    rcall serialPrintDigit
    ret

// ========================================
// Печать линии для разделения текста
// ========================================
serialPrintLine:
    ldi r17, 0
serialPrintLineLoop:    
    ldi r16, line_symbol
    sts value_for_serial_print_adrs, r16
    rcall serialPrintChar
    inc r17
    cpi r17, 5
    brlo serialPrintLineLoop
    ldi r16, '\n'
    sts value_for_serial_print_adrs, r16
    rcall serialPrintChar
    ret

serialPrintLineBreak:
    ldi r16, '\n'
    sts value_for_serial_print_adrs, r16
    rcall serialPrintChar
    ret

// ========================================
// Сдвиг натурального делителя, во втором аргументе
// ========================================
intShiftNaturalDivider:
    lds r16, int_second_operand_adr
    sts int_first_operand_adr, r16
    lds r16, int_second_operand_adr + 1
    sts int_first_operand_adr + 1, r16
    lds r16, int_second_operand_adr + 2
    sts int_first_operand_adr + 2, r16
    lds r16, int_second_operand_adr + 3
    sts int_first_operand_adr + 3, r16
    
    ldi r16, lo8(10)
    sts int_second_operand_adr, r16
    ldi r16, hi8(10)
    sts int_second_operand_adr + 1, r16
    ldi r16, hh8(10)
    sts int_second_operand_adr + 2, r16
    ldi r16, hhi8(10)
    sts int_second_operand_adr + 3, r16

    rcall intExecuteDiv
    lds r16, int_result_adr
    sts int_second_operand_adr, r16
    lds r16, int_result_adr + 1
    sts int_second_operand_adr + 1, r16
    lds r16, int_result_adr + 2
    sts int_second_operand_adr + 2, r16
    lds r16, int_result_adr + 3
    sts int_second_operand_adr + 3, r16
    ret

// ========================================
// Инвертирование выводимого 4-байтового числа, если оно было отрицательным
// ========================================
intMakeNegativeFirstOperand:
    rcall intMakeNegativeDigit
    lds r16, int_result_adr
    sts int_first_operand_adr, r16
    lds r16, int_result_adr + 1
    sts int_first_operand_adr + 1, r16
    lds r16, int_result_adr + 2
    sts int_first_operand_adr + 2, r16
    lds r16, int_result_adr + 3
    sts int_first_operand_adr + 3, r16
    ret

// ========================================
// Печать 4-байтового числа (от -2147483648 до 2147483647)
// ========================================
serialPrintInt:
    // Загрузка делимого
    lds r16, value_for_serial_print_adrs
    sts int_first_operand_adr, r16
    lds r16, value_for_serial_print_adrs + 1
    sts int_first_operand_adr + 1, r16
    lds r16, value_for_serial_print_adrs + 2
    sts int_first_operand_adr + 2, r16
    lds r16, value_for_serial_print_adrs + 3
    sts int_first_operand_adr + 3, r16
    lds r17, int_first_operand_adr + 3

    // Проверка на отрицательное число, если число отрицательное - инвертируем число для корректного посимвольного вывода
    andi r17, negative_byte_mask
    cpi r17, negative_byte_mask
    brsh intMakeNegativeBranch
    rjmp intMakeNegativeBranchDone
intMakeNegativeBranch:
    rcall intMakeNegativeFirstOperand
    ldi r16, '-'
    sts value_for_serial_print_adrs, r16
    rcall serialPrintChar
intMakeNegativeBranchDone:    

    // Загрузка делителя
    ldi r16, lo8(int_divider)
    sts int_second_operand_adr, r16
    ldi r16, hi8(int_divider)
    sts int_second_operand_adr + 1, r16
    ldi r16, hh8(int_divider)
    sts int_second_operand_adr + 2, r16
    ldi r16, hhi8(int_divider)
    sts int_second_operand_adr + 3, r16   

    // Счётчик для цикла int_loop_count раз нужно поделить число, чтобы вывести его в терминале
    ldi r17, lo8(int_loop_count)
    // Обнуление флага для проверки, что 0 уже был напечатан
    clr r18
    sts zero_flag_adrs, r18
intModLoop:
    // Сохраняем значения регистра в стеке (из-за вызова подпрограмм int.S)
    push r17
    // Деление на число, кратное 10
    rcall intExecuteDiv
    // Сохранение остатка в r20-r24, результата в r24
    lds r20, int_mod_result_adr
    lds r21, int_mod_result_adr + 1
    lds r22, int_mod_result_adr + 2
    lds r23, int_mod_result_adr + 3
    lds r24, int_result_adr
    // Сохраняем значения регистров в стеке (из-за вызова подпрограмм int.S)
    push r20
    push r21
    push r22
    push r23
    push r24
    // Сдвиг делителя в 10-тичной системе счисления
    rcall intShiftNaturalDivider
    // Восстанавливаем значения регистров из стека
    pop r24
    pop r23
    pop r22
    pop r21
    pop r20
    pop r17
    // Обновление делимого из результата
    sts int_first_operand_adr, r20
    sts int_first_operand_adr + 1, r21
    sts int_first_operand_adr + 2, r22
    sts int_first_operand_adr + 3, r23
    // Если результат 0, проверка того, что можно ли печатать 0
    cpi r24, 0
    breq intModLoopCheckZeroFlag
    rjmp intModLoopPrint
intModLoopCheckZeroFlag:
    // Принудительная печать последней цифры, если число равно 0
    cpi r17, 1
    breq intModLoopPrint
    lds r18, zero_flag_adrs
    // Если 0 нельзя печатать, пропуск печати
    cpi r18, 0
    breq intModLoopDone
intModLoopPrint:
    // Печать 10-ной цифры
    sts value_for_serial_print_adrs, r24
    rcall serialPrintDigit
    // Если цифра было напечатана, то разрешить печать нулей после
    ldi r16, 1
    sts zero_flag_adrs, r16
intModLoopDone:
    // Уменьшение счётчика цикла
    dec r17
    // Если счётчик не 0, продолжаем операцию деления
    brne intModLoop
    ret