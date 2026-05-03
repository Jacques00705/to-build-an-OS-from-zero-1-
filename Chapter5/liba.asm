[BITS 16]
[global printInOS] ;在光标处打印内容
[global putchar]   ;输出一个字符
[global getch]     ;获得键盘的输入
[global clearScreen]
[global powerOFF]
[global systime]

systime:
	pusha
	mov al,4	;hour
	out 70h,al
	in  al,71h
	mov ah,al
	mov cl,4
	shr ah,cl
	and al,00001111b
	add ah,30h
	add al,30h

	mov dx,ax
	mov al,dh
	mov bh,0
	mov ah,0Eh
	int 10h
	
	mov al,dl
	mov bh,0
	mov ah,0Eh
	int 10h
	
	mov al, ':'
	mov bh,0
	mov ah,0Eh
	int 10h
	
	;-------minute--------

	mov al,2	;minute
	out 70h,al
	in  al,71h
	mov ah,al
	mov cl,4
	shr ah,cl
	and al,00001111b
	add ah,30h
	add al,30h

	mov dx,ax
	mov al,dh
	mov bh,0
	mov ah,0Eh
	int 10h
	
	mov al,dl
	mov bh,0
	mov ah,0Eh
	int 10h
	
	mov al, ':'
	mov ah,0Eh
	int 10h
;-------------------seconde
	
	mov al,0	;minute
	out 70h,al
	in  al,71h
	mov ah,al
	mov cl,4
	shr ah,cl
	and al,00001111b
	add ah,30h
	add al,30h

	mov dx,ax
	mov al,dh
	mov bh,0
	mov ah,0Eh
	int 10h
	
	mov al,dl
	mov bh,0
	mov ah,0Eh
	int 10h
	
	mov al,0Ah
	mov bh,0
	mov ah,0Eh
	int 10h
	
	mov al,0Dh
	mov bh,0
	mov ah,0Eh
	int 10h
	
	popa
	retf

powerOFF:
    mov ax,5307h
    mov bx,0001h
    mov cx,0003h
    int 15h

clearScreen:
    push ax 
    mov ax,0003h
    int 10h 
    pop ax 
    retf 

getch:          ;这是一个函数，我们从键盘中读取一个字符到tempc变量，使用16号中断
    mov ah,0    ;功能号
    int 16h
    mov ah,0    ;读取字符，al存的是读的字符，置ah为0，作返回值
    retf

putchar:        ;在光标处打印一个字符，使用10号中断
    pusha
    mov bp,sp
    add bp,16+4 ;参数地址
    mov al,[bp] ;al=要打印的字符
    mov bh,0    ;bh = 页码
    mov ah,0Eh  ;0Eh是中断
    int 10h
    popa
    retf

printInOS:      ;在指定位置显示字符串
    pusha
    mov si,sp   ;在我们的printInPos中，我们用到了bp,所以我们用si来为参数寻址
    add si,16+4 ;首个参数的地址
    mov ax,cs
    mov ds,ax
    mov bp,[si] ;bp指向当前串的偏移地址
    mov ax,ds   ;es:bp = 串地址
    mov es,ax   ;置es=ds
    mov cx,[si+4]   ;cs=串长
    mov ax,1301h    ;ah=13功能号，al-01表示字符串显示完毕后，光标应置于串的末尾
    mov bx,0007h    ;bh=0表示0号页,bl=07表示黑底白字
    mov dh,[si+8]   ;行号=0
    mov dl,[si+12]  ;列号=0
    int 10h         ;

    popa
    retf