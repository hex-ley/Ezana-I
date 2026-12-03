;;
;; Ezana-I Runtime Standard Library
;;

.include "isomer-16.asm"
.include "commons.asm"





;;---- Array
stdlib_Array    .PROC

; MARK:         Array.new
;-------------- (Int16 size) -> Array*
new
                #PHARG 0
                #PHBYT 0
                #WDGRT
                #WDNOT
                #IGOTO error2
                #PHARG 0
                #FNCAL 1, stdlib_Memory.alloc
                #FNRET
error2
                #PHBYT 2
                #VMERR
;-------------- new

; MARK:         Array.dispose
;-------------- (Array* this)
dispose
                #PHARG 0
                #FNCAL 1, stdlib_Memory.deAlloc
                #FNRET
;-------------- dispose

                .ENDPROC
;;------------- Array





;;---- Math
stdlib_Math     .PROC

; MARK:         Math.abs
;-------------- (Int16 x) -> Int16
abs
                #PHARG 0                    ;
                #PHBYT 0                    ;
                #WDGRT                      ;
                #IGOTO label1               ;
                #PHARG 0                    ;
                #WDNEG                      ;
                #FNRET                      ;

; MARK:         Math.max
;-------------- (Int16 x, Int16 y) -> Int16
max
                #PHARG 1                    ;
                #PHARG 0                    ;
                #JGOTO label0               ;

; MARK:         Math.min
;-------------- (Int16 x, Int16 y) -> Int16
min
                #PHARG 0                    ;
                #PHARG 1                    ;
label0                                      ;
                #WDLET                      ;
                #IGOTO label1               ;
                #PHARG 1                    ;
                #FNRET                      ;
label1                                      ;
                #PHARG 0                    ;
                #FNRET                      ;
;-------------- abs / max / min

; MARK:         Math.multiply
;-------------- (Int16 x, Int16 y) -> Int16
multiply
                ;-- make operands positive,
                ;   store in M1 and M2
                #PHARG 0                    ;
                #FNCAL 1, abs               ;
                #PLLM1                      ;
                #PHARG 1                    ;
                #FNCAL 1, abs               ;
                #PLLM2                      ;
                #VMEXT                      ;

                ;-- call multiplication SRT,
                ;   calc. the results sign
                JSR MULTIPLICATION          ;
                LDY #1                      ;
                LDA (ISOMER.ARG),Y          ;
                LDY #3                      ;
                EOR (ISOMER.ARG),Y          ;
                BIT #%10000000              ;
                BNE _negative               ;

_positive       JSR ISOMER.START_EXECUTION  ;
                #PSHM3                      ;
                #FNRET                      ;

_negative       JSR ISOMER.START_EXECUTION  ;
                #PSHM3                      ;
                #WDNEG                      ;
                #FNRET                      ;
;-------------- multiply

; MARK:         Math.divide
;-------------- (Int16 x, Int16 y) -> Int16
divide
                ;-- check if
                ;   dividing by 0
                #PHARG 1                    ;
                #PHBYT 0                    ;
                #WDEQU                      ; if y = 0:
                #IGOTO error3               ; vmerr no. 3

                ;-- initializing
                ;   local variables
                #PHARG 0                    ;
                #FNCAL 1, abs               ; LCL[0] = X
                #PHARG 1                    ;
                #FNCAL 1, abs               ; LCL[1] = Y
                #PHBYT 0                    ; LCL[2] = r
                #PHBYT 0                    ; LCL[3] = q
                #PHBYT 0                    ; LCL[4] = h

                #PHLCL 0                    ;
                #PHLCL 1                    ;
                #WDLET                      ; if |x| < |y|:
                #IGOTO label4               ; return 0

                #PHLCL 0                    ;
                #PHLCL 1                    ;
                #PHLCL 1                    ;
                #WDADD                      ;
                #FNCAL 2, divide            ;
                #PLLCL 3                    ; q = X/(Y+Y)

                #PHLCL 1                    ;
                #PHLCL 3                    ;
                #FNCAL 2, multiply          ;
                #PLLCL 4                    ; h = Y*q

                #PHLCL 3                    ;
                #PHLCL 3                    ;
                #WDADD                      ;
                #PHLCL 0                    ;
                #PHLCL 4                    ;
                #PHLCL 4                    ;
                #WDADD                      ;
                #WDSUB                      ;
                #PHLCL 1                    ;
                #WDLET                      ;
                #IGOTO label2               ;
                #PHBYT 1                    ;
                #WDADD                      ;
label2                                      ;
                #PHARG 0                    ;
                #PHBYT 0                    ;
                #WDGRT                      ;
                #PHARG 1                    ;
                #PHBYT 0                    ;
                #WDGRT                      ;
                #WDADD                      ;
                #PHBYT 1                    ;
                #WDNEG                      ;
                #WDEQU                      ;
                #WDNOT                      ;
                #IGOTO label3               ;
                #WDNEG                      ;
