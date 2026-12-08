; =============================================================================
; ������ע�͡����ļ��� AI �������ע�ͣ�ԭ�л�����һ��δ�ġ�
; =============================================================================
;
; ����ʲô�ļ���
;   startup_stm32f103xb.s ���� STM32F103 �ġ������ļ�����
;   оƬ�ϵ��CPU ����ִ�еľ�������Ĵ��룬Ȼ������� C ���Ե� main()��
;   ��Ϊ�ǻ��д�ģ����Կ�������ȫ���� C��
;
; ����˳������ 5 ���£�
;   1. ����ջ(Stack)�Ͷ�(Heap)�� RAM ���ռ���ط���
;   2. �� Flash ��ʼ��ַ 0x08000000 ���������ж�������
;      ��һ�ű���¼ÿ���жϷ���ʱ�������ĸ���������
;   3. оƬ��λ����ִ�� Reset_Handler��
;   4. Reset_Handler ���ȵ��� SystemInit() ����ʱ�ӣ�
;      �ٵ��� __main ���� C ���Ի����������ߵ���� main()��
;   5. ��ÿ���ж�׼��һ��Ĭ�ϵġ��մ���������
;      ���� C ��д��ͬ�����������Զ���������
;
; ���ļ���Ĺؼ��ʣ�
;   EQU          ��һ�����ָ�ֵ���൱�� C �� #define
;   AREA         ����һ��������/�Ρ�������ջ����������������
;   DCD          �ڵ�ǰλ�÷���һ�� 32 λ���ݣ�����ŵĶ��Ǻ�����ַ��
;   SPACE        Ԥ��ָ���ֽڵĿռ�
;   PROC / ENDP  �ɶԳ��֣���סһ������
;   EXPORT       �ѷ��ŵ������������ļ�ʹ��
;   IMPORT       ���ñ���ļ��ﶨ��ķ���
;   [WEAK]       �����š����� C ��д��ͬ������������ģ�ûд���������
;   B .          ԭ����ת��������ѭ��
;   BX / BLX     ��ת��ĳ����ַ��BLX �ᱣ�淵�ص�ַ��BX �����棩
;
; ע�⣺
;   ƽʱ���ö�����ļ���Ψһ���ܸĵ��� Stack_Size �� Heap_Size ���С�
; =============================================================================
;******************** (C) COPYRIGHT 2017 STMicroelectronics ********************
;* File Name          : startup_stm32f103xb.s
;* Author             : MCD Application Team
;* Description        : STM32F103xB Devices vector table for MDK-ARM toolchain. 
;*                      This module performs:
;*                      - Set the initial SP
;*                      - Set the initial PC == Reset_Handler
;*                      - Set the vector table entries with the exceptions ISR address
;*                      - Configure the clock system
;*                      - Branches to __main in the C library (which eventually
;*                        calls main()).
;*                      After Reset the Cortex-M3 processor is in Thread mode,
;*                      priority is Privileged, and the Stack is set to Main.
;******************************************************************************
;* @attention
;*
;* Copyright (c) 2017-2021 STMicroelectronics.
;* All rights reserved.
;*
;* This software is licensed under terms that can be found in the LICENSE file
;* in the root directory of this software component.
;* If no LICENSE file comes with this software, it is provided AS-IS.
;*
;******************************************************************************

; =============================================================================
; ������һ��ջ��Stack������
; -----------------------------------------------------------------------------
; ջ�Ǹ����������á��õ��ڴ棺
;   - ���ú���ʱ���ֲ����������ص�ַ��Ҫ����ļĴ�����ѹ��ջ��
;   - ��������ʱ�ٵ�������
;   - ջ�����ˣ�ջ��������ᵼ�� HardFault ���߳���Ī���ܷɡ�
;
; 0x400 = 1024 �ֽ� = 1KB������Ĭ��ֵ��
; �����ӣ�F103C8���ܹ�ֻ�� 20KB RAM��
;
; ʲôʱ��Ҫ�Ӵ�
;   - ����Ƕ�׺��
;   - �������д����鵱�ֲ�������
;   - ���� printf���������㡢�ݹ顣
; �Ӵ�͸���һ�е� 0x400������ĳ� 0x800��2KB����
; =============================================================================
; Amount of memory (in bytes) allocated for Stack
; Tailor this value to your application needs
; <h> Stack Configuration
;   <o> Stack Size (in Bytes) <0x0-0xFFFFFFFF:8>
; </h>

