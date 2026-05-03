LOADER_BASE_ADDR    equ 0x900
section loader vstart=LOADER_BASE_ADDR

;KERNEL_BASE_ADDR:从loader jmp到的物理位置，同时也是kernel.bin从硬盘中加载的物理位置 
KERNEL_BASE_ADDR equ 0x1500
;从第9号扇区开始写入kernel.bin 
KERNEL_START_SECTOR equ 0x9


mov ax,0xb800
mov es,ax

mov byte [es:0x00],'O'
mov byte [es:0x01],0x07
mov byte [es:0x02],'K'
mov byte [es:0x03],0x06

mov eax,KERNEL_START_SECTOR
mov bx,KERNEL_BASE_ADDR
mov cx,1
call rd_disk

jmp KERNEL_BASE_ADDR

;-----------------------------LBA 方式读取硬盘
rd_disk:
    ;eax LBA的扇区号
    ;bx 数据写入的内存地址
    ;cx 读入的扇区数

    mov esi,eax
    mov di,cx

;read disk
    mov dx,0x1f2
    mov al,cl
    out dx,al
    mov eax,esi

    mov dx,0x1f3
    out dx,al

    mov cl,8
    shr eax,cl 
    mov dx,0x1f4 
    out dx,al
    
    shr eax,cl
    mov dx,0x1f5
    out dx,al 

    shr eax,cl
    and al,0x0f
    or al,0xe0
    mov dx,0x1f6
    out dx,al 

    mov dx,0x1f7
    mov al,0x20
    out dx,al

; check the condition of disk 
    .not_ready:
    nop
    in al,dx
    and al,0x88
    cmp al,0x08
    jnz .not_ready

    ;read the data
    mov ax,di
    mov dx,256
    mul dx
    mov cx,ax
    mov dx,0x1f0

    .go_on:
    in ax,dx
    mov [bx],ax
    add bx,2
    loop .go_on
    ret