label3                                      ;
                #FNRET                      ;
label4                                      ;
                #PHBYT 0                    ;
                #FNRET                      ;
error3                                      ;
                #PHBYT 3                    ;
                #VMERR                      ;
;-------------- divide

; MARK:         Math.sqrt
;-------------- (Int16 x)
sqrt                                        ;
                #PHARG 0                    ;
                #PHBYT 0                    ;
                #WDLET                      ;
                #IGOTO error4               ;

                ;-- initializing
                ;   local variables
                #PHBYT 0                    ; LCL[0]:  y
                #PHBYT 0                    ; LCL[1]: h1
                #PHBYT 0                    ; LCL[2]: h2
                #PHBYT 7                    ; LCL[3]:  j

label5          ;-- while loop
                ;   condition check
                #PHLCL 3                    ;
                #PHBYT 1                    ;
                #WDNEG                      ;
                #WDGRT                      ;
                #WDNOT                      ;
                #IGOTO label7               ;
                #PHLCL 3                    ;
                #VMEXT                      ;

                LDA (ISOMER.SP)             ;
                TAX                         ;
                LDA LUT.powers_of_two, X    ;
                STA (ISOMER.SP)             ;
                JSR ISOMER.START_EXECUTION  ;

                #PHLCL 0                    ;
                #WDADD                      ;
                #PLLCL 1                    ; h1 = powers_of_two[j] + y

                #PHLCL 1                    ;
                #PHLCL 1                    ;
                #FNCAL 2, multiply          ;
                #PLLCL 2                    ; h2 = h1*h1

                #PHLCL 2                    ;
                #PHARG 0                    ;
                #WDGRT                      ;
                #PHLCL 2                    ;
                #PHBYT 0                    ;
                #WDLET                      ;
                #WDOOR                      ;
                #IGOTO label6               ;
                #PHLCL 1                    ;
                #PLLCL 0                    ;
label6                                      ;
                #PHLCL 3                    ;
                #PHBYT 1                    ;
                #WDSUB                      ;
                #PLLCL 3                    ;

                ;-- while loop back
                #JGOTO label5               ;
label7                                      ;
                #PHLCL 0                    ;
                #FNRET                      ; return y
error4                                      ;
                #PHBYT 4                    ;
                #VMERR                      ;
;-------------- sqrt

                .ENDPROC
;;------------- Math





;;---- Memory
stdlib_Memory   .PROC

STATIC
free_list       .WORD $1000

; MARK:         Memory.alloc
;-------------- (UInt16 size)
alloc                                       ;
                #SETST STATIC               ;
                #PHSTA 0                    ; return previous free_list
                #PHSTA 0                    ;
                #PHARG 0                    ;
                #PHARG 0                    ;
                #WDADD                      ; size + size (2 bytes = 1 word)
                #WDADD                      ;
                #PLSTA 0                    ; free_list = free_list + size*2
                #FNRET                      ;
;-------------- alloc

; MARK:         Memory.deAlloc
;-------------- (void* ptr)
deAlloc                                     ;
                #PHBYT 0                    ;
                #FNRET                      ;
;-------------- deAlloc

; MARK:         peek / poke address calculation
;-------------- (                             )
C_POS           = GPR + 0                   ; 2 byte
C_ROW           = GPR + 2                   ; 1 byte
C_COL           = GPR + 3                   ; 1 byte
H_POS           = GPR + 4                   ; 2 byte
H_ROW           = GPR + 6                   ; 1 byte
H_COL           = GPR + 7                   ; 1 byte
BYTES           = GPR + 6                   ; 1 byte

FILTER          = GPR + 2                   ; 2 byte
FILTER_L        = GPR + 2                   ;
FILTER_H        = GPR + 3                   ;
LOOPER          = GPR + 8                   ; 2 byte
LOOPER_L        = GPR + 8                   ;
LOOPER_H        = GPR + 9                   ;
WRITER          = GPR + 10                  ; 2 byte
WRITER_L        = GPR + 10                  ;
WRITER_H        = GPR + 11                  ;
HPIXEL          = GPR + 12                  ; 2 byte
HPIXEL_L        = GPR + 12                  ;
HPIXEL_H        = GPR + 13                  ;
CPIXEL          = GPR + 14                  ; 2 byte
CPIXEL_L        = GPR + 14                  ;
CPIXEL_H        = GPR + 15                  ;

VRAM            = $A000                     ; Pixel VRAM base address
MASK            = %0000000000111111         ;

