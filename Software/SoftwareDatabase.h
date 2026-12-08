#ifndef __SOFTWAREDATABASE_H
#define __SOFTWAREDATABASE_H

#include <stdint.h>

/* 把无符号整数转成十进制字符串，写进调用者提供的 buf，并返回 buf。
 * buf 至少 11 字节（10 位数字 + '\0'）。
 * 注意：转换的产物是字符串，不再是数值，不能拿去做算术。 */
char *NumToStr(uint32_t num, char *buf);

/* 通过 USART1 发送一个以 '\0' 结尾的字符串 */
void UART_SendString(const char *str);

/* 发送 "1654 mV\r\n" 这样完整的一行 */
void UART_SendNumber(uint32_t num);

#endif
