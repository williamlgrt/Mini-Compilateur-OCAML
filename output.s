.text
.globl main
_add:
  lw $t0, 0($sp)
  lw $t1, 4($sp)
  add $v0, $t0, $t1
  jr $ra
_sub:
  lw $t0, 0($sp)
  lw $t1, 4($sp)
  sub $v0, $t0, $t1
  jr $ra
_mul:
  lw $t0, 0($sp)
  lw $t1, 4($sp)
  mul $v0, $t0, $t1
  jr $ra
_div:
  lw $t0, 0($sp)
  lw $t1, 4($sp)
  div $v0, $t0, $t1
  jr $ra
_and:
  lw $t0, 0($sp)
  lw $t1, 4($sp)
  and $v0, $t0, $t1
  jr $ra
_or:
  lw $t0, 0($sp)
  lw $t1, 4($sp)
  or $v0, $t0, $t1
  jr $ra
_not:
  lw $t0, 0($sp)
  nor $v0, $t0, 0
  jr $ra
_mod:
  lw $t0, 0($sp)
  lw $t1, 4($sp)
  div $t2, $t0, $t1
  mfhi $v0
  jr $ra
_print_int:
  lw $a0, 0($sp)
  li $v0, 1
  syscall
  jr $ra
_print_bool:
  lw $a0, 0($sp)
  li $v0, 1
  syscall
  jr $ra
_read:
  lw $a0, 0($sp)
  li $v0, 5
  syscall
  jr $ra
_inf:
  lw $t0, 0($sp)
  lw $t1, 4($sp)
  slt $v0, $t0, $t1
  jr $ra
_sup:
  lw $t0, 0($sp)
  lw $t1, 4($sp)
  sgt $v0, $t0, $t1
  jr $ra
_print_str:
  lw $a0, 0($sp)
  li $v0, 4
  syscall
  li $v0, 0
main:
  addi $sp, $sp, -20
  sw $ra, 16($sp)
  sw $fp, 12($sp)
  addi $fp, $sp, 16
  li $v0, 5
  sw $v0, -8($fp)
  li $v0, 1
  sw $v0, -12($fp)
loop1:
  lw $v0, -8($fp)
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  li $v0, 0
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  jal _sup
  addi $sp, $sp, 8
  beqz $v0, endloop1
  lw $v0, -12($fp)
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  lw $v0, -8($fp)
  lw $t0, 0($sp)
  addi $sp, $sp, 4
  add $v0, $t0, $v0
  sw $v0, -12($fp)
  lw $v0, -8($fp)
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  li $v0, 1
  lw $t0, 0($sp)
  addi $sp, $sp, 4
  sub $v0, $t0, $v0
  sw $v0, -8($fp)
  b loop1
endloop1:
  lw $v0, -12($fp)
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  jal _print_int
  addi $sp, $sp, 4
  sw $v0, -16($fp)
  lw $ra, 0($fp)
  lw $fp, -4($fp)
  addi $sp, $sp, 20
  jr $ra

.data
