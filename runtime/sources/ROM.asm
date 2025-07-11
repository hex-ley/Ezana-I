


SIZE            = LAST - 1 - MAIN
ADDR            = $9EFF-SIZE            ; Program header for Cody BASIC's loader (needs to be first)
.WORD ADDR                              ; Starting address (just like KIM-1, Commodore, etc.)
.WORD LAST - 1                          ; Ending address (so we know when we're done loading)
.LOGICAL        ADDR                    ; The actual program gets loaded at ADDR





;; MARK: entrypoint
MAIN            JSR INIT
                JSR ISOMER.START_EXECUTION

LOOP
                #FNCAL 0, stdlib_Screen.clearScreen
                #PLTMP 0
                #FNCAL 0, USRFUNC_MAIN
                #PLTMP 0

WAIT
                #FNCAL 0, stdlib_Keyboard.keyPressed
                #PLTMP 0
                #PHTMP 0
                #PHBYT 'q'
                #WDEQU
                #IGOTO EXIT
                #PHTMP 0
                #PHBYT 'a'
                #WDEQU
                #IGOTO LOOP
                #JGOTO WAIT

EXIT            
                #VMEXT

                LDX #$FD                ; resetting the 
                TXS                     ; hardware SP to FD
                JMP ($FFFC)             ; Jump to Reset Vector





;; Initialize the entire VM System
;; and configure the Cody Computer
INIT            SEI                         ; disable interrupts

                STZ KEYLOCK
                STZ KEYMODS
                STZ KEYCODE

                #LOAD_IMM INTR, ISRPTR
                LDA #<50000
                STA VIA_T1CL
                LDA #>50000
                STA VIA_T1CH
                LDA #$40
                STA VIA_ACR
                LDA #$7F
                STA VIA_IER
                LDA #$C0
                STA VIA_IER
                LDA #$07
                STA VIA_DDRA

                LDA VID_CTRL_REG            ; set highres bitmap mode
                ORA #%01110000              ; set monochrome output
                STA VID_CTRL_REG            ;

                LDA #$E1                    ; high nibble: color RAM location -> $D800 (14 KiB offset from $A000)
                STA VID_CTRL_CLR            ; low  nibble: border color code  -> white
                LDA #$0F                    ; high nibble: pixel RAM location -> $A000 (00 KiB offset from $A000)
                STA VID_CTRL_PXL            ; low  nibble: character RAM (not used)

                ; initializing color RAM to 
                ; display black on white
                #load_imm VID_VRAM_CLR, GPR ;
                LDA #$01                    ;
                LDX #4                      ;

_loopX          LDY #0                      ;
_loopY          STA (GPR),Y
                INY
                BNE _loopY

                INC GPR + 1
                DEX
                BNE _loopX

                #LOAD_IMM $0200, ISOMER.SP
                #LOAD_IMM $0200, ISOMER.LCL
                #LOAD_IMM $0200, ISOMER.ARG
                #LOAD_IMM $0200, ISOMER.THIS
                #LOAD_IMM $0200, ISOMER.THAT
                #LOAD_IMM EXIT, ISOMER.ERROR

                RTS





;; Timer Interrupt Subroutine
INTR            
;                 INC TIME
;                 BCC _skip
;                 INC TIME + 1
; _skip

;                 JSR ISOMER.START_EXECUTION
;                 #PSHM3
;                 #PSHM4
;                 #WDGRT
;                 #IGOTO stdlib_Sys.done
;                 #VMEXT

                RTI





;; include VM User Code
;; and the VM System
.include "usercode.asm"

LAST
.ENDLOGICAL