;-------------------------------------------;
calc_codyrowcol
                ;; --- processing Address   ;
                #LOAD_ARG 0, M1             ;

                LDA M1_H                    ; A = high byte of address
                CMP #$40                    ; if A <  x40:
                BCC _discard                ;    return
                CMP #$60                    ; if A >= x60:
                BCS _discard                ;    return

                #LOAD_IMM $4000, M2         ;
                #MATH_SUB                   ;
                #COPY_REG M1, H_POS         ; H_POS = address - x4000

                #MATH_RSH 5                 ;
                LDA M1_L                    ;
                STA H_ROW                   ;
                #LOAD_IMM 2, M2             ;
                #MATH_ADD                   ;
                LDA M1_L                    ;
                AND #%00000011              ; A = (H_ROW + 2) % 4
                BNE _proceed                ; if A == 0: return

_discard        JMP return0                 ;
_proceed                                    ;

                ;; --- calculating Cody Row ;
                #MATH_RSH 2                 ;
                LDA H_ROW                   ;
                SEC                         ;
                SBC M1_L                    ;
                STA C_ROW                   ;

                ;; --- calculating Cody Col ;
                LDA H_POS                   ;
                TAX                         ;
                AND #%00011111              ;
                LSR                         ;
                LSR                         ;
                STA C_COL                   ;
                ASL                         ;
                ASL                         ;
                CLC                         ;
                ADC C_COL                   ;
                STA C_COL                   ;
                TXA                         ;
                AND #%00000011              ;
                STA BYTES                   ;
                CLC                         ;
                ADC C_COL                   ;
                STA C_COL                   ;

                ;; --- calculating Cody Pos ;
                STA M1_L                    ;
                STZ M1_H                    ; M1 = C_COL
                #MATH_LSH 3                 ; M1 = M1<<3 (= M1 mul8) (! may overflow into high byte)
                #LOAD_IMM VRAM, M2          ; M2 = VRAM
                #MATH_ADD                   ; M1 = M1 + M2
                                            ; ---> M1 =   Cody Col * 8
                                            ;           + VRAM Base Addr
                ;; -------------------------;
                LDA C_ROW                   ; A  = C_ROW
                AND #%00000111              ; A  = A&7 (= A mod8)
                STA M2_L                    ;
                STZ M2_H                    ; M2 = A
                #MATH_ADD                   ; M1 = M1 + M2
                                            ; ---> M1 =   ( Cody Col * 8
                                            ;             + VRAM Base Addr )
                                            ;           + Cody Row % 8
                ;; -------------------------;
                LDA C_ROW                   ; A  = C_ROW
                LSR                         ; A  = A>>1 (= A div2)
                LSR                         ; A  = A>>1 (= A div2)
                LSR                         ; A  = A>>1 (= A div2)
                TAX                         ; X  = A
                                            ; ---> A, X = Cody Row / 8
                ;; -------------------------;
                STA M2_H                    ; M2 = A    (loaded into high byte)
                STZ M2_L                    ;           (=> LLS by 8, mul256)
                #MATH_ADD                   ; M1 = M1 + M2
                                            ; ---> M1 =   ( Cody Col * 8
                                            ;             + VRAM Base Addr
                                            ;             + Cody Row % 8   )
                                            ;           + (Cody Row/8)*256
                ;; -------------------------;
                #COPY_REG M1, M2            ; M2 = M1
                TXA                         ; A  = X
                STA M1_L                    ;
                STZ M1_H                    ; M1 = A
                #MATH_LSH 6                 ; M1 = M1<<6 (= M1 mul64)
                #MATH_ADD                   ; M1 = M1 + M2
                                            ; ---> M1 =   (Cody Row/8)*64
                                            ;           + ( Cody Col * 8
                                            ;             + VRAM Base Addr
                                            ;             + Cody Row % 8
                                            ;             + (Cody Row/8)*256 )
                #COPY_REG M1, C_POS         ; Cody Pos = M1
                RTS
;-------------- peek / poke address calculation

; MARK:         Memory.poke
;-------------- (Int16* address, Int16 value)
poke
                #VMEXT

                JSR calc_codyrowcol

                ;; --- masking and reversing the Hack Pixels
                #LOAD_IMM %1000000000000000, LOOPER
                #LOAD_IMM %0000000001000000, WRITER
                #LOAD_IMM %1011010110110101, FILTER
                #LOAD_IMM 0, CPIXEL
                #LOAD_ARG 1, HPIXEL

_repeat         ;; --- bit test low byte
                LDA looper_l                ;
                BIT filter_l                ; if looper & filter == 0:      continue
                BEQ _checkHighB             ;
                BIT hpixel_l                ; if looper & hpixel == 0:      move writer
                BEQ _moveWriter             ;
                BRA _writePixel             ; if looper & filter & hpixel:  write pixel

                ;; --- bit test high byte
_checkHighB     LDA looper_h                ;
                BIT filter_h                ;
                BEQ _continue               ;
                BIT hpixel_h                ;
                BEQ _moveWriter             ;

