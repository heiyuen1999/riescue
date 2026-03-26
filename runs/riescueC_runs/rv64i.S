;#test.name       sample_test
;#test.author     dkoshiya@tenstorrent.com
;#test.arch       rv64
;#test.priv       user
;#test.env        test_env_bare_metal
;#test.cpus       1
;#test.paging     sv48
;#test.category   arch
;#test.class      vector
;#test.features   ext_v.enable ext_fp.disable
.include "rv64i_equates.inc"

.include "rv64i_pagetables.inc"
.include "rv64i_macros.inc"
.include "rv64i_loader.inc"
.include "rv64i_syscalls.inc"
.include "rv64i_trap_handler_m.inc"
.include "rv64i_trap_handler_s.inc"
.include "rv64i_os.inc"
.include "rv64i_eot.inc"
.include "rv64i_scheduler.inc"
.section .code

test_setup:
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test1 : ADD
########################

;#discrete_test(test=test1)
test1:
	li x12, 0xc1e0293c4a4b5445
	li x14, 0xb6ba8a189c5e9bde
add_0_sv48_user :
	add x7,x12,x14
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test2 : LD
########################

;#discrete_test(test=test2)
test2:
;#random_addr(name=ld_0_sv48_user_lin, type=linear, size=0x1000, and_mask=0xfffffffffffff000)
;#random_addr(name=ld_0_sv48_user_phy, type=physical, size=0x1000, and_mask=0xfffffffffffff000)
;#page_mapping(lin_name=ld_0_sv48_user_lin, phys_name=ld_0_sv48_user_phy, v=1, r=1, w=1, a=1, d=1)
	li x16,ld_0_sv48_user_lin
ld_0_sv48_user: ld x18,0x0(x16)
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test3 : LB
########################

;#discrete_test(test=test3)
test3:
;#random_addr(name=lb_0_sv48_user_lin, type=linear, size=0x1000, and_mask=0xfffffffffffff000)
;#random_addr(name=lb_0_sv48_user_phy, type=physical, size=0x1000, and_mask=0xfffffffffffff000)
;#page_mapping(lin_name=lb_0_sv48_user_lin, phys_name=lb_0_sv48_user_phy, v=1, r=1, w=1, a=1, d=1)
	li x19,lb_0_sv48_user_lin
lb_0_sv48_user: lb x3,0x30(x19)
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test4 : LWU
########################

;#discrete_test(test=test4)
test4:
;#random_addr(name=lwu_0_sv48_user_lin, type=linear, size=0x1000, and_mask=0xfffffffffffff000)
;#random_addr(name=lwu_0_sv48_user_phy, type=physical, size=0x1000, and_mask=0xfffffffffffff000)
;#page_mapping(lin_name=lwu_0_sv48_user_lin, phys_name=lwu_0_sv48_user_phy, v=1, r=1, w=1, a=1, d=1)
	li x4,lwu_0_sv48_user_lin
lwu_0_sv48_user: lwu x23,0x478(x4)
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test5 : SUB
########################

;#discrete_test(test=test5)
test5:
	li x7, 0xee2d39e5ba70d
	li x17, 0x12
sub_0_sv48_user :
	sub x14,x7,x17
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test6 : JALR
########################

;#discrete_test(test=test6)
test6:
	j jalr_0_sv48_user
