        .syntax unified
        .arm
        .cpu arm7tdmi
        .text
        .global _start
_start:
        mov   r0, #0               @ 0x00
        mov   r1, #0               @ 0x04
        mov   r2, #0               @ 0x08
        mov   r3, #0               @ 0x0C
        mov   r4, #0               @ 0x10
        mov   r7, #0               @ 0x14
        mov   pc, #0x40            @ 0x18  jump: immediate
        mov   r0, #7               @ 0x1C  must NOT execute (flushed)
        mov   r0, #F               @ 0x20  must NOT execute (flushed)
        
        .org  0x40
        mov   r1, #1               @ 0x40  r1 = 1
        mov   r5, #0x80            @ 0x44  r5 = 0x80
        mov   pc, r5               @ 0x48  jump: register
        mvn   r1, #0               @ 0x4C  must NOT execute
        mvn   r1, #0               @ 0x50  must NOT execute

        .org  0x80
        mov   r2, #2               @ 0x80  r2 = 2
        mvn   r6, #0xC0            @ 0x84  r6 = 0xFFFFFF3F  (~0xC0)
        mov   lr, pc               @ 0x88  lr = 0x90  (PC + 8 = return address)
        mvn   pc, r6               @ 0x8C  "call": pc = ~r6 = 0xC0
        mov   r4, #4               @ 0x90  runs only AFTER the return
done:   b     done                 @ 0x94

        .org  0xC0                 @ subroutine
        mov   r3, #3               @ 0xC0  r3 = 3
        mov   r7, r4               @ 0xC4  r7 = 0 (r4 must not be set yet)
        mov   pc, lr               @ 0xC8  return to 0x90
        mvn   r3, #0               @ 0xCC  must NOT execute
        mvn   r3, #0               @ 0xD0  must NOT execute
