#ifndef __APP_FILTER_H
#define __APP_FILTER_H

#include <stdint.h>

/* 滑动平均的采样点数：8 点 = 最近 8ms（ADC 由 TIM3 每 1ms 触发一次） */
#define ADC_BUF_LEN   8

/* DMA 采样缓冲区：真正的定义在 APP_FILTER.c 里。
 * 这里只做 extern 声明——一个变量全工程只能定义一次，
 * 其它文件想看它，拿这个声明就够了。 */
extern uint16_t adc_buf[ADC_BUF_LEN];

/* 对 adc_buf 求平均值，返回 0~4095 的原始值 */
uint16_t Filter_GetRaw(void);

/* 求平均值并换算成电压，返回 0~3300，单位 mV */
uint32_t Filter_GetMillivolt(void);

#endif