jump_jalr_0_sv48_user_passed :
	add x18, x21, x10
	addi x5, x23, 0x3c
	addi x9, x24, 0x66
	addi x15, x6, 0xd
	sub x12, x4, x13
	add x22, x26, x1
	sub x8, x25, x27
	add x16, x3, x11
	sub x31, x28, x20
	add x30, x14, x19
	add x7, x29, x17
	add x18, x21, x10
	addi x5, x23, 0x1
	sub x9, x24, x15
	addi x6, x12, 0x30
	addi x4, x13, 0x9
	sub x22, x26, x1
	add x8, x25, x27
	sub x16, x3, x11
	addi x31, x28, 0x3c
	sub x20, x30, x14
	add x19, x7, x29
	sub x17, x18, x21
	addi x10, x5, 0x8
	sub x23, x9, x24
	add x15, x6, x12
	addi x4, x13, 0x138
	add x22, x26, x1
	add x8, x25, x27
	sub x16, x3, x11
	add x31, x28, x20
	addi x30, x14, 0x10
	add x19, x7, x29
	addi x17, x18, 0xfa
	sub x21, x10, x5
	addi x23, x9, 0x3
	add x24, x15, x6
	addi x12, x4, 0x0
	add x13, x22, x26
	addi x1, x8, 0x17
	add x25, x27, x16
	add x3, x11, x31
	add x28, x20, x30
	addi x14, x19, 0x1
	addi x7, x29, 0x341
	addi x17, x18, 0x5c
	addi x21, x10, 0x0
	add x5, x23, x9
	add x24, x15, x6
	sub x12, x4, x13
	add x22, x26, x1
	addi x8, x25, 0x47e
	sub x27, x16, x3
	addi x11, x31, 0x4
	sub x28, x20, x30
	add x14, x19, x7
	sub x29, x17, x18
	add x21, x10, x5
	addi x23, x9, 0xb3
	sub x24, x15, x6
	sub x12, x4, x13
	add x22, x26, x1
	sub x8, x25, x27
	sub x16, x3, x11
	sub x31, x28, x20
	add x30, x14, x19
	sub x7, x29, x17
	add x18, x21, x10
	addi x5, x23, 0x71
	add x9, x24, x15
	add x6, x12, x4
	sub x13, x22, x26
	sub x1, x8, x25
	sub x27, x16, x3
	add x11, x31, x28
	add x20, x30, x14
	add x19, x7, x29
	sub x17, x18, x21
	add x10, x5, x23
	addi x9, x24, 0x6b9
	add x15, x6, x12
	addi x4, x13, 0x32
	addi x22, x26, 0x63
	sub x1, x8, x25
	addi x27, x16, 0x94
	sub x3, x11, x31
	sub x28, x20, x30
	addi x14, x19, 0x2a7
	addi x7, x29, 0x19
	add x17, x18, x21
	sub x10, x5, x23
	sub x9, x24, x15
	add x6, x12, x4
	add x13, x22, x26
	addi x1, x8, 0x2c
	add x25, x27, x16
	addi x3, x11, 0x0
	sub x31, x28, x20
	add x30, x14, x19
	addi x7, x29, 0x5
	sub x17, x18, x21
	sub x10, x5, x23
	addi x9, x24, 0x4
	sub x15, x6, x12
	addi x4, x13, 0x1
	addi x22, x26, 0x7
	add x1, x8, x25
	sub x27, x16, x3
	sub x11, x31, x28
	sub x20, x30, x14
	sub x19, x7, x29
	addi x17, x18, 0x0
	sub x21, x10, x5
	sub x23, x9, x24
	sub x15, x6, x12
	addi x4, x13, 0x2c8
	sub x22, x26, x1
	sub x8, x25, x27
	sub x16, x3, x11
	add x31, x28, x20
	sub x30, x14, x19
	addi x7, x29, 0x3c
	add x17, x18, x21
	add x10, x5, x23
	add x9, x24, x15
	sub x6, x12, x4
	add x13, x22, x26
	add x1, x8, x25
	addi x27, x16, 0x9c
	sub x3, x11, x31
	add x28, x20, x30
	add x14, x19, x7
	addi x29, x17, 0x0
	add x18, x21, x10
	sub x5, x23, x9
	sub x24, x15, x6
	add x12, x4, x13
	sub x22, x26, x1
	addi x8, x25, 0x0
	sub x27, x16, x3
	addi x11, x31, 0x8
	add x28, x20, x30
	add x14, x19, x7
	sub x29, x17, x18
	add x21, x10, x5
	sub x23, x9, x24
	add x15, x6, x12
	addi x4, x13, 0x34
	addi x22, x26, 0x1
	add x1, x8, x25
	add x27, x16, x3
	sub x11, x31, x28
	add x20, x30, x14
	sub x19, x7, x29
	addi x17, x18, 0x0
	add x21, x10, x5
	addi x23, x9, 0xa5
	addi x24, x15, 0xa3
	sub x6, x12, x4
	addi x13, x22, 0x1
	sub x26, x1, x8
	addi x25, x27, 0x3f9
	add x16, x3, x11
	add x31, x28, x20
	add x30, x14, x19
	add x7, x29, x17
	addi x18, x21, 0x38
	add x10, x5, x23
	sub x9, x24, x15
	addi x6, x12, 0x1
	add x4, x13, x22
	add x26, x1, x8
	addi x25, x27, 0x27
	addi x16, x3, 0x0
	addi x11, x31, 0x2e
	add x28, x20, x30
	sub x14, x19, x7
	sub x29, x17, x18
	add x21, x10, x5
	sub x23, x9, x24
	addi x15, x6, 0x5
	sub x12, x4, x13
	sub x22, x26, x1
	sub x8, x25, x27
	sub x16, x3, x11
	add x31, x28, x20
	add x30, x14, x19
	addi x7, x29, 0x0
	addi x17, x18, 0x1
	add x21, x10, x5
	sub x23, x9, x24
	addi x15, x6, 0x18
	sub x12, x4, x13
	sub x22, x26, x1
	add x8, x25, x27
	addi x16, x3, 0x1
	sub x11, x31, x28
	add x20, x30, x14
	addi x19, x7, 0x1c
	sub x29, x17, x18
	addi x21, x10, 0x27
	addi x5, x23, 0x2
	addi x9, x24, 0xde
	add x15, x6, x12
	sub x4, x13, x22
	addi x26, x1, 0x0
	sub x8, x25, x27
	add x16, x3, x11
	add x31, x28, x20
	addi x30, x14, 0x50f
	addi x19, x7, 0x1
	addi x29, x17, 0x2
	add x18, x21, x10
	sub x5, x23, x9
	addi x24, x15, 0x78
	sub x6, x12, x4
	sub x13, x22, x26
	addi x1, x8, 0x0
	addi x25, x27, 0x4
	add x16, x3, x11
	add x31, x28, x20
	sub x30, x14, x19
	addi x7, x29, 0x84
	addi x17, x18, 0xd
	add x21, x10, x5
	sub x23, x9, x24
	addi x15, x6, 0x94
	addi x12, x4, 0xb
	addi x13, x22, 0x7
	add x26, x1, x8
	addi x25, x27, 0x2d1
	addi x16, x3, 0x0
	sub x11, x31, x28
	addi x20, x30, 0xdd
	sub x14, x19, x7
	sub x29, x17, x18
	sub x21, x10, x5
	add x23, x9, x24
	add x15, x6, x12
	addi x4, x13, 0xd6
	addi x22, x26, 0x1c
	addi x1, x8, 0x8
	addi x25, x27, 0x1f
	add x16, x3, x11
	sub x31, x28, x20
	sub x30, x14, x19
	addi x7, x29, 0x102
	add x17, x18, x21
	addi x10, x5, 0x3
	addi x23, x9, 0x6
	add x24, x15, x6
	add x12, x4, x13
	addi x22, x26, 0x6
	sub x1, x8, x25
	add x27, x16, x3
	sub x11, x31, x28
	j jump_jalr_0_sv48_user_post
