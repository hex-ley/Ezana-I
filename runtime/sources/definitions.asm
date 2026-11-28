M1              = $B8
M2              = $BA
M3              = $BC
M4              = $BE

M1_L            = M1
M1_H            = M1+1
M2_L            = M2
M2_H            = M2+1
M3_L            = M3
M3_H            = M3+1
M4_L            = M4
M4_H            = M4+1

GPR             = $C0
GPR0            = GPR+0
GPR1            = GPR+2
GPR2            = GPR+4
GPR3            = GPR+6
GPR4            = GPR+8
GPR5            = GPR+10
GPR6            = GPR+12
GPR7            = GPR+14

TIME            = M4



;; MARK: Cody Symbols

VIA_BASE        = $9F00
VIA_IORB        = VIA_BASE+$0
VIA_IORA        = VIA_BASE+$1
VIA_DDRB        = VIA_BASE+$2
VIA_DDRA        = VIA_BASE+$3
VIA_T1CL        = VIA_BASE+$4
VIA_T1CH        = VIA_BASE+$5
VIA_SR          = VIA_BASE+$A
VIA_ACR         = VIA_BASE+$B
VIA_PCR         = VIA_BASE+$C
VIA_IFR         = VIA_BASE+$D
VIA_IER         = VIA_BASE+$E

VID_CTRL_REG    = $D001
VID_CTRL_CLR    = $D002
VID_CTRL_PXL    = $D003
VID_VRAM_PXL    = $A000
VID_VRAM_CLR    = $D800

ISRPTR          = $08

KEYROWS         = $10
KEYLOCK         = $1A
KEYMODS         = $1B
KEYCODE         = $1C
KEY_META        = $0F
KEY_CODY        = $0B





LUT             .PROC

powers_of_two   .BYTE 1, 2, 4, 8, 16, 32, 64, 128
revpow_of_two   .BYTE 128, 64, 32, 16, 8, 4, 2, 1
pixelmask_inc   .BYTE 0, 255, 1, 255, 2,  3, 255,   4

                .ENDPROC