; ջ��С��0x400 �ֽڣ�1KB��
Stack_Size		EQU     0x400

;
; AREA ���������壺
;   STACK      ���� �ε����֣�����������������ҵ�ջ��
;   NOINIT     ���� ��һ�εĳ�ֵ��д���ļ���ջ������Ҫ�����ǣ�����ν����
;   READWRITE  ���� �ɶ���д��
;   ALIGN=3    ���� �� 2 �� 3 �η� = 8 �ֽڶ��롣
;
; SPACE ���ǡ�������Ԥ�� Stack_Size ���ֽڡ���
; ������οռ��������� RAM ��ʲô��ַ�����������������㲻�ùܡ�
                AREA    STACK, NOINIT, READWRITE, ALIGN=3
Stack_Mem       SPACE   Stack_Size
;
; __initial_sp �ǡ�ջ����ַ���ı�ǩ��������Ԥ���ռ�֮��
; ջ����͵�ַ���������ģ�����ջ�� = ��οռ����ߵ�ַ��
; �ж�������ĵ� 0 ��ŵľ��������ϵ�ʱӲ���Ȱ���װ�� SP��
__initial_sp


; =============================================================================
; ����������ѣ�Heap������
; -----------------------------------------------------------------------------
; ���Ǹ�����̬�ڴ���䡱�õģ�malloc / calloc / realloc ���������ڴ档
;
; 0x200 = 512 �ֽڣ���Ĭ��ֵ��
; Ƕ��ʽ��һ�㲻�Ƽ��� malloc����Ϊ��
;   - ������ڴ���Ƭ��
;   - ����ʧ�ܲ��ô���
;   - ������ͷŵ�ʱ�䲻ȷ����Ӱ��ʵʱ�ԡ�
; �����������ȫ��д malloc��������Сһ������ν����������Ϊ 0��
; ����� printf �����˽ϸ��ӵĸ�ʽ�������C ����ܻ��õ��ѡ�
; =============================================================================
; <h> Heap Configuration
;   <o>  Heap Size (in Bytes) <0x0-0xFFFFFFFF:8>
; </h>

; �Ѵ�С��0x200 �ֽڣ�512 �ֽڣ�
Heap_Size      EQU     0x200

;
; д����ջ��ȫһ����ֻ�Ƕ������� HEAP��
; __heap_base �� __heap_limit �ֱ��Ƕѵ���ʼ��ַ�ͽ�����ַ��ǩ��
                AREA    HEAP, NOINIT, READWRITE, ALIGN=3
__heap_base
Heap_Mem        SPACE   Heap_Size
__heap_limit

;
; PRESERVE8��Ҫ��������֤ 8 �ֽ�ջ���롣
; ���� ARM �ĵ���Լ����AAPCS���涨�ģ�C �����������ʱ������֤��ȷ��
;
; THUMB��˵�������� Thumb ָ�
; Cortex-M3 ֻ֧�� Thumb ָ�����֧���ϵ� 32 λ ARM ָ�
; ������һ���Ǳ���ġ�
                PRESERVE8
                THUMB


; =============================================================================
; �����������ж�������Vector Table��
; -----------------------------------------------------------------------------
; ���������ļ�����ĵĶ�����
;
; ���������һ�š���ַ�嵥�������� Flash ���ͷ 0x08000000��
; ����ÿһ����һ�� 32 λ��ַ��ָ���Ӧ���жϴ�������
;
; оƬ�ϵ�/��λʱ��Ӳ�����Զ��������£�
;   �� 0x08000000 ���� 1 �� 32 λ�� -> װ�� SP��ջָ�룩
;   �� 0x08000004 ���� 2 �� 32 λ�� -> װ�� PC�������������
; ���Ե� 1 �������ջ����ַ���� 2 ������� Reset_Handler �ĵ�ַ��
;
; ��Ź���
;   �� 0 ��      ջ����ַ
;   �� 1 ��      Reset_Handler
;   �� 2 ����    Cortex-M3 �ں��Լ����쳣��NMI��HardFault��SysTick ...��
;   �� 16 ����   �����жϣ���Ŵ� 0 ��ʼ��Ҳ���� IRQ0 = WWDG
;
; �жϷ���ʱ��CPU �á��жϱ�š�������ȥ���ű�����ַ��Ȼ������ȥ��
; �������ű��˳����Բ����ң�˳����˾ͻ���������ĺ�����ȥ��
; =============================================================================
; Vector Table Mapped to Address 0 at Reset
;
; ���� RESET �Σ�DATA ��ʾ���ݶΣ�READONLY ��ʾֻ����Ҫ�ս� Flash����
; ��������������� Flash ���ͷ��
; �������� EXPORT �ǰ����������ʼ����������С�������ű�¶����������
                AREA    RESET, DATA, READONLY
                EXPORT  __Vectors
                EXPORT  __Vectors_End
                EXPORT  __Vectors_Size