jalr_0_sv48_user :
	la x20,jump_jalr_0_sv48_user_passed
	jalr x17,0(x20)
;#test_failed()
	li x31, 0xf0000002  # Test Failed; End test with fail
	ecall
jump_jalr_0_sv48_user_post :
	nop
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test7 : OR
########################

;#discrete_test(test=test7)
test7:
	li x4, 0x57
	li x26, 0x0
or_0_sv48_user :
	or x14,x4,x26
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test8 : SLTI
########################

;#discrete_test(test=test8)
test8:
	li x25,0x8000000000000000
slti_0_sv48_user :
	slti x31,x25,0x148
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test9 : LH
########################

;#discrete_test(test=test9)
test9:
;#random_addr(name=lh_0_sv48_user_lin, type=linear, size=0x1000, and_mask=0xfffffffffffff000)
;#random_addr(name=lh_0_sv48_user_phy, type=physical, size=0x1000, and_mask=0xfffffffffffff000)
;#page_mapping(lin_name=lh_0_sv48_user_lin, phys_name=lh_0_sv48_user_phy, v=1, r=1, w=1, a=1, d=1)
	li x30,lh_0_sv48_user_lin
lh_0_sv48_user: lh x27,0x0(x30)
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test10 : SRLI
########################

;#discrete_test(test=test10)
test10:
	li x5,0x8000000000000000
srli_0_sv48_user :
	srli x26,x5,0x1a
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test11 : SLLW
########################

;#discrete_test(test=test11)
test11:
	li x11, 0x7fffffffffffffff
	li x3, 0xc492e5fb22af6081
sllw_0_sv48_user :
	sllw x28,x11,x3
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test12 : SLLI
########################

;#discrete_test(test=test12)
test12:
	li x28,0xe7b7fe9962444650
slli_0_sv48_user :
	slli x16,x28,0xe
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test13 : SRAI
########################

;#discrete_test(test=test13)
test13:
	li x10,0x8000000000000000
srai_0_sv48_user :
	srai x22,x10,0x13
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test14 : ADDI
########################

;#discrete_test(test=test14)
test14:
	li x29,0x7fffffffffffffff
addi_0_sv48_user :
	addi x27,x29,0x9
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test15 : SRAIW
########################

;#discrete_test(test=test15)
test15:
	li x11,0x1c8a
sraiw_0_sv48_user :
	sraiw x31,x11,0x5
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test16 : SW
########################

;#discrete_test(test=test16)
test16:
;#random_addr(name=sw_0_sv48_user_lin, type=linear, size=0x1000, and_mask=0xfffffffffffff000)
;#random_addr(name=sw_0_sv48_user_phy, type=physical, size=0x1000, and_mask=0xfffffffffffff000)
;#page_mapping(lin_name=sw_0_sv48_user_lin, phys_name=sw_0_sv48_user_phy, v=1, r=1, w=1, a=1, d=1)
	li x21,0x2b38b024
	li x8,sw_0_sv48_user_lin
sw_0_sv48_user: sw x21,0x0(x8)
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test17 : SLTU
########################

;#discrete_test(test=test17)
test17:
	li x8, 0x0
	li x26, 0x2
sltu_0_sv48_user :
	sltu x12,x8,x26
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test18 : SRLW
########################

;#discrete_test(test=test18)
test18:
	li x28, 0x8000000000000000
	li x17, 0x9caf08659308a53c
srlw_0_sv48_user :
	srlw x12,x28,x17
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test19 : BLT
########################

;#discrete_test(test=test19)
test19:
	li x13,0x7fffffffffffffff
	li x10,0x0
