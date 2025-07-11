.LOGICAL        $6000
.include "../../sources/stdlibrary.asm"
.include "../testing.asm"

MAIN            ;; ---> inspect memory
                ;;      with "mem 1000"
                #LoadImmediateAt ISOMER.SP,   $0FFE
                #LoadImmediateAt ISOMER.LCL,  $100A
                #LoadImmediateAt ISOMER.ARG,  $1000

                JSR ISOMER.start_execution

                #PHIMM 100
                #PHIMM 123
                #FNCAL 2, stdlib_Math.multiply

                #VMEXT
                #TestcaseEnd

* = $FFFC
.WORD MAIN
.WORD 0
.ENDLOGICAL