
;#test.arch       rv64
;#test.priv       user super
;#test.env        bare_metal
;#test.paging     sv39 sv48 sv57

.include "virtual_memory_equates.inc"
.include "virtual_memory_macros.inc"
.include "virtual_memory_loader.inc"
.include "virtual_memory_syscalls.inc"
.include "virtual_memory_trap_handler_m.inc"
.include "virtual_memory_trap_handler_s.inc"
.include "virtual_memory_os.inc"
.include "virtual_memory_eot.inc"
.include "virtual_memory_scheduler.inc"
.section .code, "ax"

test_setup:
    ;#test_passed()
	li t0, os_passed_addr
	ld t1, 0(t0)
	jr t1

;#random_data(name=my_word, type=bits32, and_mask=0xFFFFFFFF)

;#random_addr(name=physical_address, type=physical)
;#random_addr(name=virtual_address,  type=linear)
;#page_mapping(lin_name=virtual_address, phys_name=physical_address, v=1, r=1, w=1, a=1, d=1, pagesize=['any'])

;#discrete_test(test=test_paging)
test_paging:
    li t0, virtual_address
    lw t1, 0(t0)
    li t2, my_word
    beq t1, t2, paging_passed # Assert the loaded virtual address is reading data correctly
    ;#test_failed()
	li t0, os_failed_addr
	ld t1, 0(t0)
	jr t1
paging_passed:
    ;#test_passed()
	li t0, os_passed_addr
	ld t1, 0(t0)
	jr t1

test_cleanup:
    ;#test_passed()
	li t0, os_passed_addr
	ld t1, 0(t0)
	jr t1

.section .data
;#init_memory @virtual_address
.section .virtual_address, "ax"

    .word my_word
