bits 16
org 0x7c00

; stack is before the code segment

stage1_entry:
    jmp 0x0000:_stage1_setup_segments ; set CS to 0x0 and IP to _stage1_setup_segments (<64K)
    _stage1_setup_segments:
        ; Next, we set all segment registers to zero.
        xor ax, ax
        mov ss, ax
        mov ds, ax
        mov es, ax
        mov fs, ax
        mov gs, ax

        mov sp, stage1_entry    ; set stack pointer to start of code segment
        cld                     ; clear direction flag

    mov [_stage1_disk], dl      ; dl is given by BIOS (0x00 for floppy drive)
    mov ax, (stage2_start-stage1_start)/512 ; ax: start sector
    mov cx, (kernel_end-stage2_start)/512   ; cx: number of sectors (512 bytes) to read
    mov bx, stage2_start                    ; bx: offset of buffer
    xor dx, dx   
    call _stage1_read_disk      ; read sectors from disk

    mov si, _stage1_message
    call _stage1_println

    jmp stage2_entry

    _stage1_halt: hlt   ; Infinite loop.
    jmp _stage1_halt


_stage1_disk db 0x80

_stage1_disk_error_message dw 11
db 'Disk error!'


_stage1_DAP:
;*******************************************************************************;
; Disk Address Packet                                                           ;
;-------------------------------------------------------------------------------;
; Offset  Size   Description                                                    ;
;   0       1    size of packet (16 bytes)                                      ;
;   1       1    always 0                                                       ;
;   2       2    number of sectors to load (max = 127 on some BIOS)             ;
;   4       2    16-bit offset of target buffer                                 ;
;   4       2    16-bit segment of target buffer                                ;
;   8       4    lower 32 bits of 48-bit starting LBA                           ;   
;  12       4    upper 32 bits of 48-bit starting LBA                           ;
;*******************************************************************************;
              db 0x10 ; size of packet = 16 bytes
              db 0    ; always 0
.num_sectors: dw 127  ; number of sectors to load (max = 127 on some BIOS)
.buf_offset:  dw 0x0  ; 16-bit offset of target buffer 
.buf_segment: dw 0x0  ; 16-bit segment of target buffer
.LBA_lower:   dd 0x0  ; lower 32 bits of 48-bit starting LBA
.LBA_upper:   dd 0x0  ; upper 32 bits of 48-bit starting LBA



;---Code------------------------------------------------------------------------

_stage1_read_disk:
;**********************************************************;
; Load disk sectors to memory (int 13h, function code 42h) ;
;----------------------------------------------------------;
; ax: start sector                                         ;
; cx: number of sectors (512 bytes) to read                ;
; bx: offset of buffer                                     ;
; dx: segment of buffer                                    ;
;**********************************************************;
    _stage1_read_disk_start:
        cmp cx, 127 ; (max sectors to read in one call = 127)
        jbe _stage1_read_disk_good_size
        pusha
        mov cx, 127
        call _stage1_read_disk
        popa
        add eax, 127
        add dx, 127 * 512 / 16
        sub cx, 127
        jmp _stage1_read_disk_start

    _stage1_read_disk_good_size:
        mov [_stage1_DAP.LBA_lower], ax
        mov [_stage1_DAP.num_sectors], cx
        mov [_stage1_DAP.buf_segment], dx
        mov [_stage1_DAP.buf_offset], bx
        mov dl, [_stage1_disk]
        mov si, _stage1_DAP
        mov ah, 0x42
        int 0x13
        jc _stage1_read_disk_print_error
        ret
    _stage1_read_disk_print_error:
        mov si, _stage1_disk_error_message
        call _stage1_println
        _stage1_read_disk_halt:
            hlt
            jmp _stage1_read_disk_halt; Infinite loop. We cannot recover from disk error.

_stage1_newline dw 2
db 13,10 ; \r\n

_stage1_message dw 22
db 'Stage 1 finished mate.'


_stage1_print:
;*********************************************************************************;
; Prints a string (in real mode)                                                  ;
;---------------------------------------------------------------------------------;
; si: pointer to string (first 16 bits = the number of characters in the string.) ;  
;*********************************************************************************;
    push ax
    push cx
    push si
    mov cx, word [si] ; first 16 bits = the number of characters in the string
    add si, 2
    _stage1_print_string_loop:     ; print all the characters in the string
        lodsb
        mov ah, 0eh
        int 10h
    loop _stage1_print_string_loop, cx
    pop si
    pop cx
    pop ax
    ret

_stage1_println:
;***********************************************************;
; Prints a string (in real mode) and a newline (\r\n)       ;
;-----------------------------------------------------------;
; si: pointer to string                                     ;
; (first 16 bits = the number of characters in the string.) ;  
;***********************************************************;
    push si
    call _stage1_print
    mov si, _stage1_newline
    call _stage1_print
    pop si
    ret

times 510-($-$$) db 0
dw 0xAA55
