.LOGICAL        $6000
.include "../../sources/isomer-16.asm"
.include "../testing.asm"

TestPositive    .macro value1, value2
                #PHIMM \value1          ; push value 1
                #PHIMM \value2          ; push value 2
                #WDGRT                  ; value 1 > value 2
                .endmacro

TestNegative    .macro value1, value2
                #PHIMM \value1          ; push value 1
                #PHIMM \value2          ; push value 2
                #WDGRT                  ; value 1 > value 2
                #WDNOT                  ;
                .endmacro

MAIN            ;; ---> inspect memory
                ;;      with "mem 1000"

                LDA #$cc                ;
                LDX #64                 ; initialize memory
_loop           STA $1000, X            ; to be viewed in
                DEX                     ; simulator with xCC
                BNE _loop               ;

                #LoadImmediateAt ISOMER.SP,  $0FFE
                #LoadImmediateAt ISOMER.LCL, $1030

                JSR ISOMER.start_execution

                #TestPositive %0111111111111111, %1000000000000000 ; 32767  > -32768 
                #TestPositive %1111111111111111, %1111111111111110 ; -1     >     -2 
                #TestPositive %1000000100000001, %1000000100000000 ; -32511 > -32512 
                #TestPositive %0000001000000000, %0000000111111111 ; 512    >    511 
                #TestPositive %0000000100000000, %0000000011111111 ; 256    >    255 
                #TestPositive %1000000000000010, %1000000000000001 ; -32766 > -32767 
                #TestPositive %1111111111111111, %1000000000000000 ; -1     > -32768 
                #TestPositive %0111111111111111, %0111111100000000 ; 32767  >  32512 
                #TestPositive %0000000000000001, %0000000000000000 ; 1      >      0 
                #TestPositive %0000000000000000, %1111111111111111 ; 0      >     -1 

                #TestNegative %1000000000000000, %0111111111111111 ; -32768 < 32767
                #TestNegative %1111111111111110, %1111111111111111 ;     -2 < -1
                #TestNegative %1000000100000000, %1000000100000001 ; -32512 < -32511
                #TestNegative %0000000111111111, %0000001000000000 ;    511 < 512
                #TestNegative %0000000011111111, %0000000100000000 ;    255 < 256
                #TestNegative %1000000000000001, %1000000000000010 ; -32767 < -32766
                #TestNegative %1000000000000000, %1111111111111111 ; -32768 < -1
                #TestNegative %0111111100000000, %0111111111111111 ;  32512 < 32767
                #TestNegative %0000000000000000, %0000000000000001 ;      0 < 1
                #TestNegative %1111111111111111, %0000000000000000 ;     -1 < 0

                #TestNegative %0000000000000000, %0000000000000000 ;
                #TestNegative %0000000000000001, %0000000000000001 ;
                #TestNegative %1000000010000000, %1000000010000000 ;
                #TestNegative %1111111111111111, %1111111111111111 ;

                #VMEXT

                #TestcaseEnd

* = $FFFC
.WORD MAIN
.WORD 0
.ENDLOGICAL