;
; ---------------------- ������ʼ ----------------------
; �� 0 ���ʼջ����ַ���ϵ�ʱӲ������װ�� SP��
__Vectors       DCD     __initial_sp               ; Top of Stack
; �� 1 ���λ���������ϵ�� PC ָ��������������￪ʼ�ܣ�
                DCD     Reset_Handler              ; Reset Handler
; �� 2 ����Cortex-M3 �ں��Լ����쳣����� 2 ~ 15
                DCD     NMI_Handler                ; NMI Handler
                DCD     HardFault_Handler          ; Hard Fault Handler
                DCD     MemManage_Handler          ; MPU Fault Handler
                DCD     BusFault_Handler           ; Bus Fault Handler
                DCD     UsageFault_Handler         ; Usage Fault Handler
                DCD     0                          ; Reserved
                DCD     0                          ; Reserved
                DCD     0                          ; Reserved
                DCD     0                          ; Reserved
                DCD     SVC_Handler                ; SVCall Handler
                DCD     DebugMon_Handler           ; Debug Monitor Handler
                DCD     0                          ; Reserved
                DCD     PendSV_Handler             ; PendSV Handler
; �� 15 �SysTick ϵͳ�����ж�
;   HAL_Delay() �� HAL_GetTick() ȫ������Ĭ�� 1ms һ�Ρ�
;   ������������⣬HAL_Delay ��һֱ�����أ���������������
                DCD     SysTick_Handler            ; SysTick Handler

; ======================= �ⲿ�жϣ�IRQ0 �����￪ʼ��=======================
; �����￪ʼ�� STM32 ��������жϣ���Ŵ� IRQ0��WWDG����ʼ������
; ����˳����оƬ�ֲ�涨�����ܸġ�
                ; External Interrupts
                DCD     WWDG_IRQHandler            ; Window Watchdog
                DCD     PVD_IRQHandler             ; PVD through EXTI Line detect
                DCD     TAMPER_IRQHandler          ; Tamper
                DCD     RTC_IRQHandler             ; RTC
                DCD     FLASH_IRQHandler           ; Flash
                DCD     RCC_IRQHandler             ; RCC
                DCD     EXTI0_IRQHandler           ; EXTI Line 0
                DCD     EXTI1_IRQHandler           ; EXTI Line 1
                DCD     EXTI2_IRQHandler           ; EXTI Line 2
                DCD     EXTI3_IRQHandler           ; EXTI Line 3
                DCD     EXTI4_IRQHandler           ; EXTI Line 4
; DMA1 ͨ��1��ADC1 �� DMA ����ͨ�������ͨ��
                DCD     DMA1_Channel1_IRQHandler   ; DMA1 Channel 1
                DCD     DMA1_Channel2_IRQHandler   ; DMA1 Channel 2
                DCD     DMA1_Channel3_IRQHandler   ; DMA1 Channel 3
                DCD     DMA1_Channel4_IRQHandler   ; DMA1 Channel 4
                DCD     DMA1_Channel5_IRQHandler   ; DMA1 Channel 5
                DCD     DMA1_Channel6_IRQHandler   ; DMA1 Channel 6
                DCD     DMA1_Channel7_IRQHandler   ; DMA1 Channel 7
; ADC1/ADC2 ת������ж�
                DCD     ADC1_2_IRQHandler          ; ADC1_2
                DCD     USB_HP_CAN1_TX_IRQHandler  ; USB High Priority or CAN1 TX
                DCD     USB_LP_CAN1_RX0_IRQHandler ; USB Low  Priority or CAN1 RX0
                DCD     CAN1_RX1_IRQHandler        ; CAN1 RX1
                DCD     CAN1_SCE_IRQHandler        ; CAN1 SCE