blt_0_not_taken_64_sv48_user : blt x13,x10,jump_blt_0_not_taken_64_sv48_user_failed
	addi x17, x12, 0x374
	sub x28, x22, x31
	addi x3, x4, 0x2bc
	add x27, x23, x16
	sub x5, x11, x9
	sub x25, x30, x15
	addi x21, x1, 0x3
	addi x6, x19, 0x364
	sub x20, x18, x26
	addi x14, x24, 0x9d
	addi x8, x7, 0x168
	addi x29, x13, 0x4
	addi x10, x17, 0x20
	sub x12, x28, x22
	addi x31, x3, 0x0
	add x4, x27, x23
	addi x16, x5, 0x6f
	addi x11, x9, 0x3b
	add x25, x30, x15
	sub x21, x1, x6
	add x19, x20, x18
	add x26, x14, x24
	addi x8, x7, 0x5f
	add x29, x13, x10
	addi x17, x12, 0x2
	addi x28, x22, 0x3
	sub x31, x3, x4
	addi x27, x23, 0x1
	addi x16, x5, 0x1
	addi x11, x9, 0x27
	sub x25, x30, x15
	addi x21, x1, 0x0
	sub x6, x19, x20
	addi x18, x26, 0x1b
	sub x14, x24, x8
	add x7, x29, x13
	add x10, x17, x12
	addi x28, x22, 0x3
	sub x31, x3, x4
	addi x27, x23, 0x28
	sub x16, x5, x11
	addi x9, x25, 0x3
	sub x30, x15, x21
	sub x1, x6, x19
	sub x20, x18, x26
	addi x14, x24, 0x6e
	sub x8, x7, x29
	sub x13, x10, x17
	sub x12, x28, x22
	sub x31, x3, x4
	sub x27, x23, x16
	sub x5, x11, x9
	addi x25, x30, 0x5
	addi x15, x21, 0x110
	sub x1, x6, x19
	sub x20, x18, x26
	addi x14, x24, 0x1c
	add x8, x7, x29
	addi x13, x10, 0x10
	sub x17, x12, x28
	sub x22, x31, x3
	add x4, x27, x23
	addi x16, x5, 0x9a
	addi x11, x9, 0x7f5
	add x25, x30, x15
	addi x21, x1, 0x9d
	add x6, x19, x20
	addi x18, x26, 0x721
	sub x14, x24, x8
	sub x7, x29, x13
	sub x10, x17, x12
	add x28, x22, x31
	add x3, x4, x27
	addi x23, x16, 0x32
	add x5, x11, x9
	addi x25, x30, 0x29
	add x15, x21, x1
	add x6, x19, x20
	addi x18, x26, 0xd5
	addi x14, x24, 0x73
	sub x8, x7, x29
	sub x13, x10, x17
	sub x12, x28, x22
	add x31, x3, x4
	add x27, x23, x16
	add x5, x11, x9
	addi x25, x30, 0x3
	sub x15, x21, x1
	addi x6, x19, 0x7
	add x20, x18, x26
	sub x14, x24, x8
	sub x7, x29, x13
	add x10, x17, x12
	sub x28, x22, x31
	addi x3, x4, 0x60
	add x27, x23, x16
	sub x5, x11, x9
	sub x25, x30, x15
	add x21, x1, x6
	sub x19, x20, x18
	sub x26, x14, x24
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
jump_blt_0_not_taken_64_sv48_user_failed :
	nop
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test20 : AUIPC
########################

;#discrete_test(test=test20)
test20:
	auipc x19, 0
	addi x19, x19, 8
	auipc x13, 0xde4bf
auipc_0_sv48_user :
sub x26, x13, x19
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test21 : SH
########################

;#discrete_test(test=test21)
test21:
;#random_addr(name=sh_0_sv48_user_lin, type=linear, size=0x1000, and_mask=0xfffffffffffff000)
;#random_addr(name=sh_0_sv48_user_phy, type=physical, size=0x1000, and_mask=0xfffffffffffff000)
;#page_mapping(lin_name=sh_0_sv48_user_lin, phys_name=sh_0_sv48_user_phy, v=1, r=1, w=1, a=1, d=1)
	li x29,0x581d25e3
	li x17,sh_0_sv48_user_lin
sh_0_sv48_user: sh x29,0x0(x17)
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test22 : SD
########################

;#discrete_test(test=test22)
test22:
;#random_addr(name=sd_0_sv48_user_lin, type=linear, size=0x1000, and_mask=0xfffffffffffff000)
;#random_addr(name=sd_0_sv48_user_phy, type=physical, size=0x1000, and_mask=0xfffffffffffff000)
;#page_mapping(lin_name=sd_0_sv48_user_lin, phys_name=sd_0_sv48_user_phy, v=1, r=1, w=1, a=1, d=1)
	li x21,0x5dbea48a
	li x31,sd_0_sv48_user_lin
sd_0_sv48_user: sd x21,0x110(x31)
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test23 : SLLIW
########################

