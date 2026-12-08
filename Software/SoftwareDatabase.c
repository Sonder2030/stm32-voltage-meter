#include "main.h"
#include "SoftwareDatabase.h"
#include <stdio.h>
#include <string.h>

/* huart1 定义在 main.c 里（CubeMX 生成的），这里只是声明它存在。
 * 头文件里没有它的声明，所以要在本文件里 extern 一下。 */
extern UART_HandleTypeDef huart1;

/**
  * @brief  数值转十进制字符串
  * @param  num 要转换的数值
  * @param  buf 调用者提供的缓冲区，至少 11 字节
  * @retval 传进来的 buf，方便链式调用
  */
char *NumToStr(uint32_t num, char *buf)
{
    /* sprintf 才是真正"把数值变成字符"的人：
     *   %lu 告诉它按 unsigned long 去读这个参数，
     *   所以这里要强转，保证类型和格式符对得上。
     *   换成 %x 就输出十六进制，换成 %04lu 就补零到 4 位。 */
    sprintf(buf, "%lu", (unsigned long)num);

    return buf;
}

/**
  * @brief  串口发送字符串
  * @param  str 以 '\0' 结尾的字符串
  */
void UART_SendString(const char *str)
{
    /* 长度用 strlen 算，不要用 sizeof：
     * 参数是指针，sizeof(str) 只会得到 4（指针大小），不是字符串长度。 */
    HAL_UART_Transmit(&huart1, (uint8_t *)str, strlen(str), 100);
}

/**
  * @brief  发送 "数值 mV + 换行"
  */
void UART_SendNumber(uint32_t num)
{
    /* static 让这块内存在函数返回后依然有效，
     * 不会每次调用都在栈上重新分配。 */
    static char buf[16];

    UART_SendString(NumToStr(num, buf));
    UART_SendString(" mV\r\n");
}