; �ⲿ�ж��� 5~9�������жϳ���
                DCD     EXTI9_5_IRQHandler         ; EXTI Line 9..5
                DCD     TIM1_BRK_IRQHandler        ; TIM1 Break
                DCD     TIM1_UP_IRQHandler         ; TIM1 Update
                DCD     TIM1_TRG_COM_IRQHandler    ; TIM1 Trigger and Commutation
                DCD     TIM1_CC_IRQHandler         ; TIM1 Capture Compare
; ͨ�ö�ʱ�� 2 / 3 / 4��PWM �������ʱ�ж϶�������
                DCD     TIM2_IRQHandler            ; TIM2
                DCD     TIM3_IRQHandler            ; TIM3
                DCD     TIM4_IRQHandler            ; TIM4
                DCD     I2C1_EV_IRQHandler         ; I2C1 Event
                DCD     I2C1_ER_IRQHandler         ; I2C1 Error
                DCD     I2C2_EV_IRQHandler         ; I2C2 Event
                DCD     I2C2_ER_IRQHandler         ; I2C2 Error
                DCD     SPI1_IRQHandler            ; SPI1
                DCD     SPI2_IRQHandler            ; SPI2
; ����1��printf ͨ���������
                DCD     USART1_IRQHandler          ; USART1
                DCD     USART2_IRQHandler          ; USART2
                DCD     USART3_IRQHandler          ; USART3
; �ⲿ�ж��� 10~15�������жϳ���
                DCD     EXTI15_10_IRQHandler       ; EXTI Line 15..10
                DCD     RTC_Alarm_IRQHandler        ; RTC Alarm through EXTI Line
                DCD     USBWakeUp_IRQHandler       ; USB Wakeup from suspend
;
; ---------------------- ��������� ----------------------
__Vectors_End

; ������Ĵ�С = ������ַ - ��ʼ��ַ����������ʱ���õ����ֵ��
__Vectors_Size  EQU  __Vectors_End - __Vectors

; =============================================================================
; �������ġ������
; -----------------------------------------------------------------------------
; ���濪ʼ�������Ĵ��루ֻ�������� Flash ���
; =============================================================================
                AREA    |.text|, CODE, READONLY

; =============================================================================
; �������塿��λ������ Reset_Handler ���� �ϵ��ִ�еĵ�һ�δ���
; -----------------------------------------------------------------------------
; ִ�����̣�
;   �ϵ� -> Ӳ��װ�� SP �� PC -> ���� Reset_Handler
;        -> ���� SystemInit()   ����ʱ�ӡ������ж�������λ�õ�
;        -> ���� __main         C ���������룺��ʼ����ջ������ .bss������ .data
;        -> ������д�� main()
;
; �������� main() ��һ�д�Ķϵ㣬һ������ SystemInit ֮��Ż����С�
;
; ��������ָ���������ͣ�
;   LDR  R0, =SystemInit   �� SystemInit �����ĵ�ַװ�� R0
;   BLX  R0                ����ȥִ�У�ִ���껹������������ӣ�
;   LDR  R0, =__main       �� __main �ĵ�ַװ�� R0
;   BX   R0                ����ȥ�����ٻ���
; =============================================================================
; Reset handler
Reset_Handler    PROC
                 EXPORT  Reset_Handler             [WEAK]
     IMPORT  __main
     IMPORT  SystemInit
                 LDR     R0, =SystemInit
                 BLX     R0
                 LDR     R0, =__main
                 BX      R0
                 ENDP

; =============================================================================
; �����������ں��쳣��Ĭ�ϴ�������ȫ����ѭ����
; -----------------------------------------------------------------------------
; ����ÿһ�� Handler ��ֻ��һ�� "B ."������ԭ����ѭ����
;
; ΪʲôҪд��Щ��
;   ��������ÿһ������е�ַ�����ܿ��š�
;   ���ĳ���жϱ����ˣ�����û��д��Ӧ�Ĵ�������
;   ����ͻ�����������ѭ�� ���� Ҳ���ǡ���������
;
; ����ʵ�Ǹ������õ��Ŵ�������
;   ����ʱ�ó�����ͣ���� PC ͣ�����
;   ��֪�����ĸ��жϴ�����ȴû�б�����
;
; [WEAK] �������ţ�
;   ������� stm32f1xx_it.c ��д�� USART1_IRQHandler()��
;   �������ͻ�����д���Ǹ�����������Զ�ʧЧ��
; =============================================================================
; Dummy Exception Handlers (infinite loops which can be modified)

NMI_Handler     PROC
                EXPORT  NMI_Handler                [WEAK]
                B       .
                ENDP
