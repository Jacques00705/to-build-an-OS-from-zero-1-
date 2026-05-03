; ==============================
; MBR 第一阶段引导程序
; 作用：
; 1. BIOS把本程序加载到 0x7C00
; 2. 程序初始化环境
; 3. 从硬盘第2扇区读取 loader
; 4. 放到内存 0x900
; 5. 跳到 0x900 执行第二阶段 loader
; ==============================


; loader装入的内存地址
LOADER_BASE_ADDR    equ 0x900

; loader所在磁盘扇区（LBA=2，第2扇区）
LOADER_START_SECTOR equ 0x2


; BIOS会把MBR加载到0x7c00执行
SECTION MBR vstart=0x7c00

    ; 初始化各段寄存器
    mov ax,cs
    mov ds,ax
    mov es,ax
    mov ss,ax
    mov fs,ax

    ; 初始化栈
    mov sp,0x7c00

    ; gs指向文本模式显存
    ; 0xB8000 是显存地址
    mov ax,0xb800
    mov gs,ax


; --------------------------------
; BIOS int10h 清屏
; AH=06 滚屏（可用于清屏）
; --------------------------------

    mov ax,0600h
    mov bx,0700h
    mov cx,0
    mov dx,184fh      ; 80列 x 25行
    int 10h


; --------------------------------
; 在屏幕左上角显示:
; 1 MBR
; 用于调试，说明MBR代码执行了
; --------------------------------

    mov byte [gs:0x00], '1'
    mov byte [gs:0x01], 0xA4

    mov byte [gs:0x02], ' '
    mov byte [gs:0x03], 0xA4

    mov byte [gs:0x04], 'M'
    mov byte [gs:0x05], 0xA4

    mov byte [gs:0x06], 'B'
    mov byte [gs:0x07], 0xA4

    mov byte [gs:0x08], 'R'
    mov byte [gs:0x09], 0xA4


; --------------------------------
; 调用读盘函数 rd_disk
;
; eax = 起始扇区号(LBA)
; bx  = 内存目标地址
; cx  = 读取扇区数
; --------------------------------

    mov eax,LOADER_START_SECTOR
    mov bx,LOADER_BASE_ADDR
    mov cx,1

    call rd_disk


; 跳到loader执行（第二阶段）
    jmp LOADER_BASE_ADDR



; ==========================================
; rd_disk
; 功能：
; 使用ATA PIO方式直接读硬盘
; 把指定扇区读入内存
; ==========================================

rd_disk:

    ; 保存参数
    mov esi,eax
    mov di,cx


; --------------------------
; 设置读多少扇区
; 端口 1F2
; --------------------------

    mov dx,0x1f2
    mov al,cl
    out dx,al


; --------------------------
; 设置LBA地址
;
; 1F3 = LBA 0-7位
; 1F4 = LBA 8-15位
; 1F5 = LBA 16-23位
; 1F6 = LBA 24-27位
; --------------------------

    mov eax,esi

    ; LBA低8位
    mov dx,0x1f3
    out dx,al


    ; LBA次低8位
    mov cl,8
    shr eax,cl

    mov dx,0x1f4
    out dx,al


    ; LBA次高8位
    shr eax,cl

    mov dx,0x1f5
    out dx,al


    ; LBA最高4位
    shr eax,cl

    and al,0x0f

    ; 1110xxxx
    ; E0表示：
    ; LBA模式
    ; 主盘
    or al,0xe0

    mov dx,0x1f6
    out dx,al


; --------------------------
; 发出读命令
; 0x20 = READ SECTOR
; 端口1F7
; --------------------------

    mov dx,0x1f7

    mov al,0x20
    out dx,al



; --------------------------
; 等待硬盘准备好
;
; 检查状态：
; BSY=0 (不忙)
; DRQ=1 (数据准备好了)
; --------------------------

.not_ready:

    nop

    in al,dx

    and al,0x88

    cmp al,0x08

    jnz .not_ready



; --------------------------
; 开始读数据
;
; 一个扇区:
; 512字节
;
; 每次 in ax 读2字节
;
; 512 / 2 = 256次
; --------------------------

    mov ax,di

    mov dx,256

    mul dx

    mov cx,ax

    mov dx,0x1f0


.go_on:

    ; 从硬盘数据端口读2字节
    in ax,dx

    ; 写到内存[BX]
    mov [bx],ax

    ; 下一个地址
    add bx,2

    loop .go_on

    ret


times 510 - ($-$$) db 0
dw 0xaa55