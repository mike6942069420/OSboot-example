[bits 16]

stage2_entry:
    ; Entry point for stage 2
    mov si, _stage2_message
    call _stage1_println

    ; Switch to 32-bit protected mode
    cli
    lgdt [gdtr]              ; Load the GDT
    mov eax, cr0
    or al, 1                 ; Set PE bit (Protection Enable)
    mov cr0, eax
    jmp 0x08:PModeMain       ; Far jump to flush prefetch and load CS

; 32-bit mode starts here
[bits 32]
PModeMain:
    ; You are now in protected mode.
    ; Set up segment registers:
    mov ax, 0x10             ; DATA selector from GDT
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    ; continue bootloader or jump to kernel...
_breakpoint:
    nop
    nop
    nop
    hlt
    hlt
    hlt

; ----------------------------
; GDT definition
[bits 16]
gdt_start:
    dq 0x0000000000000000          ; null descriptor
    dq 0x00CF9A000000FFFF          ; code segment (base 0, limit 4GB, executable)
    dq 0x00CF92000000FFFF          ; data segment (base 0, limit 4GB, writable)
gdt_end:

gdtr:
    dw gdt_end - gdt_start - 1     ; size of GDT - 1
    dd gdt_start                   ; base address of GDT

; ----------------------------
_stage2_message:
    dw 22
    db 'Stage 2 finished mate.'