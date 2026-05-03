org 7C00h

start:
    cli                 ; 改栈前关中断

    xor ax,ax
    mov ds,ax
    mov es,ax
    mov ss,ax
    mov sp,7C00h        ; 栈放在引导扇区下方

    sti                 ; 开中断
    cld                 ; 清方向标志

    ; 统一 CS = 0，避免 BIOS 给 07C0:0000 的情况
    jmp 0000:main

main:
    call Disp

hang:
    jmp hang


Disp:
    mov bp,BootMsg      ; ES:BP -> 字符串地址
    mov cx,15           ; "Hello, OS World!" 共15字符

    mov ax,1301h        ; AH=13 显示字符串, AL=01 更新光标
    mov bx,000Ch        ; 页0，亮红色

    mov dh,0            ; 第0行
    mov dl,0            ; 第0列

    int 10h

    ret


BootMsg:
    db "Hello, OS World!"


times 510-($-$$) db 0
dw 0AA55h




