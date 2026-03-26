;#test.author     developer@company.com
;#test.arch       rv64
;#test.priv       machine
;#test.env        bare_metal

.include "example_test_equates.inc"
.include "example_test_macros.inc"
.include "example_test_loader.inc"
.include "example_test_syscalls.inc"
.include "example_test_trap_handler_m.inc"
.include "example_test_trap_handler_s.inc"
.include "example_test_os.inc"
.include "example_test_eot.inc"
.include "example_test_scheduler.inc"
.section .code, "ax"

test_setup:
    # Executed before each test, exactly once
    ;#test_passed()
	li t0, os_passed_addr
	ld t1, 0(t0)
	jr t1

;#random_data(name=test_data, type=bits32, and_mask=0xfffffff0)

;#discrete_test(test=test01)
test01:
    li t0, test_data
    li t1, 0xdeadbeef
    add t2, t0, t1

    bne t2, x0, test01_pass
    ;#test_failed()
	li t0, os_failed_addr
	ld t1, 0(t0)
	jr t1

test01_pass:
    ;#test_passed()
	li t0, os_passed_addr
	ld t1, 0(t0)
	jr t1

test_cleanup:
    # Executed after all tests are run, exactly once
    ;#test_passed()
	li t0, os_passed_addr
	ld t1, 0(t0)
	jr t1

.section .data