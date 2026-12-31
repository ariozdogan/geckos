/* linker links boot.s and kernel.cpp into the final kernel program usable by the bootloader */

ENTRY(_start)

/* Tell where various sections of the object files will be put in the final kernel image */
SECTIONS {
    /* the first MiB of ram on an x86 PC is reserved for legacy firmware data and on some systems it's after that mark to. Setting the start offset by 2 MiB
    allows for a safer startup*/
    . = 2M;

    /* load the multiboot header and then .text section*/
    .text BLOCK(4K) : ALIGN(4K) {
        *(.multiboot)
        *(.text)
    }

    	/* Read-only data. */
	.rodata BLOCK(4K) : ALIGN(4K) {
		*(.rodata)
	}

	/* Read-write data (initialized) */
	.data BLOCK(4K) : ALIGN(4K) {
		*(.data)
	}

	/* Read-write data (uninitialized) and stack */
	.bss BLOCK(4K) : ALIGN(4K) {
		*(COMMON)
		*(.bss)
	}
}