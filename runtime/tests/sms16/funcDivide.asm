.LOGICAL        $6000
.include "../../sources/stdlibrary.asm"
.include "../testing.asm"

MAIN            ;; ---> inspect memory
                ;;      with "mem 1000"
                #LoadImmediateAt ISOMER.SP,   $0FFE
                #LoadImmediateAt ISOMER.LCL,  $100A
                #LoadImmediateAt ISOMER.ARG,  $1000

                JSR ISOMER.start_execution

                #PHIMM 123
                #PHIMM 1
                #FNCAL 2, stdlib_Math.divide

                #PHIMM 0
                #FNCAL 1, stdlib_Math.sqrt
                #PHIMM 100
                #FNCAL 1, stdlib_Math.sqrt
                #PHIMM 16
                #FNCAL 1, stdlib_Math.sqrt
                #PHIMM 1
                #FNCAL 1, stdlib_Math.sqrt
                #PHIMM 20
                #FNCAL 1, stdlib_Math.sqrt

                #VMEXT
                #TestcaseEnd

* = $FFFC
.WORD MAIN
.WORD 0
.ENDLOGICAL