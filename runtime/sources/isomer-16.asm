;;
;; Isomer-16 (v1.0)
;;
;;
;;
;; 16bit Virtual Stack Machine Implementation and Bytecode Interpreter.
;; Start Execution with a JSR to START_EXECUTION - all following bytes
;; are interpreted as Isomer-16 Instructions until a VMEXT Instruction
;; is met. Execution resumes in normal "65C02"-mode right after. The 
;; State of the VM is NOT reset upon Starting or Stopping its Execution.
;; The Memory Segment Pointers SP, LCL, ARG, THIS, THAT, STC have to be
;; set manually before starting Execution.
;;
;; Operations include Indexed Pushing and Pulling from various Memory
;; Segments, Pushing of Immediate Values, various arithmetic, boolean
;; and comparing Operations on the topmost Words on the Stack, Function
;; Calls and Returns and Flow Control as well as VM Control Operations.
;;
;; Instructions are either encoded as an "Element" Instruction wich
;; only encodes a single Operation, or as an "Compound" Instruction
;; wich encodes both an Operation in the high Nibble, and an additional
;; Parameter (mostly an Index) in the low Nibble of a Byte. Both Byte-
;; code Formats can be followed by one or two additional Bytes acting
;; as an additional Parameter wich cannot be compressed into a Nibble
;; (such as an Address, or a 16bit Immediate).
;;
;;
;;
;; +---------------------------------------------------------------------------------------------------------------------------------------
;; | Element Instructions                                          
;; |                                                               |
;; | Instructions              Mnemonics   Bytecode     Argument   | Description
;; +-------------------------+-----------+----------+--------------+----------------------------------------------------------------------
;; | VM EXiT                 |   VMEXT   |    00    |              | Exits the VM. Following Bytes are executed normally in "65C02" mode.
;; | VM ERRor                |   VMERR   |    01    |              | Jumps to the Error Handling Routine (Vector located at ERROR)
;; | SET STatic base address |   SETST   |    02    | 2 Byte Addr. | Sets the Base Address of the Static Segment to the specified Address
;; | PusH WoRD               |   PHWRD   |    03    | 2 Byte Imm.  | Pushes the 16bit Immediate onto the Stack
;; | PusH BYTe               |   PHBYT   |    04    | 1 Byte Imm.  | Pushes the  8bit Immediate onto the Stack (High Byte will be Zero)
;; | PusH PoinTer A          |   PHPTA   |    05    |              |
;; | PusH PoinTer B          |   PHPTB   |    06    |              |
;; | PulL PoinTer A          |   PLPTA   |    07    |              |
;; | PulL PoinTer B          |   PLPTB   |    08    |              |
;; | WorD ADDition           |   WDADD   |    09    |              |
;; | WorD SUBtraction        |   WDSUB   |    0A    |              |
;; | WorD NEGation           |   WDNEG   |    0B    |              |
;; | ( reserved )            |     -     |    0C    |              |
;; | ( reserved )            |     -     |    0D    |              |
;; | WorD EQUals             |   WDEQU   |    0E    |              |
;; | WorD LEss Than          |   WDLET   |    0F    |              |
;; | WorD GReater Than       |   WDGRT   |    10    |              |
;; | WorD bitwise AND        |   WDAND   |    11    |              |
;; | WorD bitwise OR         |   WDOOR   |    12    |              |
;; | WorD bitwise NOT        |   WDNOT   |    13    |              |
;; | Just GOTO               |   JGOTO   |    14    | 2 Byte Addr. | Unconditionally jumps to the specified Address by setting the PC accordingly
;; | If GOTO                 |   IGOTO   |    15    | 2 Byte Addr. | Pops the topmost Word on the Stack, and if not Zero, jumps to the specified Address by setting the PC accordingly. Otherwise resumes Execution normally
;; | FuNction RETurn         |   FNRET   |    16    |              | Replace Arguments with Top of Stack, and destruct stack frame and restore callers state
;; +-------------------------+-----------+----------+--------------+-----------------------------------------------------------------------
;;
;;
;;
;; +---------------------------------------------------------------
;; | Compound Instructions
;; |
;; | Instructions              Mnemonics   Bytecode + Argument
;; |                                          (High Nibble)
;; +-------------------------+-----------+---------------------+---
;; | PulL TeMP               |   PLTMP   |  2_                 |
;; | PulL LoCaL              |   PLLCL   |  3_                 |
;; | PulL ARGument           |   PLARG   |  4_                 |
;; | PulL THIs               |   PLTHI   |  5_                 |
;; | PulL THAt               |   PLTHA   |  6_                 |
;; | PulL STAtic             |   PLSTA   |  7_                 |
;; | PusH TeMp               |   PHTMP   |  8_                 |
;; | PusH LoCal              |   PHLCL   |  9_                 |
;; | PusH ARgument           |   PHARG   |  A_                 |
;; | PusH ThIs               |   PHTHI   |  B_                 |
;; | PusH ThAt               |   PHTHA   |  C_                 |
;; | PusH STatic             |   PHSTA   |  D_                 |
;; | FuNction CALl           |   FNCAL   |  E_ + 2 Byte Addr.  |
;; +-------------------------+-----------+---------------------+---
;;

.cpu            "65c02"
ISOMER          .PROC





;; MARK: Definitions
;;
;; VM Virtual Registers
;; 16 Registers of two Bytes
;; from xA0 to xBE
;;

SP              = $A0                   ; Pointer  Top of Stack
PC              = $A2                   ; Pointer  Current Bytecode
LCL             = $A4                   ; SegPtr.  Local Variables
ARG             = $A6                   ; SegPtr.  Arguments
THIS            = $A8                   ; SegPtr. "This"
THAT            = $AA                   ; SegPtr. "That"
STC             = $AC                   ; SegPtr.  Static Variables
FRM             = $AE                   ; Pointer  Return Frame
PTR             = THIS                  ; Segment "Pointer"   (THIS / THAT)
TMP             = $B0                   ; Segment "Temporary" (16 Registers)

SP_L            = SP+0
SP_H            = SP+1
PC_L            = PC+0
PC_H            = PC+1
LCL_L           = LCL+0
LCL_H           = LCL+1
ARG_L           = ARG+0
ARG_H           = ARG+1
STC_L           = STC+0
STC_H           = STC+1
FRM_L           = FRM+0
FRM_H           = FRM+1

;;
;; Other Configuration
;;

ERROR           = $FE                   ; Error Handler Jump Vector





;; MARK: Jump Tables

EXEC_ELEMENT    .WORD SRT_VMEXT
                .WORD SRT_VMERR
                .WORD SRT_SETST
                .WORD SRT_PHWRD
                .WORD SRT_PHBYT
                .WORD SRT_PHPTA
                .WORD SRT_PHPTB
                .WORD SRT_PLPTA
                .WORD SRT_PLPTB
                .WORD SRT_WDADD
                .WORD SRT_WDSUB
                .WORD SRT_WDNEG
                .WORD 0                 ; reserved WDMUL/SPDUP
                .WORD 0                 ; reserved WDDIV/SPDEC
                .WORD SRT_WDEQU
                .WORD SRT_WDLET
                .WORD SRT_WDGRT
                .WORD SRT_WDAND
                .WORD SRT_WDOOR
                .WORD SRT_WDNOT
                .WORD SRT_JGOTO
                .WORD SRT_IGOTO
                .WORD SRT_FNRET

EXEC_COMPOUND   .WORD SRT_PLTMP
                .WORD SRT_PLLCL
                .WORD SRT_PLARG
                .WORD SRT_PLTHI
                .WORD SRT_PLTHA
                .WORD SRT_PLSTA
                .WORD SRT_PHTMP
                .WORD SRT_PHLCL
                .WORD SRT_PHARG
                .WORD SRT_PHTHI
                .WORD SRT_PHTHA
                .WORD SRT_PHSTA
                .WORD SRT_FNCAL

; .ENDPAGE





;; MARK: Fetch-Decode
;;
;; The Program Counter always points to the Byte before the next
;; Instruction, and needs to be incremented BEFORE Execution. 
;;

START_EXECUTION PLA                     ; pull return address from stack
                STA PC_L                ; ( little endian! ) and use as
                PLA                     ; program counter; following bytes
                STA PC_H                ; are Isomer-16 Instructions

FETCH_NEXT_BYTE INC PC_L                ;
                BNE _fetch              ;
                INC PC_H                ;

_fetch          LDA (PC)                ; fetch bytecode
                BIT #%11100000          ; if bytecode > x01FF:
                BNE _dec_compound       ; compound instruction

_dec_element    ;; element instruction
                ;; opcodes x00 - x0F
                ASL                     ; multiply index by two
                TAX                     ; move into Register X
                JMP (exec_element,X)    ;

_dec_compound   ;; compound instruction
                ;; opcodes x2. - xE.
                TAX                     ; preserve whole bytecode
                AND #%00001111          ; mask out segment index
                ASL                     ; multiply offset by two
                TAY                     ; move into Register Y
                TXA                     ; restore whole bytecode
                
                LSR                     ; shift operation to low
                LSR                     ; nibble (implicit multi-
                LSR                     ; plication by two)
                AND #%00011110          ; mask out operation
                TAX                     ; move into Register X
                JMP (exec_compound-4,X) ; subtract 4 to normalize





;; MARK: SRTs VM Control

INCREMENT_SP    INC SP_L                ;
                INC SP_L                ;   if low byte is zero
                BNE _skip               ; > overflow will occur
                INC SP_H                ; > increment high byte
_skip           RTS                     ;

DECREMENT_SP    LDA SP_L                ;   if low byte is zero
                BNE _skip               ; > overflow will occur
                DEC SP_H                ; > decrement high byte
_skip           DEC SP_L                ;
                DEC SP_L                ;
                RTS                     ;





SRT_VMEXT       LDA PC_H                ; push the virtual PC onto the
                PHA                     ; stack - the RTS consumes the
                LDA PC_L                ; address and increments it by
                PHA                     ; one, continuing normal execution
                RTS                     ; after the VMEXT instruction

SRT_VMERR       JMP (ERROR)             ; - jump to error handler

SRT_SETST       LDY #1                  ;     Y = 1
                LDA (PC),Y              ;     A = PC[1]
                STA STC_L               ; STC_L = A
                INY                     ;     Y = 2
                LDA (PC),Y              ;     A = PC[2]
                STA STC_H               ; STC_H = A

INCREMENT_PC    LDA PC_L                ;
                CLC                     ; - always clear your carry or
                ADC #2                  ;   the most horrific off-by-one
                STA PC_L                ;   errors might haunt you
                BCC _skip               ;
                INC PC_H                ;
_skip           BRA fetch_next_byte     ;





;; MARK: SRTs Flow Control

SRT_IGOTO       JSR decrement_sp        ;
                LDY #2                  ;
                LDA (SP),Y              ;
                BNE srt_jgoto           ;
                INY                     ;
                LDA (SP),Y              ;
                BEQ increment_pc        ;

SRT_JGOTO       LDY #1                  ;    Y = 1
                LDA (PC),Y              ;    A = PC[1]
                TAX                     ;    X = PC[1]
                INY                     ;    Y = 2
                LDA (PC),Y              ;    A = PC[2]
                STA PC_H                ; PC_L = A          ! store PC after
                STX PC_L                ; PC_H = A          ! fetching address
                BRA fetch_next_byte     ;





;; MARK: SRTs Functions

SRT_FNRET       ;-- set frame pointer
                LDA LCL_L               ;
                SEC                     ;
                SBC #10                 ; FRM = LCL - 10
                STA FRM_L               ;
                LDA LCL_H               ;
                BCS _skip1              ;
                DEC A                   ;
_skip1          STA FRM_H               ;

                ;-- return address
                LDY #1                  ;
                LDA (FRM)               ;
                STA PC_L                ;
                LDA (FRM),Y             ;
                STA PC_H                ;

                ;-- return value
                LDA (SP)                ;
                STA (ARG)               ;
                LDA (SP),Y              ;
                STA (ARG),Y             ;

                ;-- restore SP
                LDA ARG_L               ;
                STA SP_L                ;
                LDA ARG_H               ;
                STA SP_H                ;

                ;-- restore registers
                INY                     ;
_loop           LDA (FRM),Y             ;
                STA LCL-2,Y             ;
                INY                     ;
                CPY #10                 ;
                BNE _loop               ;
                BRA increment_pc        ;





SRT_FNCAL       PHY                     ; - push number of arguments
                    
                ;-- save registers
                LDY #2                  ;
_loop           LDA PC-2,Y              ;
                STA (SP),Y              ;
                INY                     ;
                CPY #12                 ;
                BNE _loop               ;

                ;-- reposition ARG
                PLA                     ; - pull number of arguments
                STA ARG_L               ; - temp save for subtraction
                SEC                     ;
                LDA SP_L                ;
                SBC ARG_L               ; ARG = SP - nArgs + 1
                STA ARG_L               ;
                LDA SP_H                ;
                SBC #0                  ;
                STA ARG_H               ;
                LDA ARG_L               ;
                CLC                     ;
                ADC #2                  ;
                STA ARG_L               ;
                BCC _skip1              ;
                INC ARG_H               ;

_skip1          ;-- increment SP
                LDA SP_L                ;
                CLC                     ;
                ADC #10                 ;
                STA SP_L                ;
                BCC _skip2              ;   if addition overflowed
                INC SP_H                ; > increment high byte of SP
                CLC                     ; > clear carry for next ADC

                ;-- reposition LCL
_skip2          LDA SP_L                ;
                ADC #2                  ;
                STA LCL_L               ;
                LDA SP_H                ;
                BCC _skip3              ;
                INC A                   ;
_skip3          STA LCL_H               ;
                JMP srt_jgoto           ;





;; MARK: SRTs Math

;;
;; WDNEG:       NEG x = 0 - x
;;
;;              common "push X/A" endpoint - pushes
;;              register X and A onto the stack and
;;              jumps back to fetch the next bytecode.
;;              the high byte is stored in register A,
;;              the  low byte is stored in register X.
;;

SRT_WDNEG       SEC                     ;
                LDA #0                  ;
                SBC (SP)                ; A = 0 - SP[0]
                TAX                     ; move low byte into register X
                LDY #1                  ;
                LDA #0                  ;
                SBC (SP),Y              ; A = 0 - SP[1]
                BRA push_xa             ;

SRT_WDSUB       JSR decrement_sp        ;
                LDA (SP)                ;
                LDY #2                  ;
                SEC                     ;
                SBC (SP),Y              ;
                TAX                     ;
                DEY                     ;
                LDA (SP),Y              ;
                LDY #3                  ;
                SBC (SP),Y              ;
                BRA push_xa             ;

SRT_WDADD       JSR decrement_sp        ;
                LDA (SP)                ;
                LDY #2                  ;
                CLC                     ;
                ADC (sp),Y              ;
                TAX                     ;
                DEY                     ;
                LDA (sp),Y              ;
                LDY #3                  ;
                ADC (sp),Y              ;
                BRA push_xa             ;





;; MARK: SRTs Bool

;;
;; WDNOT:       NOT x = $FF XOR x
;;
;;              common "store result" endpoint
;;              jumping back to fetch next bytecode
;;              high byte of result in register A,
;;              low  byte of result in register X
;;

SRT_WDNOT       LDA #$FF                ;
                EOR (SP)                ;
                TAX                     ;
                LDY #1                  ;
                LDA #$FF                ;
                EOR (SP),Y              ;
                BRA push_xa             ;

SRT_WDAND       JSR decrement_sp        ;
                LDA (SP)                ;
                LDY #2                  ;
                AND (SP),Y              ;
                TAX                     ;
                DEY                     ;
                LDA (SP),Y              ;
                LDY #3                  ;
                AND (SP),Y              ;
                BRA push_xa             ;
                
SRT_WDOOR       JSR decrement_sp        ;
                LDA (SP)                ;
                LDY #2                  ;
                ORA (SP),Y              ;
                TAX                     ;
                DEY                     ;
                LDA (SP),Y              ;
                LDY #3                  ;
                ORA (SP),Y              ;
                BRA push_xa             ;

;; BEFORE CALLING:
;; A == HB of res.
;; X == LB of res.
incr_push_xa    JSR increment_sp        ;
push_xa         LDY #1                  ;
                STA (SP),Y              ;
                TXA                     ;
                STA (SP)                ;
                JMP fetch_next_byte     ;





;; MARK: SRTs Push

SRT_PHPTA       LDY #THIS
                BRA srt_phzpg

SRT_PHPTB       LDY #THAT
                BRA srt_phzpg

SRT_PHTMP       TYA
                ORA #TMP
                TAY

SRT_PHZPG       LDA 0,Y
                TAX
                INY
                LDA 0,Y
                BRA incr_push_xa

SRT_PHLCL       LDA (LCL),Y
                TAX
                INY
                LDA (LCL),Y
                BRA incr_push_xa

SRT_PHARG       LDA (ARG),Y
                TAX
                INY
                LDA (ARG),Y
                BRA incr_push_xa

SRT_PHTHI       LDA (THIS),Y
                TAX
                INY
                LDA (THIS),Y
                BRA incr_push_xa

SRT_PHTHA       LDA (THAT),Y
                TAX
                INY
                LDA (THAT),Y
                BRA incr_push_xa

SRT_PHSTA       LDA (STC),Y
                TAX
                INY
                LDA (STC),Y
                BRA incr_push_xa





;; MARK: SRTs Immediate

SRT_PHWRD       JSR increment_sp        ;
                LDY #1                  ;     Y = 1
                LDA (PC),Y              ;     A = PC[1]         (immediate low byte)
                STA (SP)                ; SP[0] = A
                INY                     ;     Y = 2
                LDA (PC),Y              ;     A = PC[2]         (immediate high byte)
                DEY                     ;     Y = 1
                STA (SP),Y              ; SP[1] = A
                JMP increment_pc        ; increment PC by 2     (skip immediate)

SRT_PHBYT       JSR increment_sp        ;
                LDY #1                  ;     Y = 1
                LDA (PC),Y              ;     A = PC[1]
                STA (SP)                ; SP[0] = A
                LDA #0                  ;     A = 0
                STA (SP),Y              ; SP[1] = A (= 0)
                INC PC_L                ; increment PC by 1     (skip immediate)
                BNE _skip               ;
                INC PC_H                ;
_skip           JMP fetch_next_byte     ;





;; MARK: SRTs Pull

SRT_PLPTA       LDY #THIS
                BRA srt_plzpg

SRT_PLPTB       LDY #THAT
                BRA srt_plzpg

SRT_PLTMP       TYA
                ORA #TMP
                TAY

SRT_PLZPG       JSR decr_pull_ax
                STA 0,Y
                INY
                TXA
                STA 0,Y
                JMP fetch_next_byte

SRT_PLLCL       JSR decr_pull_ax
                STA (LCL),Y
                INY
                TXA
                STA (LCL),Y
                JMP fetch_next_byte

SRT_PLARG       JSR decr_pull_ax
                STA (ARG),Y
                INY
                TXA
                STA (ARG),Y
                JMP fetch_next_byte

SRT_PLTHI       JSR decr_pull_ax
                STA (THIS),Y
                INY
                TXA
                STA (THIS),Y
                JMP fetch_next_byte

SRT_PLTHA       JSR decr_pull_ax
                STA (THAT),Y
                INY
                TXA
                STA (THAT),Y
                JMP fetch_next_byte

SRT_PLSTA       JSR decr_pull_ax
                STA (STC),Y
                INY
                TXA
                STA (STC),Y
                JMP fetch_next_byte

decr_pull_ax    PHY
                JSR decrement_sp
                LDY #3
                LDA (SP),Y
                TAX
                DEY
                LDA (SP),Y
                PLY
                RTS





;; MARK: SRTs Comp

;;
;; signed comparison of high bytes using subtraction:
;; http://www.6502.org/tutorials/compare_beyond.html#5.1
;;
;; WDEQU:       check both low and high byte on equality
;; WDLET/WDGRT: signed comparison on high bytes
;;              if high byte is less / greater than: true
;;              else unsigned comparison on low bytes
;;
;;              common "store true / false" endpoint
;;              jumping back to fetch next bytecode
;;

SRT_WDEQU       JSR decrement_sp        ;
                LDA (SP)                ; A  = SP[0]
                LDY #2                  ;
                CMP (SP),Y              ; A == SP[2]
                BNE store_false         ; if SP[0] != SP[2]: false
                DEY                     ;
                LDA (SP),Y              ; A  = SP[1]
                LDY #3                  ;
                CMP (SP),Y              ; A == SP[3]
                BNE store_false         ; if SP[1] != SP[3]: false
                BRA store_true          ; if SP[1] != SP[3]: true

SRT_WDLET       JSR decrement_sp        ;
                LDY #1                  ;
                LDA (SP),Y              ; A  = SP[1]
                LDY #3                  ;
                SEC                     ;
                SBC (SP),Y              ; A -= SP[3]
                BVC _skip               ;
                EOR #%10000000          ; compare high bytes first
_skip           BMI store_true          ; if N == 1: SP[1] < SP[3]
                BNE store_false         ; if A != 0: SP[1] > SP[3]
                DEY                     ;
                LDA (SP)                ; A  = SP[0]
                CMP (SP),Y              ;
                BCC store_true          ;
                BRA store_false         ;

SRT_WDGRT       JSR decrement_sp        ;
                LDY #3                  ;
                LDA (SP),Y              ; A  = SP[3]
                LDY #1                  ;
                SEC                     ;
                SBC (SP),Y              ; A -= SP[1]
                BVC _skip               ;
                EOR #%10000000          ; compare high bytes first
_skip           BMI store_true          ; if N == 1: SP[3] < SP[1]
                BNE store_false         ; if A != 0: SP[3] > SP[1]
                INY                     ;
                LDA (SP),Y              ; A  = SP[2]
                CMP (SP)                ;
                BCC store_true          ;
;               BRA store_false         ;

store_false     LDA #$00                ;
                BRA store_bool          ;
store_true      LDA #$FF                ;
store_bool      LDY #1                  ;
                STA (SP),Y              ;
                STA (SP)                ;
                JMP fetch_next_byte     ;

                .ENDPROC











;; MARK: Instruction Macros



VMEXT           .macro
                .BYTE $00
                .endmacro
VMERR           .macro
                .BYTE $01
                .endmacro

SETST           .macro addr
                .BYTE $02, <(\addr), >(\addr)
                .endmacro



;; Convenience Pseudo Instruction
PHIMM           .MACRO immediate
                .IF \immediate > $FF
                #PHWRD \immediate
                .ELSE
                #PHBYT \immediate
                .ENDIF
                .ENDMACRO

PHWRD           .MACRO word
                .CERROR \word > $FFFF, "PHWRD: value out of range"
                .BYTE $03, <(\word), >(\word)
                .ENDMACRO

PHBYT           .MACRO byte
                .CERROR \byte > $FF, "PHBYT: value out of range"
                .BYTE $04, <(\byte)
                .ENDMACRO



PHPTA           .macro
                .BYTE $05
                .endmacro
PHPTB           .macro
                .BYTE $06
                .endmacro
PLPTA           .macro
                .BYTE $07
                .endmacro
PLPTB           .macro
                .BYTE $08
                .endmacro

WDADD           .macro
                .BYTE $09
                .endmacro
WDSUB           .macro
                .BYTE $0A
                .endmacro
WDNEG           .macro
                .BYTE $0B
                .endmacro
WDEQU           .macro
                .BYTE $0E
                .endmacro
WDLET           .macro
                .BYTE $0F
                .endmacro
WDGRT           .macro
                .BYTE $10
                .endmacro
WDAND           .macro
                .BYTE $11
                .endmacro
WDOOR           .macro
                .BYTE $12
                .endmacro
WDNOT           .macro
                .BYTE $13
                .endmacro



JGOTO           .macro addr
                .BYTE $14, <(\addr - 1), >(\addr - 1)
                .endmacro
IGOTO           .macro addr
                .BYTE $15, <(\addr - 1), >(\addr - 1)
                .endmacro
FNRET           .macro
                .BYTE $16
                .endmacro



PLTMP           .MACRO index
                .CERROR \index > $F, "PLTMP: index out of range"
                .BYTE $20 | \index
                .ENDMACRO
PLLCL           .MACRO index
                .CERROR \index > $F, "PLLCL: index out of range"
                .BYTE $30 | \index
                .ENDMACRO
PLARG           .MACRO index
                .CERROR \index > $F, "PLARG: index out of range"
                .BYTE $40 | \index
                .ENDMACRO
PLTHI           .MACRO index
                .CERROR \index > $F, "PLTHI: index out of range"
                .BYTE $50 | \index
                .ENDMACRO
PLTHA           .MACRO index
                .CERROR \index > $F, "PLTHA: index out of range"
                .BYTE $60 | \index
                .ENDMACRO
PLSTA           .MACRO index
                .CERROR \index > $F, "PLSTA: index out of range"
                .BYTE $70 | \index
                .ENDMACRO

PHTMP           .MACRO index
                .CERROR \index > $F, "PHTMP: index out of range"
                .BYTE $80 | \index
                .ENDMACRO
PHLCL           .MACRO index
                .CERROR \index > $F, "PHLCL: index out of range"
                .BYTE $90 | \index
                .ENDMACRO
PHARG           .MACRO index
                .CERROR \index > $F, "PHARG: index out of range"
                .BYTE $A0 | \index
                .ENDMACRO
PHTHI           .MACRO index
                .CERROR \index > $F, "PHTHI: index out of range"
                .BYTE $B0 | \index
                .ENDMACRO
PHTHA           .MACRO index
                .CERROR \index > $F, "PHTHA: index out of range"
                .BYTE $C0 | \index
                .ENDMACRO
PHSTA           .MACRO index
                .CERROR \index > $F, "PHSTA: index out of range"
                .BYTE $D0 | \index
                .ENDMACRO



FNCAL           .MACRO args, addr
                .CERROR \args >    $F, "FNCAL: too many arguments"
;               .CERROR \addr > $FFFF, "FNCAL: address out of range"
                .BYTE $E0 | \args, <(\addr-1), >(\addr-1)
                .ENDMACRO