_writePixel     LDA cpixel_l                ; if Filter Bit + Hack Pixel are set:
                ORA writer_l                ;
                STA cpixel_l                ; poke the Writer Pixel into the Cody Pixels Vector
                LDA cpixel_h                ;
                ORA writer_h                ;
                STA cpixel_h                ;

_moveWriter     ;;
                #COPY_REG writer, m1        ;
                #MATH_LSH 1                 ;
                #COPY_REG m1, writer        ;

_continue       ;;
                #COPY_REG looper, m1        ;
                #MATH_RSH 1                 ;
                #COPY_REG m1, looper        ;

                BCC _repeat                 ; if Looper Bit got shifted into Carry:
                                            ;     done

                ;; ---- calculate BP Shift
                LDA BYTES                   ;
                ASL                         ;
                STA BYTES                   ;
                TAY                         ;

                ;; ---- shift Pixel Mask
                #LOAD_IMM MASK, M1          ;
                JSR ARITHRIGHTSHIFT         ;

                ;; ---- mask existing Pixels
                LDY #8                      ;
                LDA (c_pos)                 ;
                STA m2_h                    ;
                LDA (c_pos),Y               ;
                STA m2_l                    ;
                #BITW_AND                   ;
                #COPY_REG m1, m2            ;

                ;; ---- shift Pixels
                #COPY_REG cpixel, m1        ;
                LDY BYTES                   ;
                JSR LOGICRIGHTSHIFT         ;

                ;; ---- store Cody Pixels
                #BITW_OOR                   ;
                LDY #8                      ;
                LDA m1_h                    ;
                STA (c_pos)                 ;
                LDA m1_l                    ;
                STA (c_pos),Y               ;

return0         ;; ---- return 0 (void)
                JSR ISOMER.START_EXECUTION
                #PHBYT 0
                #FNRET
;-------------- poke

; MARK:         Memory.peek
;-------------- (Int16* address)
peek
                #PHBYT 0
                #FNRET
;-------------- peek


                .ENDPROC
;; ----- class: Memory





;;---- Keyboard
stdlib_Keyboard .PROC

; MARK:         Keyboard.readChar
;-------------- ()
readChar
                #PHBYT 0
                #FNRET
;-------------- readChar

; MARK:         Keyboard.readLine
;-------------- ()
readLine
                #PHBYT 0
                #FNRET
;-------------- readLine

; MARK:         Keyboard.readInt
;-------------- ()
readInt
                #PHBYT 0
                #FNRET
;-------------- readInt

; MARK:         Keyboard.keyPressed
;-------------- (void)
keyPressed                                  ;
                #VMEXT                      ;
                JSR KEYSCAN                 ;
                JSR KEYDECODE               ;
                LDA KEYCODE                 ;
                BEQ _store                  ; no key (A = 0) -> return 0
                JSR KEYTOCHR                ;
_store          STA ISOMER.TMP              ;
                STZ ISOMER.TMP + 1          ;
                JSR ISOMER.START_EXECUTION  ;
                #PHTMP 0                    ;
                #FNRET                      ;
;-------------- keyPressed

KEYSCAN         STZ VIA_IORA
                LDX #0
_LOOP           LDA VIA_IORA
                LSR A
                LSR A
                LSR A
                STA KEYROWS,X
                INC VIA_IORA
                INX
                CPX #8
                BNE _LOOP
                RTS

KEYDECODE       PHX
                PHY
                STZ KEYMODS
                STZ KEYCODE
                LDX #0
                LDY #0
_ROW            LDA KEYROWS,X
                INX
                PHX
                LDX #5
_COL            INY
                LSR A
                BCS _NEXT
                CPY #KEY_META
                BNE _CODY
                PHA
                LDA KEYMODS
                ORA #$20
                STA KEYMODS
                PLA
                BRA _NEXT
_CODY           CPY #KEY_CODY
                BNE _NORM
                PHA
                LDA KEYMODS
                ORA #$40
                STA KEYMODS
                PLA
                BRA _NEXT
_NORM           PHA
                TYA
                STA KEYCODE
                PLA
_NEXT           DEX
                BNE _COL
                PLX
                CPX #6
                BNE _ROW
                LDA KEYCODE
                ORA KEYMODS
                STA KEYCODE
                PLY
                PLX
                RTS

KEYTOCHR        PHX
                DEC A
                TAX
                LDA kb_scan,X
                PLX
                RTS