;#discrete_test(test=test23)
test23:
	li x31,0x7fffffffffffffff
slliw_0_sv48_user :
	slliw x25,x31,0x4
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test24 : ANDI
########################

;#discrete_test(test=test24)
test24:
	li x1,0xc2dde1dd9c8e954d
andi_0_sv48_user :
	andi x22,x1,0x6f
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test25 : BLTU
########################

;#discrete_test(test=test25)
test25:
	li x1,0x1
	li x4,0x8000000000000000
	j bltu_0_taken_64_sv48_user
jump_bltu_0_taken_64_sv48_user_passed :
	nop
	add x14, x30, x13
	sub x3, x12, x11
	sub x26, x23, x20
	addi x22, x15, 0x0
	add x17, x28, x29
	addi x7, x5, 0x5
	sub x9, x19, x18
	sub x21, x16, x8
	sub x24, x10, x6
	addi x31, x25, 0xcf
	add x27, x1, x4
	sub x14, x30, x13
	add x3, x12, x11
	sub x26, x23, x20
	sub x22, x15, x17
	addi x28, x29, 0x6
	add x7, x5, x9
	add x19, x18, x21
	add x16, x8, x24
	addi x10, x6, 0x0
	add x31, x25, x27
	add x1, x4, x14
	addi x30, x13, 0x0
	add x3, x12, x11
	sub x26, x23, x20
	addi x22, x15, 0xf
	sub x17, x28, x29
	addi x7, x5, 0xa4
	addi x9, x19, 0x0
	add x18, x21, x16
	sub x8, x24, x10
	add x6, x31, x25
	sub x27, x1, x4
	addi x14, x30, 0xa
	add x13, x3, x12
	add x11, x26, x23
	addi x20, x22, 0x6
	add x15, x17, x28
	addi x29, x7, 0x1
	sub x5, x9, x19
	sub x18, x21, x16
	addi x8, x24, 0x5
	add x10, x6, x31
	sub x25, x27, x1
	sub x4, x14, x30
	add x13, x3, x12
	sub x11, x26, x23
	sub x20, x22, x15
	sub x17, x28, x29
	add x7, x5, x9
	addi x19, x18, 0xa8
	sub x21, x16, x8
	addi x24, x10, 0x2
	sub x6, x31, x25
	sub x27, x1, x4
	addi x14, x30, 0x1
	addi x13, x3, 0x0
	add x12, x11, x26
	sub x23, x20, x22
	sub x15, x17, x28
	sub x29, x7, x5
	sub x9, x19, x18
	sub x21, x16, x8
	sub x24, x10, x6
	add x31, x25, x27
	add x1, x4, x14
	sub x30, x13, x3
	addi x12, x11, 0x209
	add x26, x23, x20
	add x22, x15, x17
	add x28, x29, x7
	addi x5, x9, 0x19
	add x19, x18, x21
	add x16, x8, x24
	sub x10, x6, x31
	sub x25, x27, x1
	sub x4, x14, x30
	addi x13, x3, 0x2
	add x12, x11, x26
	sub x23, x20, x22
	addi x15, x17, 0x8
	addi x28, x29, 0x3d
	addi x7, x5, 0x0
	add x9, x19, x18
	addi x21, x16, 0x1
	addi x8, x24, 0x2d
	addi x10, x6, 0x1d
	addi x31, x25, 0x10
	sub x27, x1, x4
	add x14, x30, x13
	addi x3, x12, 0x146
	sub x11, x26, x23
	add x20, x22, x15
	sub x17, x28, x29
	add x7, x5, x9
	add x19, x18, x21
	sub x16, x8, x24
	addi x10, x6, 0x1cc
	add x31, x25, x27
	add x1, x4, x14
	add x30, x13, x3
	sub x12, x11, x26
	sub x23, x20, x22
	addi x15, x17, 0x44
	sub x28, x29, x7
	addi x5, x9, 0x1b5
	sub x19, x18, x21
	addi x16, x8, 0x18
	add x24, x10, x6
	add x31, x25, x27
	sub x1, x4, x14
	sub x30, x13, x3
	addi x12, x11, 0x42
	sub x26, x23, x20
	addi x22, x15, 0x6
	sub x17, x28, x29
	sub x7, x5, x9
	sub x19, x18, x21
	sub x16, x8, x24
	sub x10, x6, x31
	add x25, x27, x1
	add x4, x14, x30
	addi x13, x3, 0x29
	add x12, x11, x26
	add x23, x20, x22
	add x15, x17, x28
	add x29, x7, x5
	sub x9, x19, x18
	addi x21, x16, 0x50
	add x8, x24, x10
	addi x6, x31, 0x2
	sub x25, x27, x1
	addi x4, x14, 0x9
	add x30, x13, x3
	sub x12, x11, x26
	sub x23, x20, x22
	addi x15, x17, 0x2
	addi x28, x29, 0x1ca
	j jump_bltu_0_taken_64_sv48_user_post