; HardFault�������ܷɡ����ʷǷ���ַ��ջ�������󶼻��䵽���
;   Ĭ������ѭ����ʵ����Ŀ�ｨ���Լ���дһ�� HardFault_Handler��
;   ������ѳ����ֳ��ļĴ�����ӡ���������㶨λ���⡣
HardFault_Handler\
                PROC
                EXPORT  HardFault_Handler          [WEAK]
                B       .
                ENDP
MemManage_Handler\
                PROC
                EXPORT  MemManage_Handler          [WEAK]
                B       .
                ENDP
BusFault_Handler\
                PROC
                EXPORT  BusFault_Handler           [WEAK]
                B       .
                ENDP
UsageFault_Handler\
                PROC
                EXPORT  UsageFault_Handler         [WEAK]
                B       .
                ENDP
SVC_Handler     PROC
                EXPORT  SVC_Handler                [WEAK]
                B       .
                ENDP
DebugMon_Handler\
                PROC
                EXPORT  DebugMon_Handler           [WEAK]
                B       .
                ENDP
PendSV_Handler  PROC
                EXPORT  PendSV_Handler             [WEAK]
                B       .
                ENDP
SysTick_Handler PROC
                EXPORT  SysTick_Handler            [WEAK]
                B       .
                ENDP

; =============================================================================
; �������ߡ����������жϵ�Ĭ�����
; -----------------------------------------------------------------------------
; ������һ�� EXPORT �ǰѼ�ʮ���ж����ֶ�����Ϊ�����ţ�
; �������һ����������д�������м�û���κ�ָ���
; ���Ǿ�ȫ��ָ��ͬһ����ַ��Ҳ���Ǻ����Ǿ� "B ."��
;
; Ҳ����˵��40 ����жϹ���һ����ѭ����ڡ�
; ���� C ��ʵ�������κ�һ�����������ͻ��������ݱ����滻����
; =============================================================================
Default_Handler PROC

                EXPORT  WWDG_IRQHandler            [WEAK]
                EXPORT  PVD_IRQHandler             [WEAK]
                EXPORT  TAMPER_IRQHandler          [WEAK]
                EXPORT  RTC_IRQHandler             [WEAK]
                EXPORT  FLASH_IRQHandler           [WEAK]
                EXPORT  RCC_IRQHandler             [WEAK]
                EXPORT  EXTI0_IRQHandler           [WEAK]
                EXPORT  EXTI1_IRQHandler           [WEAK]
                EXPORT  EXTI2_IRQHandler           [WEAK]
                EXPORT  EXTI3_IRQHandler           [WEAK]
                EXPORT  EXTI4_IRQHandler           [WEAK]
                EXPORT  DMA1_Channel1_IRQHandler   [WEAK]
                EXPORT  DMA1_Channel2_IRQHandler   [WEAK]
                EXPORT  DMA1_Channel3_IRQHandler   [WEAK]
                EXPORT  DMA1_Channel4_IRQHandler   [WEAK]
                EXPORT  DMA1_Channel5_IRQHandler   [WEAK]
                EXPORT  DMA1_Channel6_IRQHandler   [WEAK]
                EXPORT  DMA1_Channel7_IRQHandler   [WEAK]
                EXPORT  ADC1_2_IRQHandler          [WEAK]
                EXPORT  USB_HP_CAN1_TX_IRQHandler  [WEAK]
                EXPORT  USB_LP_CAN1_RX0_IRQHandler [WEAK]
                EXPORT  CAN1_RX1_IRQHandler        [WEAK]
                EXPORT  CAN1_SCE_IRQHandler        [WEAK]
                EXPORT  EXTI9_5_IRQHandler         [WEAK]
                EXPORT  TIM1_BRK_IRQHandler        [WEAK]
                EXPORT  TIM1_UP_IRQHandler         [WEAK]
                EXPORT  TIM1_TRG_COM_IRQHandler    [WEAK]
                EXPORT  TIM1_CC_IRQHandler         [WEAK]
                EXPORT  TIM2_IRQHandler            [WEAK]
                EXPORT  TIM3_IRQHandler            [WEAK]
                EXPORT  TIM4_IRQHandler            [WEAK]
                EXPORT  I2C1_EV_IRQHandler         [WEAK]
                EXPORT  I2C1_ER_IRQHandler         [WEAK]
                EXPORT  I2C2_EV_IRQHandler         [WEAK]
                EXPORT  I2C2_ER_IRQHandler         [WEAK]
                EXPORT  SPI1_IRQHandler            [WEAK]
                EXPORT  SPI2_IRQHandler            [WEAK]
                EXPORT  USART1_IRQHandler          [WEAK]
                EXPORT  USART2_IRQHandler          [WEAK]
                EXPORT  USART3_IRQHandler          [WEAK]
                EXPORT  EXTI15_10_IRQHandler       [WEAK]
                EXPORT  RTC_Alarm_IRQHandler        [WEAK]
                EXPORT  USBWakeUp_IRQHandler       [WEAK]

