DA_32   equ     4000h   ;32位
DA_C    equ     98h     ;只执行代码段的属性
DA_DRW  equ     92h     ;可读写的数据段
DA_DRWA equ     93h     ;存在的已访问的可读写的
DA_LDT  equ     82h

SA_TIL  equ     4

%macro Descriptor 3
    dw %2 & 0FFFFh  ;段界限1
    dw %1 & 0FFFFh  ;段基址1
    db (%1 >> 16) & 0FFh    ;段基址2
    dw ((%2 >> 8) & 0F00h) | (%3 & 0F0FFh) ;属性1 + 段界限2 + 属性2
    db (%1 >> 24) & 0FFh    ;段基址3
%endmacro

org 0100h  ;0100h is available under DOS 
    jmp PM_BEGIN

[SECTION .gdt]
;GDT
;                                   段基址                 段界限           属性
PM_GDT:                 Descriptor      0,                     0,           0
PM_DESC_CODE32:         Descriptor      0,      SegCode32Len - 1,   DA_C + DA_32
PM_DESC_DATA:           Descriptor      0,            DATALEN -1,   DA_DRW
PM_DESC_STACK:          Descriptor      0,            TopOfStack,   DA_DRWA + DA_32
PM_DESC_TEST:           Descriptor 0200000h,              0FFFFh,   DA_DRW
PM_DESC_VIDEO:          Descriptor  0B8000h,              0FFFFh,   DA_DRW

LABEL_DESC_LDT:         Descriptor      0,            LDTLen - 1,   DA_LDT

PM_DESC_CODE_DEST:      Descriptor      0,     SegCodeDestLen -1,   DA_C + DA_32    
PM_CALL_GATE_TEST:   ;调用门不能用宏，直接拼
dw 00000h 
dw SelectorCodeDest
dw 08c00h
dw 00000h 

;end of definition GDT

GdtLen equ $ - PM_GDT
GdtPtr dw GdtLen - 1
dd 0 ; GDT 基地址

; GDT选择子
SelectorCode32 equ PM_DESC_CODE32 - PM_GDT
SelectorDATA   equ PM_DESC_DATA - PM_GDT
SelectorSTACK  equ PM_DESC_STACK - PM_GDT
SelectorTEST   equ PM_DESC_TEST - PM_GDT
SelectorVIDEO  equ PM_DESC_VIDEO - PM_GDT
SelectorLDT    equ LABEL_DESC_LDT - PM_GDT

SelectorCodeDest equ PM_DESC_CODE_DEST - PM_GDT
SelectorCallGateTest equ PM_CALL_GATE_TEST - PM_GDT
; END of [SECTION .gdt]

[SECTION .data1]
ALIGN 32
[BITS 32] 
PM_DATA:
PMMessage: db "Protected Mode", 0
OffsetPMMessage equ PMMessage - $$
DATALEN equ $ - PM_DATA
; END of [SECTION .data1]

[SECTION .gs]
ALIGN 32
[BITS 32] 
PM_STACK:
    times 512 db 0
TopOfStack equ $ - PM_STACK - 1
; END of [SECTION .gs]

