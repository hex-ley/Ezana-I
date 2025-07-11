.LOGICAL        $6000
.include "../../sources/isomer-16.asm"
.include "../testing.asm"

MAIN            ;; ---> inspect memory
                ;;      with "mem 1000"
                #LoadImmediateAt ISOMER.SP,  $0FFE
                #LoadImmediateAt ISOMER.LCL, $1010
                #LoadImmediateAt ISOMER.ARG, $1018

                #LoadImmediateAt $1010, $FEAF
                #LoadImmediateAt $1028, $3412
                #LoadImmediateAt $102E, $7698
                #LoadImmediateAt $103E, $CABA

                JSR ISOMER.start_execution
                #SETST $1020

                #PHLCL 0
                #PHARG 8
                #PHSTA 7
                #PHSTA 15

                #VMEXT

                #TestcaseEnd

* = $FFFC
.WORD MAIN
.WORD 0
.ENDLOGICAL