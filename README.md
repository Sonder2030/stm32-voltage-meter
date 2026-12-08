# STM32 电压采集系统

基于 STM32F103C8T6 的模拟信号采集与显示，用来练手 HAL 库的完整数据链路。

## 功能

```
电位器 (0~3.3V)
      │
      ▼
   PA0 ──► ADC1_IN0 (12 位)
      │        ▲
      │        │ 每 1ms 触发一次
      │      TIM3 (PSC=7, ARR=999)
      │
      ▼
   DMA1_Channel1 (循环模式, 半字)
      │
      ▼
  adc_buf[8]  ──► 8 点滑动平均
      │
      ▼
   电压 (mV)
      │
   ┌──┴──┐
   ▼     ▼
 OLED   串口
```

- 12 位 ADC，范围 0~4095
- TIM3 定时触发，采样率固定 **1kHz**（不是 ADC 自由跑）
- DMA 循环搬运，CPU 不参与采样
- 8 点滑动平均，等价于最近 8ms 的均值
- OLED 实时显示电压（如 `1.654`）
- 串口每 500ms 输出一行（如 `1654 mV`）

## 硬件

| 器件 | 连接 |
|---|---|
| STM32F103C8T6 最小系统板 | — |
| 电位器 10k | 两端 3.3V / GND，中间抽头接 **PA0** |
| 0.96 寸 I2C OLED | SCL → **PB8**，SDA → **PB9** |
| USB-TTL | TX → **PA10**，RX → **PA9**，**GND 必须共地** |
| ST-Link | SWDIO → PA13，SWCLK → PA14 |

串口参数：**9600, 8, N, 1**

## 软件结构

```
Core/          CubeMX 生成（时钟、外设初始化、中断）
Drivers/       ST 官方 HAL 库 + CMSIS
Hardware/
  OLED.c/h     0.96 寸 OLED 驱动（软件模拟 I2C，原为江协标准库版本，已移植到 HAL）
Software/
  APP_FILTER.c/h         采样缓冲区、滑动平均、电压换算
  SoftwareDatabase.c/h   数值转字符串、串口发送
MDK-ARM/       Keil MDK5 工程
```

分层原则：`main.c` 只负责初始化和调用，不出现 `adc_buf`、`3300/4095`、`sprintf` 这些细节。

## 编译与下载

1. 用 **Keil MDK5** 打开 `MDK-ARM/SmallWork.uvprojx`
2. 需要安装 `Keil.STM32F1xx_DFP` 器件包
3. `F7` 编译，`F8` 下载
4. 调试器选择 ST-Link，`Settings → Connect` 用 `Normal` 或 `under Reset`

> CubeMX 里 `System Core → SYS → Debug` 必须选 **Serial Wire**。
> 选 `No Debug` 会关闭 SWD，芯片会被锁死，只能靠 mass erase 救回来。

## 关键配置

| 项目 | 值 |
|---|---|
| 系统时钟 | HSI 8MHz（PLL 未开） |
| ADC 时钟 | PCLK2 / 2 = 4MHz |
| ADC 采样时间 | 55.5 周期（信号源内阻大时更稳） |
| ADC 触发源 | TIM3 TRGO（Update Event） |
| TIM3 | PSC=7, ARR=999 → 1kHz |
| DMA | 循环模式、半字、内存自增 |

注意：F103 的 ADC 外部触发源里，**只有 TIM3 的 TRGO 可用**，TIM2 只能走 CC2。

## 已知限制

- 读取 `adc_buf` 时 DMA 可能正在更新某个元素，存在 1/8 的数据撕裂，对 8 点平均影响很小
- 系统跑在 8MHz，未开 PLL。若要用高波特率或更高采样率，需要先配 HSE 72MHz

## 后续计划

- [ ] 按键切换显示模式（瞬时 / 滤波 / 最大最小）
- [ ] 串口接收命令
- [ ] PID + 电机闭环