[SECTION .s16] ; 16位的代码段
[BITS 16]
PM_BEGIN:
    mov ax,cs
    mov ds,ax
    mov es,ax
    mov ss,ax
    mov sp,0100h

    ;初始化32位代码段
    xor eax,eax
    mov ax,cs
    shl eax,4
    add eax, PM_SEG_CODE32
    mov word [PM_DESC_CODE32 + 2],ax
    shr eax,16
    mov byte [PM_DESC_CODE32 + 4],al
    mov byte [PM_DESC_CODE32 + 7],ah

    ;初始化32位数据段
    xor eax,eax
    mov ax,ds
    shl eax,4
    add eax, PM_DATA
    mov word [PM_DESC_DATA + 2],ax
    shr eax,16
    mov byte [PM_DESC_DATA + 4],al
    mov byte [PM_DESC_DATA + 7],ah

    ;初始化32位堆栈段
    xor eax,eax
    mov ax,ds
    shl eax,4
    add eax, PM_STACK
    mov word [PM_DESC_STACK + 2],ax
    shr eax,16
    mov byte [PM_DESC_STACK + 4],al
    mov byte [PM_DESC_STACK + 7],ah

    ;初始化32位LDT段
    xor eax,eax
    mov ax,ds
    shl eax,4
    add eax, LABEL_LDT
    mov word [LABEL_DESC_LDT + 2],ax
    shr eax,16
    mov byte [LABEL_DESC_LDT + 4],al
    mov byte [LABEL_DESC_LDT + 7],ah
    
    ;初始化32位la段,写到LDT里
    xor eax,eax
    mov ax,ds
    shl eax,4
    add eax, LABEL_CODE_A
    mov word [LABEL_LDT_DESC_CODEA + 2],ax
    shr eax,16
    mov byte [LABEL_LDT_DESC_CODEA + 4],al
    mov byte [LABEL_LDT_DESC_CODEA + 7],ah

    ;初始化调用门目标代码段
    xor eax,eax
    mov ax,ds
    shl eax,4
    add eax, PM_SEG_CODE_DEST
    mov word [PM_DESC_CODE_DEST + 2],ax
    shr eax,16
    mov byte [PM_DESC_CODE_DEST + 4],al
    mov byte [PM_DESC_CODE_DEST + 7],ah

    ;加载GDTR
    xor eax,eax
    mov ax,ds
    shl eax,4
    add eax,PM_GDT
    mov dword [GdtPtr + 2],eax
    lgdt [GdtPtr]

    ;A20
    cli
    
    in al,92h
    or al,00000010b
    out 92h,al 

    ;切换到保护模式
    mov eax,cr0
    or eax,1
    mov cr0,eax

    jmp dword SelectorCode32:0


[SECTION .s32] ; 32位的代码段
[BITS 32]
PM_SEG_CODE32:
    mov ax,SelectorDATA ;通过数据段的选择子放入ds,就可以用段+偏移进行寻址
    mov ds,ax

    mov ax,SelectorTEST ;通过测试段的选择子放入es,就可以用段+偏移进行寻址
    mov es,ax

    mov ax,SelectorVIDEO 
    mov gs,ax

    mov ax,SelectorSTACK 
    mov ss,ax
    mov esp,TopOfStack

    mov ah,0ch
    xor esi,esi
    xor edi,edi
    mov esi,OffsetPMMessage
    mov edi,(80 * 10 + 0) * 2

    cld

.1: 
    lodsb
    test al,al
    jz .2
    mov [gs:edi],ax
    add edi,2
    jmp .1

.2: ;显示完毕

    ;load LDT
    ;mov ax,SelectorLDT
    ;lldt ax
    ;jmp SelectorLDTCodeA:0

    call SelectorCallGateTest:0
    jmp $


SegCode32Len equ $ - PM_SEG_CODE32


[Section .ldt]
ALIGN 32
[BITS 32]
LABEL_LDT:
;LDT 
;                                   段基址                 段界限           属性
LABEL_LDT_DESC_CODEA:   Descriptor      0,           CodeALen -1,      DA_C+DA_32

LDTLen equ $ - LABEL_LDT
;选择子
SelectorLDTCodeA equ LABEL_LDT_DESC_CODEA - LABEL_LDT + SA_TIL

[SECTION .la]
ALIGN 32
[BITS 32]
LABEL_CODE_A:
    mov ax,SelectorVIDEO
    mov gs,ax
    mov edi,(80*5+0)*2
    mov ah,0ch
    mov al,'D'
    mov [gs:edi],ax

    jmp $
CodeALen equ $ - LABEL_CODE_A

[SECTION .sdest] ; 调用门
ALIGN 32
[BITS 32]
PM_SEG_CODE_DEST:
    mov ax,SelectorVIDEO
    mov gs,ax
    mov edi,(80*18+0)*2
    mov ah,0ch
    mov al,'G'
    mov [gs:edi],ax

    retf

SegCodeDestLen equ $ - PM_SEG_CODE_DEST
;end of 调用门