bltu_0_taken_64_sv48_user :
	bltu x1,x4,jump_bltu_0_taken_64_sv48_user_passed
;#test_failed()
	li x31, 0xf0000002  # Test Failed; End test with fail
	ecall
jump_bltu_0_taken_64_sv48_user_post :
	nop
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test26 : JAL
########################

;#discrete_test(test=test26)
test26:
jal_0_sv48_user : jal x1,jump_jal_0_sv48_user_passed
	sub x18, x4, x21
	add x22, x9, x11
	sub x1, x19, x30
	addi x5, x8, 0x1
	addi x23, x3, 0x6
	sub x14, x16, x28
	sub x7, x29, x10
	add x13, x24, x26
	addi x15, x20, 0x1
	add x27, x17, x25
	add x12, x31, x6
	sub x18, x4, x21
	sub x22, x9, x11
	addi x1, x19, 0x97
	sub x30, x5, x8
	add x23, x3, x14
	sub x16, x28, x7
	addi x29, x10, 0x0
	add x13, x24, x26
	addi x15, x20, 0xc
	sub x27, x17, x25
	add x12, x31, x6
	addi x18, x4, 0x98
	addi x21, x22, 0x4
	sub x9, x11, x1
	add x19, x30, x5
	add x8, x23, x3
	addi x14, x16, 0x18
	add x28, x7, x29
	addi x10, x13, 0x5
	sub x24, x26, x15
	add x20, x27, x17
	sub x25, x12, x31
	addi x6, x18, 0x14
	sub x4, x21, x22
	addi x9, x11, 0xe
	add x1, x19, x30
	sub x5, x8, x23
	sub x3, x14, x16
	sub x28, x7, x29
	addi x10, x13, 0x349
	sub x24, x26, x15
	add x20, x27, x17
	sub x25, x12, x31
	sub x6, x18, x4
	addi x21, x22, 0x2
	add x9, x11, x1
	add x19, x30, x5
	add x8, x23, x3
	addi x14, x16, 0x0
	sub x28, x7, x29
	addi x10, x13, 0x0
	sub x24, x26, x15
	sub x20, x27, x17
	add x25, x12, x31
	add x6, x18, x4
	sub x21, x22, x9
	add x11, x1, x19
	sub x30, x5, x8
	add x23, x3, x14
	sub x16, x28, x7
	add x29, x10, x13
	addi x24, x26, 0x1
	sub x15, x20, x27
	add x17, x25, x12
	addi x31, x6, 0x6
	add x18, x4, x21
	sub x22, x9, x11
	addi x1, x19, 0x0
	sub x30, x5, x8
	addi x23, x3, 0x3
	addi x14, x16, 0x29
	addi x28, x7, 0x5
	add x29, x10, x13
	add x24, x26, x15
	add x20, x27, x17
	addi x25, x12, 0xfe
	add x31, x6, x18
	addi x4, x21, 0xe1
	addi x22, x9, 0x437
	addi x11, x1, 0x1
	sub x19, x30, x5
	sub x8, x23, x3
	sub x14, x16, x28
	addi x7, x29, 0x3d
	addi x10, x13, 0xf
	sub x24, x26, x15
	add x20, x27, x17
	addi x25, x12, 0x93
	addi x31, x6, 0x76
	sub x18, x4, x21
	add x22, x9, x11
	sub x1, x19, x30
	addi x5, x8, 0x180
	sub x23, x3, x14
	add x16, x28, x7
	sub x29, x10, x13
	sub x24, x26, x15
	addi x20, x27, 0x1
	sub x17, x25, x12
	sub x31, x6, x18
	sub x4, x21, x22
	sub x9, x11, x1
	add x19, x30, x5
	addi x8, x23, 0xcc
	add x3, x14, x16
	add x28, x7, x29
	addi x10, x13, 0xee
	add x24, x26, x15
	addi x20, x27, 0x20
	addi x17, x25, 0x87
	add x12, x31, x6
	addi x18, x4, 0x38
	add x21, x22, x9
	add x11, x1, x19
	sub x30, x5, x8
	add x23, x3, x14
	add x16, x28, x7
	add x29, x10, x13
	addi x24, x26, 0x57d
	addi x15, x20, 0xd
	add x27, x17, x25
	addi x12, x31, 0xc
	addi x6, x18, 0x1
	sub x4, x21, x22
	add x9, x11, x1
	add x19, x30, x5
	sub x8, x23, x3
	addi x14, x16, 0x6
	add x28, x7, x29
	sub x10, x13, x24
	add x26, x15, x20
	sub x27, x17, x25
	add x12, x31, x6
	addi x18, x4, 0x2
	sub x21, x22, x9
	add x11, x1, x19
	addi x30, x5, 0x0
	sub x8, x23, x3
	add x14, x16, x28
	sub x7, x29, x10
	sub x13, x24, x26
	addi x15, x20, 0x165
	add x27, x17, x25
	add x12, x31, x6
	sub x18, x4, x21
	addi x22, x9, 0x0
	addi x11, x1, 0x1
	addi x19, x30, 0xe
	add x5, x8, x23
	addi x3, x14, 0x2
	addi x16, x28, 0x7b
	sub x7, x29, x10
	add x13, x24, x26
	sub x15, x20, x27
	sub x17, x25, x12
	add x31, x6, x18
	addi x4, x21, 0x43
	sub x22, x9, x11
	sub x1, x19, x30
	addi x5, x8, 0x0
	add x23, x3, x14
	add x16, x28, x7
	sub x29, x10, x13
	addi x24, x26, 0x19
	sub x15, x20, x27
	addi x17, x25, 0x10
	sub x12, x31, x6
	addi x18, x4, 0xf
	sub x21, x22, x9
	sub x11, x1, x19
	add x30, x5, x8
	add x23, x3, x14
	addi x16, x28, 0x2
	add x7, x29, x10
	addi x13, x24, 0xb
	add x26, x15, x20
	sub x27, x17, x25
	addi x12, x31, 0x2a
	sub x6, x18, x4
	sub x21, x22, x9
	sub x11, x1, x19
	add x30, x5, x8
	add x23, x3, x14
	sub x16, x28, x7
	sub x29, x10, x13
	addi x24, x26, 0x111
	addi x15, x20, 0x13
	add x27, x17, x25
	add x12, x31, x6
	add x18, x4, x21
	addi x22, x9, 0x2d
	addi x11, x1, 0x0
	sub x19, x30, x5
	add x8, x23, x3
	sub x14, x16, x28
	addi x7, x29, 0x4
	sub x10, x13, x24
	sub x26, x15, x20
	add x27, x17, x25
	add x12, x31, x6
	sub x18, x4, x21
	addi x22, x9, 0x658
	add x11, x1, x19
	add x30, x5, x8
	add x23, x3, x14
	add x16, x28, x7
	addi x29, x10, 0x5e
	add x13, x24, x26
	add x15, x20, x27
	addi x17, x25, 0x29
	sub x12, x31, x6
	add x18, x4, x21
	add x22, x9, x11
	addi x1, x19, 0x0
	add x30, x5, x8
	add x23, x3, x14
	addi x16, x28, 0x13
	sub x7, x29, x10
	addi x13, x24, 0x2
	sub x26, x15, x20
	add x27, x17, x25
	addi x12, x31, 0x4
	add x6, x18, x4
	sub x21, x22, x9
	sub x11, x1, x19
	sub x30, x5, x8
	add x23, x3, x14
	sub x16, x28, x7
	add x29, x10, x13
	sub x24, x26, x15
	sub x20, x27, x17
	add x25, x12, x31
	add x6, x18, x4
	add x21, x22, x9
	addi x11, x1, 0x1e
	sub x19, x30, x5
	addi x8, x23, 0x1e
	add x3, x14, x16
	sub x28, x7, x29
	add x10, x13, x24
	addi x26, x15, 0x0
	add x20, x27, x17
	addi x25, x12, 0x1
	add x31, x6, x18
	sub x4, x21, x22
	addi x9, x11, 0x4
	addi x1, x19, 0x10
	sub x30, x5, x8
	sub x23, x3, x14
	addi x16, x28, 0xdc
	addi x7, x29, 0x0
	addi x10, x13, 0x59
	add x24, x26, x15
	sub x20, x27, x17
	addi x25, x12, 0x1
