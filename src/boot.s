/* Bootloader runs after firmware initialization to load an operating system kernel into memory*/
/* Multiboot header the data structure near the beginning of an OS kernel image so a 
    multiboot-compliant bootloader (in this case GNU GRUB can recognize, load, and hand control to it*/

/* Constants for the multiboot header */
.set ALIGN,    1<<0 /* Align loaded modules on page boundaries */
.set MEMINFO,  1<<1 /* provide memory map */
.set FLAGS,    ALIGN | MEMINFO /* multiboot flag field*/
.set MAGIC,    0x1BADB002 /* lets bootloader find the header */
.set CHECKSUM, -(MAGIC + FLAGS) /* checksum of above to prove to bootloader that the signature is a valid multiboot header*/

/* 
Declare a multiboot header that marks the program as a kernel. The multiboot header sits
in the first 8 KiB of memory aligned at a 32 bit (or 4 byte) boundary. 
*/
.section .multiboot
.align 4
.long MAGIC
.long FLAGS
.long CHECKSUM

/* 
C++ fully relies on the stack to store variables, function arguments, and return addresses. Since the multiboot
standard doesn't define the value of the stack pointer register, it's up to the kernel to provide a stack. This code creates a symbol
at the bottom of it, then allocates 16,384 bytes and then creates a symbol at the top. In x86, the stack grows downwards
*/
.section .bss
.align 16
stack_bottom:
.skip 16384 # 16 KiB
stack_top:

/* 
The linker script specifies _start as the entry point to the kernel and the bootloader will jump to this position once the kernel has loaded
*/
.section .text
.global _start
.type _start, @function
_start:

    # To set up the stack, we set the esp register to point to the top of the stack 
    mov $stack_top, %esp

    # enter the high-level kernel
    call kernel_main

    /*  
    If the system has nothing more to do, put the computer in an infinite loop:
     1) disable interupts with cli (clear interrupt)
     2) wait for the next interrupt to arrive with hlt
     3) jump to the hlt instruction
    */

    cli
1:  hlt
    jmp 1b

.size _start, . - _start