; ������һ����ǩ����ͬһ����ڵ�ַ�����ͳһִ�е� "B ."
WWDG_IRQHandler
PVD_IRQHandler
TAMPER_IRQHandler
RTC_IRQHandler
FLASH_IRQHandler
RCC_IRQHandler
EXTI0_IRQHandler
EXTI1_IRQHandler
EXTI2_IRQHandler
EXTI3_IRQHandler
EXTI4_IRQHandler
DMA1_Channel1_IRQHandler
DMA1_Channel2_IRQHandler
DMA1_Channel3_IRQHandler
DMA1_Channel4_IRQHandler
DMA1_Channel5_IRQHandler
DMA1_Channel6_IRQHandler
DMA1_Channel7_IRQHandler
ADC1_2_IRQHandler
USB_HP_CAN1_TX_IRQHandler
USB_LP_CAN1_RX0_IRQHandler
CAN1_RX1_IRQHandler
CAN1_SCE_IRQHandler
EXTI9_5_IRQHandler
TIM1_BRK_IRQHandler
TIM1_UP_IRQHandler
TIM1_TRG_COM_IRQHandler
TIM1_CC_IRQHandler
TIM2_IRQHandler
TIM3_IRQHandler
TIM4_IRQHandler
I2C1_EV_IRQHandler
I2C1_ER_IRQHandler
I2C2_EV_IRQHandler
I2C2_ER_IRQHandler
SPI1_IRQHandler
SPI2_IRQHandler
USART1_IRQHandler
USART2_IRQHandler
USART3_IRQHandler
EXTI15_10_IRQHandler
RTC_Alarm_IRQHandler
USBWakeUp_IRQHandler

                B       .

                ENDP

; �ú�������ݰ� 4 �ֽڶ��롣
                ALIGN

; =============================================================================
; ������ˡ��Ѻ�ջ�ĳ�ʼ�������� C ��ģʽ����ѡһ��
; -----------------------------------------------------------------------------
; __MICROLIB �� Keil �ġ�΢�⡱���������С����������
;   ������ printf Ĭ�ϲ�֧�ָ��㡢��֧��ĳЩ��ʽ������
; �����̵� Keil ѡ���� useUlib = 0��Ҳ����û����΢�⣬����ʵ���ߵ��� ELSE ��֧��
;
; ����΢�⣺
;   ֻҪ�� __initial_sp / __heap_base / __heap_limit �������Ž��� C ������ˡ�
;
; û��΢�⣺
;   �����ṩ __user_initial_stackheap ������������� C ���ڴ���ô�á�
;   ����ֵԼ����
;     R0 = �ѵ���ʼ��ַ   = Heap_Mem
;     R1 = ջ����ַ       = Stack_Mem + Stack_Size
;     R2 = �ѵĽ�����ַ   = Heap_Mem + Heap_Size
;     R3 = ջ�׵�ַ       = Stack_Mem
; =============================================================================
;*******************************************************************************
; User Stack and Heap initialization
;*******************************************************************************
; ��������� __MICROLIB �꣨Ҳ����˵����΢�⣩
                 IF      :DEF:__MICROLIB           
                
                 EXPORT  __initial_sp
                 EXPORT  __heap_base
                 EXPORT  __heap_limit
                
; ����û��΢�⣬�����������
                 ELSE
                
                 IMPORT  __use_two_region_memory
                 EXPORT  __user_initial_stackheap
                 
; ��������� C �������������ã�������֪�Ѻ�ջ��λ�á�
__user_initial_stackheap

                 LDR     R0, =  Heap_Mem
                 LDR     R1, =(Stack_Mem + Stack_Size)
                 LDR     R2, = (Heap_Mem +  Heap_Size)
                 LDR     R3, = Stack_Mem
                 BX      LR

                 ALIGN

                 ENDIF

; END ���߻�������ļ����˽�����
                 END