kb_scan         ; no modifier
                .BYTE 'Q', 'E', 'T', 'U', 'O'
                .BYTE 'A', 'D', 'G', 'J', 'L'
                .BYTE $00, 'X', 'V', 'N', $00
                .BYTE 'Z', 'C', 'B', 'M', 128   ; ARROW = Enter
                .BYTE 'S', 'F', 'H', 'K', ' '
                .BYTE 'W', 'R', 'Y', 'I', 'P'
                .BYTE $00, $00

                ; META
                .BYTE '!', '#', '%', '&', '('
                .BYTE '@', '-', ':', $27, ']'
                .BYTE $00, '<', ',', '?', $00
                .BYTE '\', '>', '.', '/', 129  ; META+ARROW = Backspace
                .BYTE '=', '+', ';', '[', ' '
                .BYTE '"', '$', '^', '*', ')'
                .BYTE $00, $00

                ; CODY
                .BYTE '1', '3', '5', '7', '9'
                .BYTE 'A', 'D', 'G', 'J', 'L'
                .BYTE $00, 'X', 'V', 'N', $00
                .BYTE 'Z', 'C', 'B', 'M', $00
                .BYTE 'S', 'F', 'H', 'K', ' '
                .BYTE '2', '4', '6', '8', '0'
                .BYTE $00, $00

                .ENDPROC
;; ----- class: Keyboard





;;---- Screen
stdlib_Screen   .PROC

STATIC
COLOR           .WORD $FFFF             ; xFFFF = black / x0000 = white

; MARK:         Screen.setColor
;-------------- (Bool16 color)
setColor
                #SETST STATIC
                #PHARG 0
                #PLSTA 0
                #PHTMP 0
                #FNRET
;-------------- setColor

; MARK:         Screen.clearScreen
;-------------- (void)
SCRPTR_L        = GPR + 0
SCRPTR_H        = GPR + 1

clearScreen
                #VMEXT
                #LOAD_IMM $A000, SCRPTR_L

                LDY #0
_loop           LDA #0
                STA (SCRPTR_L),Y
                INY
                BNE _loop

                INC SCRPTR_H
                LDA SCRPTR_H
                CMP #$C0
                BNE _loop

                ;-- return 0 (void)
                JSR ISOMER.start_execution
                #PHTMP 0
                #FNRET
;-------------- clearScreen













;
; maps hack pixel coordinates from hack
; screen space (512x256) to cody screen
; space (320x192). calculated using the
; following formula:
;
; cody_x = (hack_x/8) * 5 + offset_x
; cody_y = (hack_y/4) * 3 + offset_y
;
; the coordinates are saved inside the
; 16bit variables X_COORD and Y_COORD.
; the offsets are passed via the X and
; Y register respectively. X has to be
; in the range (0..<512) and Y in the
; range (0..<256).
;
map_screenspace
    LDA Y_COORD_L
    LSR
    LSR
    STA Y_COORD_L

    CLC
    ADC Y_COORD_L
    ADC Y_COORD_L
    STA Y_COORD_L

    TYA
    CLC ; carry should never be set here
    ADC Y_COORD_L
    STA Y_COORD_L

    LDA X_COORD_H
    LSR
    LDA X_COORD_L
    ROR
    LSR
    LSR                     ; A = x / 8 (0..63)
    STA X_COORD_L
    ASL
    ASL
    CLC
    ADC X_COORD_L           ; A = (x / 8) * 5 (low byte)
    STA X_COORD_L

    LDA #0
    ROL A                   ; X_COORD_H = 1 if (x / 8) * 5 >= 256, else 0
    STA X_COORD_H

    TXA
    CLC
    ADC X_COORD_L
    STA X_COORD_L
    BCC _x_h_ok
    INC X_COORD_H           ; handle carry from adding offset (max X = 319 = $013F)
_x_h_ok
    RTS



discard_pixel
    ; start VM interpreter,
    ; and return 0 (void)
    JSR ISOMER.START_EXECUTION
    #PHBYT 0
    #FNRET

vert_mask       .BYTE 0, 1, 255, 2
revpow_of_two   .BYTE 128, 64, 32, 16, 8, 4, 2, 1
pixelmask_inc   .BYTE 0, 255, 1, 255, 2,  3, 255,   4


; MARK:         Screen.drawPixel
;-------------- (UInt16 x, UInt16 y)
X_COORD         = M4
X_COORD_L       = M4_L
X_COORD_H       = M4_H

Y_COORD         = M1
Y_COORD_L       = M1_L
Y_COORD_H       = M1_H

