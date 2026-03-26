.globl _start
_start:
    vsetivli x0, 8, e8, m1
    addi a0, zero, 1
    ebreak