;#test_failed()
	li x31, 0xf0000002  # Test Failed; End test with fail
	ecall
jump_jal_0_sv48_user_passed :
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test27 : SLT
########################

;#discrete_test(test=test27)
test27:
	li x5, 0xfd7ba21d88105ec9
	li x24, 0x7fffffffffffffff
slt_0_sv48_user :
	slt x29,x5,x24
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test28 : SRAW
########################

;#discrete_test(test=test28)
test28:
	li x9, 0xc5dda590972ae0ed
	li x6, 0x7fffffffffffffff
sraw_0_sv48_user :
	sraw x19,x9,x6
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test29 : ADDW
########################

;#discrete_test(test=test29)
test29:
	li x27, 0xff51f13529ba6c
	li x24, 0x8000000000000000
addw_0_sv48_user :
	addw x16,x27,x24
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test30 : SLTIU
########################

;#discrete_test(test=test30)
test30:
	li x20,0x7fffffffffffffff
sltiu_0_sv48_user :
	sltiu x11,x20,0x3
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test31 : ORI
########################

;#discrete_test(test=test31)
test31:
	li x6,0x521b3b0a602fd0a
ori_0_sv48_user :
	ori x10,x6,0x1
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test32 : LUI
########################

;#discrete_test(test=test32)
test32:
lui_0_sv48_user :
	lui x30, 0x4a75c
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test33 : SRLIW
########################

;#discrete_test(test=test33)
test33:
	li x10,0x235748441e19
srliw_0_sv48_user :
	srliw x9,x10,0x18
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test34 : LBU
########################