drawPixel
                #PHARG 0                ; TODO: rethink ZP register
                #PLLM4                  ;       mappings / overlap.
                #PHARG 1                ;
                #PLLM1                  ; TODO: dont use VM commands;
                #VMEXT                  ;       directly load coords
                                        ;       by inspecting ARG ptr.
                                        ;       every cycle matters!

                LDA X_COORD_H           ; check if pixel coordinates are
                BIT #%11111110          ; within bounds, otherwise return
                BNE discard_pixel       ;
                LDA Y_COORD_H           ;   X < 512
                BNE discard_pixel       ;   Y < 256

                LDA Y_COORD_L
                AND #3
                TAX
                LDA vert_mask,X
                BMI discard_pixel
                TAY

                LDA X_COORD_L
                AND #7
                TAX
                LDA pixelmask_inc,X     ; if pixelmask[X] < 0:
                BMI discard_pixel       ; ignore pixel, done
                TAX

                JSR map_screenspace



                ; the final memory address of
                ; a pixel is calculated using
                ; the following formula:
                ;
                ;   0xA000 + (Y/8)*320 + Y%8 + (X*8)/8
                ;
                ; which translates into
                ; following instructions:
                ;
                ;     0xA000
                ;   + (Y>>3) << 8
                ;   + (Y>>3) << 6
                ;   + Y & 7
                ;   + X << 3

                ; load Y_COORD, which at this point
                ; is still <200
                LDA Y_COORD_L

                TAY ; we need one copy of Y for Y%8 later

                ; do the div 8 first
                LSR
                LSR
                LSR

                ; store in high byte to do the << 8
                STA Y_COORD_H
                STZ Y_COORD_L

                TAX ; save number
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL

                CLC
                ADC Y_COORD_L
                STA Y_COORD_L

                TXA ; restore number
                LSR
                LSR

                CLC
                ADC Y_COORD_H
                STA Y_COORD_H

                ; Y now is Y/8 * 256 + Y/8 * 64

                TYA
                AND #7
                CLC
                ADC Y_COORD_L
                STA Y_COORD_L
_skip
                ; Add (X / 8) * 8 = (X & $FFF8) to 16-bit Y_COORD pointer
                LDA X_COORD_L
                AND #%11111000
                CLC
                ADC Y_COORD_L
                STA Y_COORD_L

                LDA X_COORD_H
                ADC Y_COORD_H           ; carry from low-byte add is intentional here

                CLC                     ;
                ADC #$A0                ; add $A000 display base
                STA Y_COORD_H           ;

                ; Bit inside the byte is (mapped X) % 8, MSB-first
                LDA X_COORD_L
                AND #7
                TAX
                LDA revpow_of_two,X



                LDY STATIC
                BEQ _white
_black          ORA (Y_COORD)
                STA (Y_COORD)
                BRA _done
_white          EOR #$FF
                AND (Y_COORD)
                STA (Y_COORD)

_done           JSR ISOMER.START_EXECUTION
                #PHTMP 0
                #FNRET
;-------------- drawPixel



; MARK:         Screen.drawHorizontalLine
;-------------- (UInt16 x1, UInt16 y, UInt16 x2)
x0_l            = ISOMER.TMP + 0
x0_h            = ISOMER.TMP + 1
x1_l            = ISOMER.TMP + 2
x1_h            = ISOMER.TMP + 3

drawHorizontalLine
                #PHARG 0
                #PLTMP 0
                #PHARG 2
                #PLTMP 1
                #VMEXT

                LDY #2
                LDA (ISOMER.ARG),Y
                INC A
                INC A
                AND #%00000011
                BEQ _discard
                INC x1_l
                BNE _loop
                INC x1_h

_loop           LDA x0_l
                CMP x1_l
                BNE _continue
                LDA x0_h
                CMP x1_h
                BNE _continue

_discard        JSR ISOMER.START_EXECUTION
                #PHARG 0
                #FNRET

_continue       JSR ISOMER.START_EXECUTION
                #PHTMP 0
                #PHARG 1
                #FNCAL 2, drawPixel
                #PLTMP 2
                #VMEXT

                INC x0_l
                BNE _loop
                INC x0_h
                BRA _loop
;-------------- drawHorizontalLine











; MARK:         Screen.drawLine
;-------------- (UInt16 x, UInt16 y)
drawLine
                #PHBYT 0
                #PHBYT 0
                #PHBYT 0
                #PHBYT 0
                #PHBYT 0
                #PHBYT 0
                #PHBYT 0
                #PHARG 2
                #PHARG 0
                #WDSUB
                #FNCAL 1, stdlib_Math.abs
                #PLLCL 0
                #PHARG 3
                #PHARG 1
                #WDSUB
                #FNCAL 1, stdlib_Math.abs
                #PLLCL 1
                #PHARG 0
                #PHARG 2
                #WDLET
                #PLLCL 5
                #PHARG 1
                #PHARG 3
                #WDLET
                #PLLCL 6
                #PHLCL 1
                #PHIMM 0
                #WDEQU
                #IGOTO IF_TRUE0
                #JGOTO IF_FALSE0
IF_TRUE0
                #PHARG 0
                #PHARG 2
                #WDGRT
                #IGOTO IF_TRUE1
                #JGOTO IF_FALSE1
IF_TRUE1
                #PHARG 2
                #PLLCL 2
                #PHARG 0
                #PLLCL 3
                #JGOTO IF_END1
IF_FALSE1
                #PHARG 0
                #PLLCL 2
                #PHARG 2
                #PLLCL 3
