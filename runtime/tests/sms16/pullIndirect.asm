.LOGICAL        $6000
.include "../../sources/isomer-16.asm"
.include "../testing.asm"

MAIN            ;; ---> inspect memory
                ;;      with "mem 1000"
                #LoadImmediateAt ISOMER.SP,  $0FFE
                #LoadImmediateAt ISOMER.LCL, $1010
                #LoadImmediateAt ISOMER.ARG, $1018

                JSR ISOMER.start_execution
                #SETST $1020

                #PHIMM $FEAF
                #PHIMM $3412
                #PHIMM $7698
                #PHIMM $CABA

                #PLLCL 1
                #PLARG 0
                #PLSTA 0
                #PLSTA 1

                #VMEXT

                #TestcaseEnd

* = $FFFC
.WORD MAIN
.WORD 0
.ENDLOGICAL