;#discrete_test(test=test34)
test34:
;#random_addr(name=lbu_0_sv48_user_lin, type=linear, size=0x1000, and_mask=0xfffffffffffff000)
;#random_addr(name=lbu_0_sv48_user_phy, type=physical, size=0x1000, and_mask=0xfffffffffffff000)
;#page_mapping(lin_name=lbu_0_sv48_user_lin, phys_name=lbu_0_sv48_user_phy, v=1, r=1, w=1, a=1, d=1)
	li x20,lbu_0_sv48_user_lin
lbu_0_sv48_user: lbu x30,0x50(x20)
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test35 : SUBW
########################

;#discrete_test(test=test35)
test35:
	li x6, 0x7fffffffffffffff
	li x20, 0xbc44f75e0ac962c7
subw_0_sv48_user :
	subw x26,x6,x20
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test36 : LHU
########################

;#discrete_test(test=test36)
test36:
;#random_addr(name=lhu_0_sv48_user_lin, type=linear, size=0x1000, and_mask=0xfffffffffffff000)
;#random_addr(name=lhu_0_sv48_user_phy, type=physical, size=0x1000, and_mask=0xfffffffffffff000)
;#page_mapping(lin_name=lhu_0_sv48_user_lin, phys_name=lhu_0_sv48_user_phy, v=1, r=1, w=1, a=1, d=1)
	li x31,lhu_0_sv48_user_lin
lhu_0_sv48_user: lhu x8,0x0(x31)
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test37 : ADDIW
########################

;#discrete_test(test=test37)
test37:
	li x6,0xd9cb9e252f36e9e9
addiw_0_sv48_user :
	addiw x26,x6,0x14
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test38 : SLL
########################

;#discrete_test(test=test38)
test38:
	li x31, 0xffffffffffffffff
	li x1, 0xffffffffffffffff
sll_0_sv48_user :
	sll x21,x31,x1
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test39 : BNE
########################

;#discrete_test(test=test39)
test39:
	li x5,0x4dc
	li x14,0x7fffffffffffffff
	j bne_0_taken_64_sv48_user
jump_bne_0_taken_64_sv48_user_passed :
	nop
	add x21, x20, x28
	sub x29, x17, x30
	sub x7, x4, x23
	sub x24, x10, x11
	sub x27, x18, x3
	add x19, x31, x15
	sub x25, x16, x8
	sub x22, x26, x6
	sub x12, x1, x13
	addi x9, x5, 0x2
	add x14, x21, x20
	j jump_bne_0_taken_64_sv48_user_post
bne_0_taken_64_sv48_user :
	bne x5,x14,jump_bne_0_taken_64_sv48_user_passed
;#test_failed()
	li x31, 0xf0000002  # Test Failed; End test with fail
	ecall
jump_bne_0_taken_64_sv48_user_post :
	nop
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test40 : BGE
########################

;#discrete_test(test=test40)
test40:
	li x3,0x0
	li x21,0x7fffffffffffffff
bge_0_not_taken_64_sv48_user : bge x3,x21,jump_bge_0_not_taken_64_sv48_user_failed
	add x26, x13, x16
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
jump_bge_0_not_taken_64_sv48_user_failed :
	nop
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
########################
# test41 : SRA
########################

;#discrete_test(test=test41)
test41:
	li x16, 0xba7089bb
	li x27, 0x7fffffffffffffff
sra_0_sv48_user :
	sra x4,x16,x27
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
test_cleanup:
;#test_passed()
	li x31, 0xf0000001  # Test Passed; Schedule test
	ecall
.section .data

;#init_memory @ld_0_sv48_user_lin
.section .ld_0_sv48_user_lin, "ax"

	.org 0x0
	.word 0x276a41c4
;#init_memory @lb_0_sv48_user_lin
.section .lb_0_sv48_user_lin, "ax"

	.org 0x30
	.word 0x504a1826
;#init_memory @lwu_0_sv48_user_lin
.section .lwu_0_sv48_user_lin, "ax"

	.org 0x478
	.word 0x3cbc0ede
;#init_memory @lh_0_sv48_user_lin
.section .lh_0_sv48_user_lin, "ax"

	.org 0x0
	.word 0x408491bd
;#init_memory @sw_0_sv48_user_lin
.section .sw_0_sv48_user_lin, "ax"

	.org 0x0
	.word 0x378cc290
;#init_memory @sh_0_sv48_user_lin
.section .sh_0_sv48_user_lin, "ax"

	.org 0x0
	.word 0x5b4dee8f
;#init_memory @sd_0_sv48_user_lin
.section .sd_0_sv48_user_lin, "ax"

	.org 0x110
	.word 0x34946a17
;#init_memory @lbu_0_sv48_user_lin
.section .lbu_0_sv48_user_lin, "ax"

	.org 0x50
	.word 0x428548f2
;#init_memory @lhu_0_sv48_user_lin
.section .lhu_0_sv48_user_lin, "ax"

	.org 0x0
	.word 0xc49c3552