IF_END1
WHILE_EXP0
                #PHLCL 2
                #PHLCL 3
                #WDGRT
                #WDNOT
                #WDNOT
                #IGOTO WHILE_END0
                #PHLCL 2
                #PHARG 1
                #FNCAL 2, drawPixel
                #PLTMP 0
                #PHLCL 2
                #PHIMM 1
                #WDADD
                #PLLCL 2
                #JGOTO WHILE_EXP0
WHILE_END0
                #PHIMM 0
                #FNRET
IF_FALSE0
                #PHLCL 0
                #PHIMM 0
                #WDEQU
                #IGOTO IF_TRUE2
                #JGOTO IF_FALSE2
IF_TRUE2
                #PHARG 1
                #PHARG 3
                #WDGRT
                #IGOTO IF_TRUE3
                #JGOTO IF_FALSE3
IF_TRUE3
                #PHARG 3
                #PLLCL 2
                #PHARG 1
                #PLLCL 3
                #JGOTO IF_END3
IF_FALSE3
                #PHARG 1
                #PLLCL 2
                #PHARG 3
                #PLLCL 3
IF_END3
WHILE_EXP1
                #PHLCL 2
                #PHLCL 3
                #WDGRT
                #WDNOT
                #WDNOT
                #IGOTO WHILE_END1
                #PHARG 0
                #PHLCL 2
                #FNCAL 2, drawPixel
                #PLTMP 0
                #PHLCL 2
                #PHIMM 1
                #WDADD
                #PLLCL 2
                #JGOTO WHILE_EXP1
WHILE_END1
                #PHIMM 0
                #FNRET
IF_FALSE2
WHILE_EXP2
                #PHLCL 2
                #PHLCL 0
                #WDGRT
                #WDNOT
                #PHLCL 3
                #PHLCL 1
                #WDGRT
                #WDNOT
                #WDAND
                #WDNOT
                #IGOTO WHILE_END2
                #PHLCL 5
                #IGOTO IF_TRUE4
                #JGOTO IF_FALSE4
IF_TRUE4
                #PHLCL 6
                #IGOTO IF_TRUE5
                #JGOTO IF_FALSE5
IF_TRUE5
                #PHARG 0
                #PHLCL 2
                #WDADD
                #PHARG 1
                #PHLCL 3
                #WDADD
                #FNCAL 2, drawPixel
                #PLTMP 0
                #JGOTO IF_END5
IF_FALSE5
                #PHARG 0
                #PHLCL 2
                #WDADD
                #PHARG 1
                #PHLCL 3
                #WDSUB
                #FNCAL 2, drawPixel
                #PLTMP 0
IF_END5
                #JGOTO IF_END4
IF_FALSE4
                #PHLCL 6
                #IGOTO IF_TRUE6
                #JGOTO IF_FALSE6
IF_TRUE6
                #PHARG 0
                #PHLCL 2
                #WDSUB
                #PHARG 1
                #PHLCL 3
                #WDADD
                #FNCAL 2, drawPixel
                #PLTMP 0
                #JGOTO IF_END6
IF_FALSE6
                #PHARG 0
                #PHLCL 2
                #WDSUB
                #PHARG 1
                #PHLCL 3
                #WDSUB
                #FNCAL 2, drawPixel
                #PLTMP 0
IF_END6
IF_END4
                #PHLCL 4
                #PHIMM 0
                #WDLET
                #IGOTO IF_TRUE7
                #JGOTO IF_FALSE7
IF_TRUE7
                #PHLCL 2
                #PHIMM 1
                #WDADD
                #PLLCL 2
                #PHLCL 4
                #PHLCL 1
                #WDADD
                #PLLCL 4
                #JGOTO IF_END7
IF_FALSE7
                #PHLCL 3
                #PHIMM 1
                #WDADD
                #PLLCL 3
                #PHLCL 4
                #PHLCL 0
                #WDSUB
                #PLLCL 4
IF_END7
                #JGOTO WHILE_EXP2
WHILE_END2
                #PHIMM 0
                #FNRET







; MARK:         Screen.drawRectangle
;-------------- (UInt x1, UInt y1, UInt x2, UInt y2)
drawRectangle
                #PHARG 0
                #PHARG 2
                #WDGRT
                #PHARG 1
                #PHARG 3
                #WDGRT
                #PHARG 0
                #PHBYT 0
                #WDLET
                #PHARG 2
                #PHWRD 511
                #WDGRT
                #PHARG 1
                #PHBYT 0
                #WDLET
                #PHARG 3
                #PHBYT 255
                #WDGRT
                #WDOOR
                #WDOOR
                #WDOOR
                #WDOOR
                #WDOOR
                #IGOTO ERROR_09
