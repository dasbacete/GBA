.global _start

_start:
    B reset

reset:
    LDR sp, =__stack_top__

    LDR r0, =__bss_start__
    LDR r1, =__bss_end__
    MOV r2, #0

clear_bss:
    CMP r0, r1
    STRLO r2, [r0], #4
    BLO clear_bss

    BL main

hang:
    B hang
