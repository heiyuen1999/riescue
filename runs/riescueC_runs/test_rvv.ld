OUTPUT_ARCH("riscv")
ENTRY(_start)

MEMORY {
  ROM (rx) : ORIGIN = 0x80000000, LENGTH = 128M
  RAM (rwx) : ORIGIN = 0x80200000, LENGTH = 128M
}

SECTIONS {
  .text : {
    *(.text)
  } > ROM
  .data : {
    *(.data)
  } > RAM
}