label4
                #PHARG 1
                #PHARG 3
                #WDGRT
                #IGOTO label5

                #PHARG 0
                #PHARG 1
                #PHARG 2
                #FNCAL 3, drawHorizontalLine
                #PLTMP 0

                #PHARG 1
                #PHBYT 1
                #WDADD
                #PLARG 1
                #JGOTO label4
label5
                #PHARG 0
                #FNRET
ERROR_09
                #PHBYT 9
                #VMERR
;-------------- drawRectangle



; MARK:         Screen.drawCircle
;-------------- (UInt x, UInt y, UInt r)
drawCircle
                #PHBYT 0
                #PHBYT 0
                #PHARG 2
                #WDNEG
                #PLLCL 1
label6
                #PHLCL 1
                #PHARG 2
                #WDGRT
                #IGOTO label7
                #PHARG 2
                #PHARG 2
                #FNCAL 2, stdlib_Math.multiply
                #PHLCL 1
                #PHLCL 1
                #FNCAL 2, stdlib_Math.multiply
                #WDSUB
                #FNCAL 1, stdlib_Math.sqrt
                #PLLCL 0
                #PHARG 0
                #PHLCL 0
                #WDSUB
                #PHARG 1
                #PHLCL 1
                #WDADD
                #PHARG 0
                #PHLCL 0
                #WDADD
                #FNCAL 3, stdlib_Screen.drawHorizontalLine
                #PLTMP 0
                #PHLCL 1
                #PHBYT 1
                #WDADD
                #PLLCL 1
                #JGOTO label6
label7
                #PHTMP 0
                #FNRET
;-------------- drawCircle

                .ENDPROC
;;------------- Screen





;;---- Sys
stdlib_Sys      .PROC

; MARK:         Sys.err
;-------------- (Int16 code)
error
                #PHARG 0
                #VMERR
;-------------- err

; MARK:         Sys.wait
;-------------- (UInt16 duration)
wait
                #PHARG 0
                #FNRET
;-------------- wait

; MARK:         Sys.halt
;-------------- ()
halt
                #VMEXT
_loop           BRA _loop
;-------------- wait

                .ENDPROC
;;------------- Sys





;;---- Output
stdlib_Output   .PROC

; MARK:         Output.moveCursor
;-------------- (Int16 i, Int16j)
moveCursor
                #PHTMP 0
                #FNRET
;-------------- moveCursor

; MARK:         Output.printChar
;-------------- (Int16 c)
printChar
                #PHTMP 0
                #FNRET
;-------------- printChar

; MARK:         Output.printString
;-------------- (String* s)
printString
                #PHTMP 0
                #FNRET
;-------------- printString

; MARK:         Output.printInt
;-------------- (Int16 i)
printInt
                #PHTMP 0
                #FNRET
;-------------- printInt

; MARK:         Output.println
;-------------- ()
println
                #PHTMP 0
                #FNRET
;-------------- println

; MARK:         Output.backSpace
;-------------- ()
backSpace
                #PHTMP 0
                #FNRET
;-------------- backSpace

                .ENDPROC
;;------------- Output





;;---- String
stdlib_String   .PROC

; MARK:         String.new
;-------------- (Int16 length)
new
                #PHTMP 0
                #FNRET
;-------------- new

; MARK:         String.dispose
;-------------- (String* this)
dispose
                #PHTMP 0
                #FNRET
;-------------- dispose

; MARK:         String.length
;-------------- (String* this)
length
                #PHBYT 0
                #FNRET
;-------------- length

; MARK:         String.charAt
;-------------- (String* this, Int16 index)
charAt
                #PHTMP 0
                #FNRET
;-------------- charAt

; MARK:         String.setCharAt
;-------------- (String* this, Int16 i, Int16 c)
setCharAt
                #PHTMP 0
                #FNRET
;-------------- setCharAt

; MARK:         String.appendChar
;-------------- (String* this, Int16 char)
appendChar
                #PHARG 0
                #FNRET
;-------------- appendChar

; MARK:         String.eraseLastChar
;-------------- (String* this)
eraseLastChar
                #PHTMP 0
                #FNRET
;-------------- eraseLastChar

; MARK:         String.intValue
;-------------- (String* this) -> Int16
intValue
                #PHBYT 0
                #FNRET
;-------------- intValue

; MARK:         String.setInt
;-------------- (String* this)
setInt
                #PHTMP 0
                #FNRET
;-------------- setInt



; MARK:         String.newLine
;-------------- ()
newLine
                #PHBYT 128
                #FNRET
;-------------- newLine

; MARK:         String.backSpace
;-------------- ()
backSpace
                #PHBYT 129
                #FNRET
;-------------- backSpace

; MARK:         String.doubleQuote
;-------------- ()
doubleQuote
                #PHBYT 34
                #FNRET
;-------------- doubleQuote

                .ENDPROC
;;------------- String
