# to-build-an-OS-from-zero-1-

This is a respo that restores my codes and documents on my 1st try of building an OS from zero.

to put the kernel.bin into VHD, the command is as below :
dd if=kernel.bin of=C:\Users\18800\Desktop\OS_CODES\VDisk.vhd bs=512 count=10 seek=9 conv=notrunc

