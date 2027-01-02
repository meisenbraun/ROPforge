# ROPforge test fixture — NOT a program meant to run.
# A single planted gadget whose bytes and addresses are known exactly, so the
# gadget finder's output can be checked by hand.
#
# Built freestanding, static, non-PIE (see CMakeLists.txt) so the address in
# the file is the address at runtime — no relocation math.
#
# _start exists only so this links into a valid static ELF; its behavior when
# run is meaningless (it pops a return address into rdi and returns into it).

.intel_syntax noprefix
.section .text
.global _start
_start:
    pop rdi          # 5f
    ret              # c3
