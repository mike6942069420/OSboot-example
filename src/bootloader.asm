stage1_start:
    times 90 db 0 ; BPB (BIOS Parameter Block) will go here
    %include "src/stage1.asm"
stage1_end:

stage2_start:
    %include "src/stage2.asm"
    align 512, db 0
stage2_end:

kernel_start:
;     %include "kernel/kernel.asm"
    align 512, db 0
kernel_end: