.cpu "65c02"
.include "definitions.asm"





;;
;; MARK: Math
;;
;; Addition,
;; Subtraction,
;; Multiplication
;; Division
;;
;; A      in VReg. M1
;; B      in VReg. M2
;; result in VReg. M1
;;

ADDITION        LDA M1_L                ;
                CLC                     ;
                ADC M2_L                ;
                STA M1_L                ;
                LDA M1_H                ;
                ADC M2_H                ;
                STA M1_H                ;
                RTS                     ;

SUBTRACTION     LDA M1_L                ;
                SEC                     ;
                SBC M2_L                ;
                STA M1_L                ;
                LDA M1_H                ;
                SBC M2_H                ;
                STA M1_H                ;
                RTS                     ;

MULTIPLICATION  STZ M3_L                ; initialize
                STZ M3_H                ; result to 0
                LDX #15                 ;

_loop           LSR M2_H                ;
                ROR M2_L                ;
                BCC _skip               ;
                CLC                     ;
                LDA M1_L                ;
                ADC M3_L                ;
                STA M3_L                ;
                LDA M1_H                ;
                ADC M3_H                ;
                STA M3_H                ;

_skip           ASl M1_L                ;
                ROL M1_H                ;
                DEX                     ;
                BNE _loop               ;
                RTS                     ;


;;
;; MARK: Bits
;;
;; Logical Left / Right Shift,
;; Arithmetic Right Shift
;;
;; number of shifts in Reg.  Y
;; operand          in VReg. Math 1
;;

LOGICLEFTSHIFT  LDA M1_L                ; A = M1_H
_loop           DEY                     ; Y--
                BMI _DONE               ; if Y<0: done
                ASL                     ;
                TAX                     ;
                LDA M1_H                ;
                ROL                     ;
                STA M1_H                ;
                TXA                     ;
                BRA _LOOP               ;
_done           STA M1_L                ;
                RTS                     ;

LOGICRIGHTSHIFT LDA M1_H                ; A = M1_H
_loop           DEY                     ; Y--
                BMI _done               ; if Y<0: done
                LSR                     ;
                TAX                     ;
                LDA M1_L                ;
                ROR                     ;
                STA M1_L                ;
                TXA                     ;
                BRA _loop               ;
_done           STA M1_H                ;
                RTS                     ;

ARITHRIGHTSHIFT LDA M1_H                ; A = M1_H
_loop           DEY                     ; Y--
                BMI _done               ; if Y<0: done
                SEC                     ;
                ROR                     ;
                TAX                     ;
                LDA M1_L                ;
                ROR                     ;
                STA M1_L                ;
                TXA                     ;
                BRA _loop               ;
_done           STA M1_H                ;
                RTS                     ;

BITWISEAND      LDA m1_l                ;
                AND m2_l                ;
                STA m1_l                ;
                LDA m1_h                ;
                AND m2_h                ;
                STA m1_h                ;
                RTS                     ;

BITWISEOR       LDA m1_l                ;
                ORA m2_l                ;
                STA m1_l                ;
                LDA m1_h                ;
                ORA m2_h                ;
                STA m1_h                ;
                RTS                     ;




LOADARGINTOREG  LDA (ISOMER.ARG),Y      ; A = mem[ARG+Y]    (= mem[ARG + 2*index])
                STA 0,X                 ; mem[reg] = A      (= mem[ARG + 2*index])
                INX                     ; X = X + 1         (= reg + 1)
                INY                     ; Y = Y + 1         (= 2*index + 1)
                LDA (ISOMER.ARG),Y      ; A = mem[ARG+Y]    (= mem[ARG + 2*index + 1])
                STA 0,X                 ; mem[reg+1] = A    (= mem[ARG + 2*index + 1])
                RTS                     ;





;; MARK: Convenience Macros

MATH_ADD        .MACRO 
                JSR ADDITION
                .ENDMACRO

MATH_SUB        .MACRO 
                JSR SUBTRACTION
                .ENDMACRO

BITW_AND        .MACRO 
                JSR BITWISEAND
                .ENDMACRO

BITW_OOR        .MACRO 
                JSR BITWISEOR
                .ENDMACRO

MATH_LSH        .macro nShifts
                LDY #\nShifts
                JSR LOGICLEFTSHIFT
                .endmacro

MATH_RSH        .macro nShifts
                LDY #\nShifts
                JSR LOGICRIGHTSHIFT
                .endmacro

MATH_ARS        .macro nShifts
                LDY #\nShifts
                JSR ARITHRIGHTSHIFT
                .endmacro



;; Load ARG[n] => VReg
LOAD_ARG        .macro index, register
                LDX #(\register)
                LDY #(\index*2)
                JSR LOADARGINTOREG
                .endmacro



LOAD_IMM        .macro imm, reg
                .if (<(\imm)) != 0
                LDA #<(\imm)
                STA \reg
                .else
                STZ \reg
                .endif

                .if (>(\imm)) != 0
                LDA #>(\imm)
                STA \reg + 1
                .else
                STZ \reg + 1
                .endif
                .endmacro



COPY_REG        .MACRO register1, register2
                LDA \register1
                STA \register2
                LDA \register1 + 1
                STA \register2 + 1
                .ENDMACRO



PLLM1           .MACRO index
                .BYTE $24
                .ENDMACRO

PLLM2           .MACRO index
                .BYTE $25
                .ENDMACRO

PLLM3           .MACRO index
                .BYTE $26
                .ENDMACRO

PLLM4           .MACRO index
                .BYTE $27
                .ENDMACRO



PSHM1           .MACRO index
                .BYTE $84
                .ENDMACRO

PSHM2           .MACRO index
                .BYTE $85
                .ENDMACRO

PSHM3           .MACRO index
                .BYTE $86
                .ENDMACRO

PSHM4           .MACRO index
                .BYTE $87
                .ENDMACRO








DEBUG_VIDSTA    .macro row, col
                STA $A000 + (\row/8)*320 + (\row%8) + \col*8
                .endmacro
