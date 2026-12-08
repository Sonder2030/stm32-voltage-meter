#include "APP_FILTER.h"

/* 采样缓冲区：DMA 在后台循环填充，所以它必须是全局变量，
 * 生命周期要覆盖整个程序运行期——绝不能定义在函数里。
 * 全工程只有这一处定义，头文件里是 extern 声明。 */
uint16_t adc_buf[ADC_BUF_LEN];

/**
  * @brief  对 8 个采样点求平均值
  * @retval 0~4095 的原始 ADC 值
  * @note   DMA 一直在滚动覆盖这块内存，读到的永远是「最近 8 次」的结果。
  *         这里只读，不要在这里调用 HAL_ADC_Start_DMA。
  */
uint16_t Filter_GetRaw(void)
{
    uint32_t sum = 0;
    uint8_t  i;

    for (i = 0; i < ADC_BUF_LEN; i++)
    {
        sum += adc_buf[i];
    }

    return (uint16_t)(sum / ADC_BUF_LEN);
}

/**
  * @brief  求平均值并换算成电压
  * @retval 0~3300，单位 mV
  * @note   必须「先乘后除」：先除以 4095 结果只能是 0 或 1，小数会被全部截掉。
  */
uint32_t Filter_GetMillivolt(void)
{
    uint16_t raw = Filter_GetRaw();

    return (uint32_t)raw * 3300 / 4095;
}
